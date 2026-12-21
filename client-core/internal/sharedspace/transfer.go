package sharedspace

import (
	"bufio"
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/binary"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"sync"
	"time"

	"github.com/klauspost/compress/zstd"
	"github.com/pion/webrtc/v4"
	"google.golang.org/protobuf/proto"

	"github.com/baiyuze/pasteferry/client-core/internal/transport/p2p"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

const (
	streamPrefix         = "share:"
	maxFrameSize         = 64 << 10
	relayAutoMaxBytes    = 5 << 20   // 官方中转下默认自动同步上限：5 MiB
	relayQuotaMinReserve = 20 << 20  // 官方中转当日剩余需 > 20 MiB 才自动同步小文件
	minFreeReserve       = 500 << 20 // 写入前至少保留 500 MiB 磁盘空间
	maxConcurrentPulls   = 2         // 每对端最多同时拉取 2 个文件
	pullAnswerTimeout    = 30 * time.Second
	pullStreamTimeout    = 30 * time.Second
	lanDialTimeout       = 2 * time.Second
)

// IsStream 报告某条数据通道/局域网 TCP 流是否属于共享空间。
func IsStream(label string) bool {
	return strings.HasPrefix(label, streamPrefix)
}

type pullTask struct {
	peerID           string
	entry            *RemoteEntry
	sourceRelPath    string      // 冲突副本拉取时，对端源路径与本机落盘路径不同
	promoteAfterLand *LocalEntry // 本机胜出原名时，等冲突副本安全落盘后再抬升并广播原名版本，避免对端提前覆盖源文件
	allowRelay       bool
	force            bool
}

type activePull struct {
	pullID     string
	attempt    uint32
	peerID     string
	relPath    string
	entry      *RemoteEntry
	size       int64
	doneBytes  int64
	offset     int64
	basePath   string // 尾部追加增量时的本地基准文件路径
	staging    string
	answerCh   chan *pb.SharedSpacePullAnswer
	streamCh   chan io.ReadCloser
	cancelFunc context.CancelFunc
}

type lockedItem struct {
	relPath  string
	peerID   string
	attempts int
	nextAt   time.Time
}

// ── 帧编解码（复用 SendFrame + zstd，兼容断点与尾部追加偏移）──

func writeFrame(w io.Writer, f *pb.SendFrame) error {
	raw, err := proto.Marshal(f)
	if err != nil {
		return err
	}
	var hdr [4]byte
	binary.BigEndian.PutUint32(hdr[:], uint32(len(raw)))
	if _, err := w.Write(hdr[:]); err != nil {
		return err
	}
	_, err = w.Write(raw)
	return err
}

func readFrame(r *bufio.Reader) (*pb.SendFrame, error) {
	var hdr [4]byte
	if _, err := io.ReadFull(r, hdr[:]); err != nil {
		return nil, err
	}
	n := binary.BigEndian.Uint32(hdr[:])
	if n == 0 || n > maxFrameSize {
		return nil, fmt.Errorf("bad frame length %d", n)
	}
	buf := make([]byte, n)
	if _, err := io.ReadFull(r, buf); err != nil {
		return nil, err
	}
	var f pb.SendFrame
	if err := proto.Unmarshal(buf, &f); err != nil {
		return nil, err
	}
	return &f, nil
}

// ── 发送端：响应对端的 SharedSpacePullRequest ──

func (e *Engine) handlePullRequest(peerID string, req *pb.SharedSpacePullRequest) {
	replyReject := func(reason string) {
		_ = e.opts.Send(peerID, &pb.PeerMessage{
			Payload: &pb.PeerMessage_SharedSpacePullAnswer{
				SharedSpacePullAnswer: &pb.SharedSpacePullAnswer{
					PullId:   req.GetPullId(),
					Attempt:  req.GetAttempt(),
					Accepted: false,
					Reason:   reason,
				},
			},
		})
	}

	if !e.isPeerAllowed(peerID) {
		replyReject("disabled")
		return
	}
	root := e.activeRoot()
	if root == "" {
		replyReject("disabled")
		return
	}
	rel, err := NormalizeRelPath(req.GetRelPath())
	if err != nil {
		replyReject("not_found")
		return
	}
	abs, err := SafeJoin(root, rel)
	if err != nil {
		replyReject("not_found")
		return
	}
	// 查找源文件：兼容 Linux ext4 上的 NFD 磁盘路径，并在并发冲突重命名期间按不可变 SHA-256 兜底找回
	serveAbs, serveInfo, err := ResolveDiskPath(root, rel)
	var serveSHA []byte
	found := false
	if err == nil && !serveInfo.IsDir() && serveInfo.Mode()&os.ModeSymlink == 0 {
		if localEntry, lErr := e.store.GetLocal(rel); lErr == nil && !localEntry.Deleted {
			diskFastMatch := serveInfo.Size() == localEntry.Size &&
				localEntry.LocalMTimeNS > 0 && serveInfo.ModTime().UnixNano() == localEntry.LocalMTimeNS
			if diskFastMatch {
				if len(req.GetExpectedSha256()) == 0 || bytes.Equal(localEntry.SHA256, req.GetExpectedSha256()) {
					serveSHA = localEntry.SHA256
					found = true
				}
			} else if actualSum, hErr := hashFile(serveAbs); hErr == nil {
				// mtime 变化或并发落盘竞态窗口内：直接校验真实内容哈希，绝不把新文件内容配旧哈希发给对端
				if len(req.GetExpectedSha256()) == 0 || bytes.Equal(actualSum, req.GetExpectedSha256()) {
					serveSHA = actualSum
					found = true
				}
			}
		}
	}
	if !found && len(req.GetExpectedSha256()) > 0 {
		if altAbs, altInfo, ok := e.findContentBySHA256(root, req.GetExpectedSha256()); ok {
			serveAbs = altAbs
			serveInfo = altInfo
			serveSHA = req.GetExpectedSha256()
			found = true
		}
	}
	if !found {
		if err == nil && serveInfo != nil {
			replyReject("hash_changed")
		} else {
			replyReject("not_found")
		}
		return
	}
	abs = serveAbs
	info := serveInfo

	// 计算实际发送起始偏移：支持断点续传与尾部追加增量（校验前 offset 字节哈希）
	fromOffset := req.GetOffset()
	if fromOffset < 0 || fromOffset > info.Size() {
		fromOffset = 0
	}
	if fromOffset > 0 && len(req.GetBaseSha256()) > 0 {
		prefixSum, pErr := hashFilePrefix(abs, fromOffset)
		if pErr != nil || !bytes.Equal(prefixSum, req.GetBaseSha256()) {
			fromOffset = 0
		}
	}

	// 同步立刻打开文件句柄（锁定 inode），避免回复 Accepted 后异步打开前文件被并发替换导致 sha256_mismatch
	f, openErr := os.Open(abs)
	if openErr != nil {
		replyReject("not_found")
		return
	}
	if fInfo, sErr := f.Stat(); sErr == nil {
		info = fInfo
	}

	_ = e.opts.Send(peerID, &pb.PeerMessage{
		Payload: &pb.PeerMessage_SharedSpacePullAnswer{
			SharedSpacePullAnswer: &pb.SharedSpacePullAnswer{
				PullId:     req.GetPullId(),
				Attempt:    req.GetAttempt(),
				Accepted:   true,
				Size:       info.Size(),
				FromOffset: fromOffset,
			},
		},
	})

	e.wg.Add(1)
	go func() {
		defer e.wg.Done()
		e.streamFileToPeer(peerID, req, f, abs, rel, info, fromOffset, serveSHA)
	}()
}

// findContentBySHA256 按不可变内容哈希在本机现存条目或回收站中查找匹配文件（用于并发冲突重命名期间的可靠兜底拉取）。
func (e *Engine) findContentBySHA256(root string, sum []byte) (string, os.FileInfo, bool) {
	if len(sum) == 0 {
		return "", nil, false
	}
	if all, err := e.store.ListAllLocal(); err == nil {
		for _, it := range all {
			if it.Deleted || it.Kind != "file" || !bytes.Equal(it.SHA256, sum) {
				continue
			}
			if abs, fi, sErr := ResolveDiskPath(root, it.RelPath); sErr == nil && !fi.IsDir() && fi.Mode()&os.ModeSymlink == 0 && fi.Size() == it.Size {
				if it.LocalMTimeNS > 0 && fi.ModTime().UnixNano() == it.LocalMTimeNS {
					return abs, fi, true
				}
				if actualSum, hErr := hashFile(abs); hErr == nil && bytes.Equal(actualSum, sum) {
					return abs, fi, true
				}
			}
		}
	}
	if items, err := e.store.ListTrash(); err == nil {
		for _, tr := range items {
			if tr.IsDir || !bytes.Equal(tr.SHA256, sum) {
				continue
			}
			if fi, sErr := os.Lstat(tr.TrashPath); sErr == nil && !fi.IsDir() && fi.Size() == tr.Size {
				return tr.TrashPath, fi, true
			}
		}
	}
	return "", nil, false
}

func (e *Engine) streamFileToPeer(peerID string, req *pb.SharedSpacePullRequest, f *os.File, abs, rel string, info os.FileInfo, fromOffset int64, expectedSHA []byte) {
	defer f.Close()
	var releasePower func()
	if info.Size() >= 50<<20 && e.opts.Inhibit != nil {
		releasePower = e.opts.Inhibit()
		defer releasePower()
	}

	ctx, cancel := context.WithCancel(e.ctx)
	defer cancel()

	label := fmt.Sprintf("%s%s:%d", streamPrefix, req.GetPullId(), req.GetAttempt())
	pipe, closeFinish, err := e.openOutboundPipe(ctx, peerID, label, req.GetLanAddr())
	if err != nil {
		e.log.Debug("共享空间打开出站管道失败", "peer", peerID, "rel", rel, "err", err)
		return
	}
	defer pipe.Close()

	if fromOffset > 0 {
		if _, err := f.Seek(fromOffset, io.SeekStart); err != nil {
			return
		}
	}

	zw, err := zstd.NewWriter(pipe, zstd.WithEncoderLevel(zstd.SpeedFastest))
	if err != nil {
		return
	}

	startFrame := &pb.SendFrame{
		Payload: &pb.SendFrame_File{
			File: &pb.SendFileStart{
				Index:     0,
				Path:      rel,
				Size:      info.Size(),
				MtimeUnix: info.ModTime().Unix(),
				Offset:    fromOffset,
			},
		},
	}
	if err := writeFrame(zw, startFrame); err != nil {
		_ = zw.Close()
		return
	}

	remain := info.Size() - fromOffset
	buf := make([]byte, 64<<10)
	var written int64
	var streamHash = sha256.New()
	for written < remain {
		if ctx.Err() != nil {
			_ = zw.Close()
			return
		}
		toRead := int64(len(buf))
		if remain-written < toRead {
			toRead = remain - written
		}
		n, rErr := f.Read(buf[:toRead])
		if n > 0 {
			if fromOffset == 0 {
				streamHash.Write(buf[:n])
			}
			if _, wErr := zw.Write(buf[:n]); wErr != nil {
				_ = zw.Close()
				return
			}
			written += int64(n)
		}
		if rErr != nil {
			if errors.Is(rErr, io.EOF) && written == remain {
				break
			}
			_ = zw.Close()
			return
		}
	}

	// 发送完后核对源文件未在读取中途被改写，且整文件读取时校验实际发送字节哈希与 expectedSHA 一致
	sourceChanged := false
	if curInfo, sErr := os.Lstat(abs); sErr != nil || curInfo.Size() != info.Size() || curInfo.ModTime().UnixNano() != info.ModTime().UnixNano() {
		sourceChanged = true
	} else if fromOffset == 0 && len(expectedSHA) > 0 && !bytes.Equal(streamHash.Sum(nil), expectedSHA) {
		sourceChanged = true
	}
	if sourceChanged {
		_ = zw.Close()
		_ = e.opts.Send(peerID, &pb.PeerMessage{
			Payload: &pb.PeerMessage_SharedSpacePullCancel{
				SharedSpacePullCancel: &pb.SharedSpacePullCancel{
					PullId: req.GetPullId(),
					Reason: "source_changed",
				},
			},
		})
		return
	}

	if err := writeFrame(zw, &pb.SendFrame{
		Payload: &pb.SendFrame_FileEnd{FileEnd: &pb.SendFileEnd{Sha256: expectedSHA}},
	}); err != nil {
		_ = zw.Close()
		return
	}
	if err := writeFrame(zw, &pb.SendFrame{
		Payload: &pb.SendFrame_End{End: &pb.SendStreamEnd{}},
	}); err != nil {
		_ = zw.Close()
		return
	}
	if err := zw.Close(); err != nil {
		return
	}
	_ = closeFinish(ctx)
	e.store.AppendEvent("sync_out", rel, e.peerDisplayName(peerID), fmt.Sprintf("已同步给 %s", e.peerDisplayName(peerID)))
}

func (e *Engine) openOutboundPipe(ctx context.Context, peerID, label, lanAddr string) (io.WriteCloser, func(context.Context) error, error) {
	if lanAddr != "" && e.opts.DialLAN != nil {
		e.mu.Lock()
		skipLAN := time.Now().Before(e.lanDialFailedUntil[peerID])
		e.mu.Unlock()
		if !skipLAN {
			dctx, cancel := context.WithTimeout(ctx, lanDialTimeout)
			c, err := e.opts.DialLAN(dctx, peerID, lanAddr, label)
			cancel()
			if err == nil {
				return c, func(context.Context) error {
					if cw, ok := c.(interface{ CloseWrite() error }); ok {
						return cw.CloseWrite()
					}
					return nil
				}, nil
			}
			// 局域网地址不可达（例如跨网段/VPN/Docker NAT）：2 分钟内跳过 LAN 试探，直接走 WebRTC，避免每个小文件白等 2 秒
			e.mu.Lock()
			e.lanDialFailedUntil[peerID] = time.Now().Add(2 * time.Minute)
			e.mu.Unlock()
		}
	}
	dc, err := e.opts.OpenStream(peerID, label)
	if err != nil {
		return nil, nil, err
	}
	opened := make(chan struct{})
	var once sync.Once
	dc.OnOpen(func() { once.Do(func() { close(opened) }) })
	if dc.ReadyState() == webrtc.DataChannelStateOpen {
		once.Do(func() { close(opened) })
	}
	select {
	case <-opened:
	case <-ctx.Done():
		_ = dc.Close()
		return nil, nil, ctx.Err()
	case <-time.After(pullStreamTimeout):
		_ = dc.Close()
		return nil, nil, errors.New("stream_open_timeout")
	}
	cw := p2p.NewChunkWriter(dc, nil)
	return cw, func(ctx context.Context) error {
		if err := cw.Flush(); err != nil {
			return err
		}
		return cw.WaitDrained(ctx, time.Minute)
	}, nil
}

// ── 接收端：调度 Pull（SJF 小文件优先 + 官方中转保护 + 同哈希秒传 + 尾部增量）──

func (e *Engine) schedulePulls() {
	e.mu.Lock()
	if !e.running || e.circuitBreaker.Triggered || e.rootUnavailable {
		e.mu.Unlock()
		return
	}
	if len(e.pullQueue) == 0 {
		e.mu.Unlock()
		return
	}
	// SJF：小文件优先，避免大视频卡住小文档实时感
	sort.SliceStable(e.pullQueue, func(i, j int) bool {
		if e.pullQueue[i].force != e.pullQueue[j].force {
			return e.pullQueue[i].force
		}
		return e.pullQueue[i].entry.Size < e.pullQueue[j].entry.Size
	})

	var launch []pullTask
	var remain []pullTask
	for _, task := range e.pullQueue {
		if e.activePullsByPath[task.entry.RelPath] != "" {
			// 同路径已有拉取在途：保留到队尾待当前任务结束后立刻续拉最新版本，绝不静默丢弃！
			remain = append(remain, task)
			continue
		}
		if e.activePeerPullCount[task.peerID] >= maxConcurrentPulls {
			remain = append(remain, task)
			continue
		}
		e.activePeerPullCount[task.peerID]++
		e.activePullsByPath[task.entry.RelPath] = "starting"
		launch = append(launch, task)
	}
	e.pullQueue = remain
	e.mu.Unlock()

	for _, task := range launch {
		e.wg.Add(1)
		go func(t pullTask) {
			defer e.wg.Done()
			e.runPullTask(t)
		}(task)
	}
}

func (e *Engine) enqueuePull(task pullTask) {
	e.mu.Lock()
	for i := range e.pullQueue {
		if e.pullQueue[i].entry.RelPath == task.entry.RelPath {
			e.pullQueue[i] = task
			e.mu.Unlock()
			e.schedulePulls()
			return
		}
	}
	e.pullQueue = append(e.pullQueue, task)
	e.mu.Unlock()
	e.schedulePulls()
}

func (e *Engine) runPullTask(task pullTask) {
	rel := task.entry.RelPath
	peerID := task.peerID
	defer func() {
		e.mu.Lock()
		if e.activePeerPullCount[peerID] > 0 {
			e.activePeerPullCount[peerID]--
		}
		delete(e.activePullsByPath, rel)
		e.mu.Unlock()
		e.notifyStatusChanged()
		e.schedulePulls()
	}()

	root := e.activeRoot()
	if root == "" {
		return
	}

	// 1. 尝试本地同哈希秒传（覆盖重命名、移动、复制相同大文件，0 字节网络传输）
	if e.tryReuseLocalContent(root, task.entry, peerID) {
		if task.promoteAfterLand != nil {
			e.finishConflictPromote(task.promoteAfterLand)
		}
		return
	}

	// 2. 官方中转保护检查
	if !task.allowRelay && e.shouldPauseForRelay(peerID, task.entry.Size) {
		e.mu.Lock()
		e.relayPaused[rel] = task.entry
		e.mu.Unlock()
		e.notifyStatusChanged()
		return
	}

	// 3. 磁盘剩余空间检查（至少保留 500 MiB）
	if free, err := freeSpace(root); err == nil && free < task.entry.Size+minFreeReserve {
		e.store.AppendEvent("error", rel, e.peerDisplayName(peerID), "磁盘空间不足，已暂停下载")
		return
	}

	// 4. 构造 Pull 请求（优先支持大文件断网/重启后的真断点续传，其次支持已落盘文件的尾部追加增量）
	pullID := newRandomID()
	var attempt uint32 = 1
	var reqOffset int64
	var baseSHA []byte
	var basePath string

	stagingDir := filepath.Join(e.opts.DataDir, "shared-staging")
	_ = os.MkdirAll(stagingDir, 0o700)
	var stagingPath string
	deterministicPart := len(task.entry.SHA256) > 0 && task.entry.Size > 0
	if deterministicPart {
		keySum := sha256.Sum256([]byte(fmt.Sprintf("%s:%x", rel, task.entry.SHA256)))
		stagingPath = filepath.Join(stagingDir, fmt.Sprintf("%x.pasteferry-part", keySum[:12]))
	} else {
		stagingPath = filepath.Join(stagingDir, pullID+".pasteferry-part")
	}

	// 若存在同一版本未下完的 .pasteferry-part，直接从已落盘字节处断点续传
	resumingPart := false
	if deterministicPart {
		if fi, sErr := os.Stat(stagingPath); sErr == nil && !fi.IsDir() && fi.Size() > 0 && fi.Size() < task.entry.Size {
			if pSum, hErr := hashFile(stagingPath); hErr == nil {
				reqOffset = fi.Size()
				baseSHA = pSum
				basePath = stagingPath
				resumingPart = true
			}
		}
	}
	// 无断点暂存时，检查已落盘本地文件能否走尾部追加增量
	if reqOffset == 0 {
		if curLocal, err := e.store.GetLocal(rel); err == nil && !curLocal.Deleted && curLocal.Kind == "file" &&
			curLocal.Size > 0 && curLocal.Size < task.entry.Size && len(curLocal.SHA256) > 0 {
			if abs, fi, sErr := ResolveDiskPath(root, rel); sErr == nil && fi.Size() == curLocal.Size {
				reqOffset = curLocal.Size
				baseSHA = curLocal.SHA256
				basePath = abs
			}
		}
	}

	removeStaging := !resumingPart
	defer func() {
		if removeStaging {
			_ = os.Remove(stagingPath)
		}
	}()

	ctx, cancel := context.WithCancel(e.ctx)
	defer cancel()

	ap := &activePull{
		pullID:     pullID,
		attempt:    attempt,
		peerID:     peerID,
		relPath:    rel,
		entry:      task.entry,
		size:       task.entry.Size,
		offset:     reqOffset,
		basePath:   basePath,
		staging:    stagingPath,
		answerCh:   make(chan *pb.SharedSpacePullAnswer, 1),
		streamCh:   make(chan io.ReadCloser, 1),
		cancelFunc: cancel,
	}

	e.mu.Lock()
	e.activePulls[pullID] = ap
	e.activePullsByPath[rel] = pullID
	delete(e.relayPaused, rel)
	e.mu.Unlock()
	defer func() {
		e.mu.Lock()
		delete(e.activePulls, pullID)
		e.mu.Unlock()
	}()
	e.notifyStatusChanged()

	var releasePower func()
	if task.entry.Size >= 50<<20 && e.opts.Inhibit != nil {
		releasePower = e.opts.Inhibit()
		defer releasePower()
	}

	// 尝试开局域网快速 TCP 端口
	var lanAddr string
	if e.opts.ListenLAN != nil {
		if addr, accept, ok := e.opts.ListenLAN(peerID); ok {
			lanAddr = addr
			go func() {
				lctx, lcancel := context.WithTimeout(ctx, pullStreamTimeout)
				defer lcancel()
				rc, label, err := accept(lctx)
				if err != nil {
					return
				}
				e.deliverPullStream(peerID, label, rc)
			}()
		}
	}

	reqRel := task.sourceRelPath
	if reqRel == "" {
		reqRel = rel
	}
	if err := e.opts.Send(peerID, &pb.PeerMessage{
		Payload: &pb.PeerMessage_SharedSpacePullRequest{
			SharedSpacePullRequest: &pb.SharedSpacePullRequest{
				PullId:         pullID,
				Attempt:        attempt,
				RelPath:        reqRel,
				ExpectedSha256: task.entry.SHA256,
				Offset:         reqOffset,
				BaseSha256:     baseSHA,
				LanAddr:        lanAddr,
			},
		},
	}); err != nil {
		return
	}

	var ans *pb.SharedSpacePullAnswer
	select {
	case ans = <-ap.answerCh:
	case <-ctx.Done():
		return
	case <-time.After(pullAnswerTimeout):
		return
	}
	if !ans.GetAccepted() {
		e.log.Debug("共享空间拉取被对端拒绝", "rel", rel, "reason", ans.GetReason())
		if (ans.GetReason() == "not_found" || ans.GetReason() == "hash_changed") && e.ctx.Err() == nil {
			e.enqueueLockedRetry(rel, peerID)
		}
		return
	}

	var rc io.ReadCloser
	select {
	case rc = <-ap.streamCh:
	case <-ctx.Done():
		return
	case <-time.After(pullStreamTimeout):
		return
	}
	defer rc.Close()

	if err := e.receivePullStream(ctx, ap, ans.GetFromOffset(), rc); err != nil {
		e.log.Warn("共享空间接收文件流失败", "rel", rel, "err", err)
		errMsg := err.Error()
		if deterministicPart && errMsg != "sha256_mismatch" && errMsg != "expected_sha256_mismatch" {
			// 中途断网/取消时保留已落盘的 .pasteferry-part 供下次真断点续传
			if fi, sErr := os.Stat(stagingPath); sErr == nil && fi.Size() > 0 && fi.Size() < task.entry.Size {
				removeStaging = false
			}
		} else {
			removeStaging = true
		}
		if e.ctx.Err() == nil {
			e.enqueueLockedRetry(rel, peerID)
		}
		return
	}
	removeStaging = true

	// 原子落盘到共享根目录（含占用写锁检测、防回环抑制与 30s 防杀软误删）
	// 冲突副本（sourceRelPath != ""）是对端尚没有的新文件名，广播时不能排除源对端！
	e.landPulledFileEx(root, peerID, task.entry, stagingPath, task.sourceRelPath != "")
	if task.promoteAfterLand != nil {
		e.finishConflictPromote(task.promoteAfterLand)
	}
}

func (e *Engine) finishConflictPromote(orig *LocalEntry) {
	if orig == nil {
		return
	}
	if err := e.store.UpsertLocal(orig); err == nil {
		e.broadcastLocalDelta([]*LocalEntry{orig}, "")
		e.notifyStatusChanged()
	}
}

func (e *Engine) receivePullStream(ctx context.Context, ap *activePull, fromOffset int64, rc io.ReadCloser) error {
	zr, err := zstd.NewReader(rc)
	if err != nil {
		return err
	}
	defer zr.Close()
	br := bufio.NewReaderSize(zr, 64<<10)

	f1, err := readFrame(br)
	if err != nil {
		return err
	}
	fs := f1.GetFile()
	if fs == nil {
		return errors.New("expected file frame")
	}

	h := sha256.New()
	var out *os.File
	if fromOffset > 0 && ap.basePath != "" && ap.basePath == ap.staging {
		// 原地断点续传：保留暂存文件前 fromOffset 字节并计入哈希，从断点处继续追加写入
		out, err = os.OpenFile(ap.staging, os.O_RDWR, 0o600)
		if err != nil {
			return err
		}
		defer out.Close()
		n, copyErr := io.CopyN(h, out, fromOffset)
		if copyErr != nil || n != fromOffset {
			return fmt.Errorf("hash resume prefix failed: %w", copyErr)
		}
		if err := out.Truncate(fromOffset); err != nil {
			return err
		}
		if _, err := out.Seek(fromOffset, io.SeekStart); err != nil {
			return err
		}
		ap.doneBytes = fromOffset
	} else {
		out, err = os.OpenFile(ap.staging, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o600)
		if err != nil {
			return err
		}
		defer out.Close()
		// 尾部追加增量：先把本地基准文件前 fromOffset 字节拷入暂存文件并计入哈希
		if fromOffset > 0 && ap.basePath != "" {
			bf, err := os.Open(ap.basePath)
			if err != nil {
				return err
			}
			n, copyErr := io.CopyN(io.MultiWriter(out, h), bf, fromOffset)
			_ = bf.Close()
			if copyErr != nil || n != fromOffset {
				return fmt.Errorf("copy base prefix failed: %w", copyErr)
			}
			ap.doneBytes = fromOffset
		}
	}

	remain := fs.GetSize() - fs.GetOffset()
	buf := make([]byte, 64<<10)
	lastNotify := time.Now()
	var got int64
	for got < remain {
		if ctx.Err() != nil {
			return ctx.Err()
		}
		toRead := int64(len(buf))
		if remain-got < toRead {
			toRead = remain - got
		}
		n, rErr := br.Read(buf[:toRead])
		if n > 0 {
			if _, wErr := out.Write(buf[:n]); wErr != nil {
				return wErr
			}
			h.Write(buf[:n])
			got += int64(n)
			e.mu.Lock()
			ap.doneBytes = fromOffset + got
			e.mu.Unlock()
			if time.Since(lastNotify) >= 250*time.Millisecond {
				lastNotify = time.Now()
				e.notifyStatusChanged()
			}
		}
		if rErr != nil {
			if errors.Is(rErr, io.EOF) && got == remain {
				break
			}
			return rErr
		}
	}

	fEnd, err := readFrame(br)
	if err != nil {
		return err
	}
	if fe := fEnd.GetFileEnd(); fe != nil && len(fe.GetSha256()) > 0 {
		sum := h.Sum(nil)
		if !bytes.Equal(sum, fe.GetSha256()) {
			return errors.New("sha256_mismatch")
		}
	}
	if len(ap.entry.SHA256) > 0 && !bytes.Equal(h.Sum(nil), ap.entry.SHA256) {
		return errors.New("expected_sha256_mismatch")
	}
	_, _ = readFrame(br) // end frame
	return out.Close()
}

func (e *Engine) tryReuseLocalContent(root string, rem *RemoteEntry, peerID string) bool {
	if len(rem.SHA256) == 0 || rem.Kind != "file" {
		return false
	}
	// 先查本机现存文件
	if existing, err := e.store.FindLocalBySHA256(rem.SHA256, rem.Size); err == nil && existing.RelPath != rem.RelPath {
		if srcAbs, fi, statErr := ResolveDiskPath(root, existing.RelPath); statErr == nil && !fi.IsDir() && fi.Size() == rem.Size {
			staging := filepath.Join(e.opts.DataDir, "shared-staging", newRandomID()+".pasteferry-part")
			_ = os.MkdirAll(filepath.Dir(staging), 0o700)
			if copyFileAtomic(srcAbs, staging, 0o600) == nil {
				defer os.Remove(staging)
				e.landPulledFile(root, peerID, rem, staging)
				e.store.AppendEvent("sync_in", rem.RelPath, e.peerDisplayName(peerID), "命中本地同内容，已零流量复用")
				return true
			}
		}
	}
	// 再查回收站（重命名时旧路径刚进回收站）
	if tr, err := e.store.FindTrashBySHA256(rem.SHA256, rem.Size); err == nil {
		if fi, statErr := os.Lstat(tr.TrashPath); statErr == nil && !fi.IsDir() && fi.Size() == rem.Size {
			staging := filepath.Join(e.opts.DataDir, "shared-staging", newRandomID()+".pasteferry-part")
			_ = os.MkdirAll(filepath.Dir(staging), 0o700)
			if copyFileAtomic(tr.TrashPath, staging, 0o600) == nil {
				defer os.Remove(staging)
				e.landPulledFile(root, peerID, rem, staging)
				e.store.AppendEvent("sync_in", rem.RelPath, e.peerDisplayName(peerID), "识别为重命名/同内容，已零流量还原")
				return true
			}
		}
	}
	return false
}

func (e *Engine) landPulledFile(root, peerID string, rem *RemoteEntry, stagingPath string) {
	e.landPulledFileEx(root, peerID, rem, stagingPath, false)
}

func (e *Engine) landPulledFileEx(root, peerID string, rem *RemoteEntry, stagingPath string, broadcastToSource bool) {
	dstAbs, err := SafeJoin(root, rem.RelPath)
	if err != nil {
		return
	}
	// 若目标文件正被 Office/WPS 独占写锁占用，进入独立 locked_retry 退避队列，不阻塞全局
	if _, statErr := os.Lstat(dstAbs); statErr == nil && e.checkFileWriteLocked(dstAbs) {
		e.enqueueLockedRetry(rem.RelPath, peerID)
		_ = e.store.UpdateLocalStatusOnly(rem.RelPath, StatusLockedRetry, "正在被其他程序使用，关闭后自动更新")
		e.notifyStatusChanged()
		return
	}

	if err := os.MkdirAll(filepath.Dir(dstAbs), 0o755); err != nil {
		_ = e.store.UpdateLocalStatusOnly(rem.RelPath, StatusPermissionDenied, err.Error())
		e.notifyStatusChanged()
		return
	}

	perm := os.FileMode(0o644)
	if rem.ExecBit {
		perm = 0o755
	}
	_ = os.Chmod(stagingPath, perm)
	if rem.MTimeUnix > 0 {
		mt := time.Unix(rem.MTimeUnix, 0)
		_ = os.Chtimes(stagingPath, mt, mt)
	}

	// 目标位置已有一个库里完全没有记录、内容又不同的文件：用户刚放进来或扫描还没扫到。
	// 先另存为冲突副本再覆盖，绝不悄悄丢掉
	if !e.preserveUnindexedBeforeLanding(root, peerID, rem, dstAbs) {
		e.enqueueLockedRetry(rem.RelPath, peerID)
		return
	}

	clearReadOnlyIfNeeded(dstAbs)
	if err := movePath(stagingPath, dstAbs); err != nil {
		e.enqueueLockedRetry(rem.RelPath, peerID)
		_ = e.store.UpdateLocalStatusOnly(rem.RelPath, StatusLockedRetry, err.Error())
		e.notifyStatusChanged()
		return
	}

	// 落盘后立刻 os.Stat 读回本机真实磁盘时间戳，注册防回环抑制 + 30s 防杀软误删保护
	fi, err := os.Lstat(dstAbs)
	if err != nil {
		return
	}
	e.deb.Suppress(rem.RelPath, fi.Size(), fi.ModTime().UnixNano())

	entry := &LocalEntry{
		RelPath:      rem.RelPath,
		ParentDir:    ParentDir(rem.RelPath),
		FoldPath:     FoldPath(rem.RelPath),
		Kind:         "file",
		Size:         rem.Size,
		MTimeUnix:    rem.MTimeUnix,
		LocalMTimeNS: fi.ModTime().UnixNano(),
		ExecBit:      rem.ExecBit,
		SHA256:       rem.SHA256,
		Version:      rem.Version.Clone(),
		LastDeviceID: rem.LastDeviceID,
		LastModUnix:  rem.LastModUnix,
		Deleted:      false,
		LocalStatus:  StatusNormal,
	}
	if err := e.store.UpsertLocal(entry); err != nil {
		e.log.Warn("保存落盘条目失败", "rel", rem.RelPath, "err", err)
		return
	}
	e.clearLockedRetry(rem.RelPath)
	e.store.AppendEvent("sync_in", rem.RelPath, e.peerDisplayName(peerID), fmt.Sprintf("收到来自 %s 的更新", e.peerDisplayName(peerID)))
	// 若有其他已连上的配对电脑，同步向它们广播该增量；若是本机新生成的冲突副本，连源对端也一并广播，确保双方都有完整两份
	excludePeer := peerID
	if broadcastToSource {
		excludePeer = ""
	}
	e.broadcastLocalDelta([]*LocalEntry{entry}, excludePeer)
	e.notifyStatusChanged()
}

// preserveUnindexedBeforeLanding 在落盘覆盖 dstAbs 前保住本机还没入库的内容：
// 目标是库里完全没有记录的普通文件、且内容不是 rem 那份时，另存为冲突副本并入库广播。
// 只剩删除记录的不算：删除、回收站等流程里文件和记录本来就会短暂不一致。
// 返回 false 表示没能保住（复制失败），调用方不要覆盖。
func (e *Engine) preserveUnindexedBeforeLanding(root, peerID string, rem *RemoteEntry, dstAbs string) bool {
	fi, ok := regularFileExactCase(dstAbs)
	if !ok {
		return true
	}
	if _, err := e.store.GetLocal(rem.RelPath); !errors.Is(err, ErrNotFound) {
		return true // 库里有记录（含删除记录）的由对账负责比较
	}
	sum, err := hashFile(dstAbs)
	if err != nil {
		return false
	}
	if bytes.Equal(sum, rem.SHA256) {
		return true
	}
	confRel, confAbs := uniqueConflictDest(root, ConflictRelPath(rem.RelPath, e.opts.LoadConfig().DeviceName, fi.ModTime()), sum)
	if err := copyFileVerified(dstAbs, confAbs, sum, 0o644); err != nil {
		return false
	}
	cfi, err := os.Lstat(confAbs)
	if err != nil {
		return false
	}
	e.deb.Suppress(confRel, cfi.Size(), cfi.ModTime().UnixNano())
	conf := &LocalEntry{
		RelPath:      confRel,
		ParentDir:    ParentDir(confRel),
		FoldPath:     FoldPath(confRel),
		Kind:         "file",
		Size:         cfi.Size(),
		MTimeUnix:    fi.ModTime().Unix(),
		LocalMTimeNS: cfi.ModTime().UnixNano(),
		SHA256:       sum,
		Version:      VersionVector{e.opts.DeviceID: 1},
		LastDeviceID: e.opts.DeviceID,
		LastModUnix:  time.Now().Unix(),
		LocalStatus:  StatusNormal,
	}
	if err := e.store.UpsertLocal(conf); err != nil {
		return false
	}
	e.recordConflict(rem.RelPath, confRel, "edit_edit", peerID)
	e.broadcastLocalDelta([]*LocalEntry{conf}, "")
	return true
}

func (e *Engine) handlePullAnswer(ans *pb.SharedSpacePullAnswer) {
	e.mu.Lock()
	ap := e.activePulls[ans.GetPullId()]
	e.mu.Unlock()
	if ap == nil {
		return
	}
	select {
	case ap.answerCh <- ans:
	default:
	}
}

func (e *Engine) handlePullCancel(c *pb.SharedSpacePullCancel) {
	e.mu.Lock()
	ap := e.activePulls[c.GetPullId()]
	e.mu.Unlock()
	if ap != nil && ap.cancelFunc != nil {
		ap.cancelFunc()
	}
}

func (e *Engine) deliverPullStream(peerID, label string, rc io.ReadCloser) {
	rest := strings.TrimPrefix(label, streamPrefix)
	parts := strings.SplitN(rest, ":", 2)
	if len(parts) < 1 {
		_ = rc.Close()
		return
	}
	pullID := parts[0]
	e.mu.Lock()
	ap := e.activePulls[pullID]
	e.mu.Unlock()
	if ap == nil || ap.peerID != peerID {
		_ = rc.Close()
		return
	}
	select {
	case ap.streamCh <- rc:
	default:
		_ = rc.Close()
	}
}

func (e *Engine) enqueueLockedRetry(relPath, peerID string) {
	e.mu.Lock()
	defer e.mu.Unlock()
	it := e.lockedRetries[relPath]
	if it == nil {
		it = &lockedItem{relPath: relPath, peerID: peerID}
		e.lockedRetries[relPath] = it
	}
	it.attempts++
	delays := []time.Duration{5 * time.Second, 15 * time.Second, 30 * time.Second}
	idx := it.attempts - 1
	if idx >= len(delays) {
		idx = len(delays) - 1
	}
	it.nextAt = time.Now().Add(delays[idx])
}

func (e *Engine) clearLockedRetry(relPath string) {
	e.mu.Lock()
	defer e.mu.Unlock()
	delete(e.lockedRetries, relPath)
}

func (e *Engine) wakeLockedRetries() {
	e.mu.Lock()
	var wake []string
	for rel := range e.lockedRetries {
		wake = append(wake, rel)
	}
	e.mu.Unlock()
	if len(wake) > 0 {
		go e.reconcileAllPeers(false)
	}
}

func (e *Engine) shouldPauseForRelay(peerID string, size int64) bool {
	if e.opts.Peer == nil {
		return false
	}
	p := e.opts.Peer(peerID)
	if !p.Relayed || !p.OfficialRelay {
		return false
	}
	if e.opts.RelayRemainingBytes != nil {
		rem, known := e.opts.RelayRemainingBytes()
		if known && rem <= relayQuotaMinReserve {
			return true
		}
	}
	return size > relayAutoMaxBytes
}

func hashFile(abs string) ([]byte, error) {
	f, err := os.Open(abs)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil {
		return nil, err
	}
	return h.Sum(nil), nil
}

func hashFilePrefix(abs string, n int64) ([]byte, error) {
	f, err := os.Open(abs)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	h := sha256.New()
	copied, err := io.CopyN(h, f, n)
	if err != nil || copied != n {
		return nil, fmt.Errorf("prefix hash short read")
	}
	return h.Sum(nil), nil
}
