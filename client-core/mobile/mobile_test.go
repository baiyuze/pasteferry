package mobile

import (
	"context"
	"fmt"
	"net/http/httptest"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	gosync "sync"
	"testing"
	"time"

	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/metadata"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	"github.com/baiyuze/pasteferry/client-core/internal/rpc"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
	"github.com/baiyuze/pasteferry/server/signal"
	"github.com/pion/logging"
	"github.com/pion/transport/v5/vnet"
)

type fakeHost struct {
	mu     gosync.Mutex
	writes []string
	online []string
}

func (h *fakeHost) WriteClipboard(kind, text, html, paths string) error {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.writes = append(h.writes, kind+":"+text+paths)
	return nil
}

func (h *fakeHost) StatusChanged(online, lastFrom, lastKind string) {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.online = append(h.online, online)
}

func dial(t *testing.T, dir string) (pb.DaemonServiceClient, context.Context) {
	t.Helper()
	ep, err := rpc.ReadEndpoint(config.PathsUnder(dir).Endpoint)
	if err != nil {
		t.Fatal(err)
	}
	conn, err := grpc.NewClient(fmt.Sprintf("127.0.0.1:%d", ep.Port), grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { conn.Close() })
	ctx := metadata.AppendToOutgoingContext(context.Background(), "x-pasteferry-token", ep.Token)
	return pb.NewDaemonServiceClient(conn), ctx
}

func TestStartServesGRPCAndStopsCleanly(t *testing.T) {
	dir := t.TempDir()
	host := &fakeHost{}
	before := runtime.NumGoroutine()
	if err := Start(dir, "Pixel 8", "2.7.0", host); err != nil {
		t.Fatal(err)
	}
	if err := Start(dir, "Pixel 8", "2.7.0", host); err != nil || !Running() {
		t.Fatalf("重复 Start：%v，running=%v", err, Running())
	}
	client, ctx := dial(t, dir)
	st, err := client.GetStatus(ctx, &pb.Empty{})
	if err != nil {
		t.Fatal(err)
	}
	if st.GetVersion() != "2.7.0" || st.GetDeviceName() != "Pixel 8" {
		t.Errorf("状态 = 版本 %q 名字 %q", st.GetVersion(), st.GetDeviceName())
	}
	cfg, err := client.GetConfig(ctx, &pb.Empty{})
	if err != nil {
		t.Fatal(err)
	}
	if cfg.GetServiceMode() != pb.ServiceMode_SERVICE_MODE_LAN {
		t.Errorf("服务模式 = %q，默认应只走局域网", cfg.GetServiceMode())
	}
	if cfg.GetKeepHistoryForever() {
		t.Fatal("默认仍应按保留期清理")
	}
	keep := true
	cfg.KeepHistoryForever = &keep
	if updated, err := client.UpdateConfig(ctx, cfg); err != nil || !updated.GetKeepHistoryForever() {
		t.Fatalf("设置永久保留：%v, %v", updated, err)
	}
	// 旧界面或只更新其他设置的客户端可以省略该字段。
	cfg.KeepHistoryForever = nil
	if updated, err := client.UpdateConfig(ctx, cfg); err != nil || !updated.GetKeepHistoryForever() {
		t.Fatalf("省略字段应保留设置：%v, %v", updated, err)
	}

	rec, err := client.SubmitText(ctx, &pb.SubmitTextRequest{Text: "手机上输入的文字"})
	if err != nil {
		t.Fatal(err)
	}
	if !rec.GetOutgoing() || rec.GetTextPreview() != "手机上输入的文字" {
		t.Errorf("发出的记录 = %v", rec)
	}
	hist, err := client.ListHistory(ctx, &pb.ListHistoryRequest{Limit: 10})
	if err != nil || len(hist.GetRecords()) != 1 {
		t.Fatalf("复制记录 = %v, %v", hist.GetRecords(), err)
	}
	// 发送页的文字不写回手机自己的剪贴板；「复制」才写
	host.mu.Lock()
	writes := len(host.writes)
	host.mu.Unlock()
	if writes != 0 {
		t.Errorf("发出的文字写进了手机剪贴板 %d 次", writes)
	}
	if _, err := client.ApplyToClipboard(ctx, &pb.ApplyToClipboardRequest{ClipId: rec.GetId()}); err != nil {
		t.Fatal(err)
	}
	host.mu.Lock()
	got := append([]string(nil), host.writes...)
	host.mu.Unlock()
	if len(got) != 1 || got[0] != "text:手机上输入的文字" {
		t.Errorf("复制 → 宿主收到 %v", got)
	}

	Stop()
	if Running() {
		t.Fatal("Stop 之后还在运行")
	}
	if _, err := client.GetStatus(ctx, &pb.Empty{}); err == nil {
		t.Error("Stop 之后 gRPC 还能连")
	}
	// 再启动一次：同一个数据目录，记录还在
	if err := Start(dir, "Pixel 8", "2.7.0", host); err != nil {
		t.Fatal(err)
	}
	client2, ctx2 := dial(t, dir)
	if cfg, err := client2.GetConfig(ctx2, &pb.Empty{}); err != nil || !cfg.GetKeepHistoryForever() {
		t.Fatalf("重启后应保留永久保留设置：%v, %v", cfg, err)
	}
	hist, err = client2.ListHistory(ctx2, &pb.ListHistoryRequest{Limit: 10})
	if err != nil || len(hist.GetRecords()) != 1 {
		t.Fatalf("重启后的复制记录 = %v, %v", hist.GetRecords(), err)
	}
	Stop()

	// 停止后不应残留大量 goroutine（允许少量运行时与 gRPC 的后台协程收尾）
	deadline := time.Now().Add(5 * time.Second)
	for runtime.NumGoroutine() > before+8 && time.Now().Before(deadline) {
		time.Sleep(100 * time.Millisecond)
	}
	if n := runtime.NumGoroutine(); n > before+8 {
		buf := make([]byte, 1<<16)
		t.Errorf("停止后还剩 %d 个 goroutine（启动前 %d）\n%s", n, before, buf[:runtime.Stack(buf, true)])
	}
}

func TestServicePairingAndDirectTransfer(t *testing.T) {
	// 没有局域网发现和 TURN，配对经服务器，内容只能经直连送达。
	server := httptest.NewServer(signal.NewServer(signal.Options{}))
	t.Cleanup(server.Close)
	url := "ws" + strings.TrimPrefix(server.URL, "http") + "/signal"
	// Hosted Windows runners may block UDP addressed to their own NIC.
	// Two virtual interfaces exercise the real ICE and data channels portably.
	network, err := vnet.NewRouter(&vnet.RouterConfig{
		CIDR: "192.0.2.0/24", LoggerFactory: logging.NewDefaultLoggerFactory(),
	})
	if err != nil {
		t.Fatal(err)
	}
	if err := network.Start(); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = network.Stop() })

	newPhone := func(name, ip string, serviceEnabled bool) (string, pb.DaemonServiceClient, context.Context) {
		t.Helper()
		dir := t.TempDir()
		paths := config.PathsUnder(dir)
		if err := paths.EnsureDirs(); err != nil {
			t.Fatal(err)
		}
		cfg := config.Default()
		cfg.LANDisabled = true
		cfg.OnlyOwnSTUN = true
		if serviceEnabled {
			cfg.ServiceMode = "custom"
			cfg.CustomSignalingURL = url
		}
		if err := config.Save(paths, cfg); err != nil {
			t.Fatal(err)
		}
		adapter, err := vnet.NewNet(&vnet.NetConfig{StaticIPs: []string{ip}})
		if err != nil {
			t.Fatal(err)
		}
		if err := network.AddNet(adapter); err != nil {
			t.Fatal(err)
		}
		phone, err := start(dir, name, "test", &fakeHost{}, adapter)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(phone.stop)
		client, ctx := dial(t, dir)
		ctx, cancel := context.WithTimeout(ctx, time.Minute)
		t.Cleanup(cancel)
		return dir, client, ctx
	}
	setMode := func(client pb.DaemonServiceClient, ctx context.Context, mode pb.ServiceMode) {
		t.Helper()
		cfg, err := client.GetConfig(ctx, &pb.Empty{})
		if err != nil {
			t.Fatal(err)
		}
		cfg.ServiceMode = mode
		cfg.CustomSignalingUrl = url
		if _, err := client.UpdateConfig(ctx, cfg); err != nil {
			t.Fatal(err)
		}
	}
	aDir, a, aCtx := newPhone("Phone A", "192.0.2.10", false)
	_, b, bCtx := newPhone("Phone B", "192.0.2.20", true)
	setMode(a, aCtx, pb.ServiceMode_SERVICE_MODE_CUSTOM)
	connectedToService := func(client pb.DaemonServiceClient, ctx context.Context) bool {
		s, err := client.GetStatus(ctx, &pb.Empty{})
		return err == nil && s.GetSignalingConnected() && !s.GetLanEnabled()
	}
	waitForMobile(t, "两台设备的信令已连接", func() bool {
		return connectedToService(a, aCtx) && connectedToService(b, bCtx)
	})
	cfg, err := config.Load(config.PathsUnder(aDir))
	if err != nil || cfg.EffectiveSignalingURL() != url {
		t.Fatalf("服务设置未保存: addr=%q err=%v", cfg.EffectiveSignalingURL(), err)
	}

	events, err := a.Subscribe(aCtx, &pb.SubscribeRequest{})
	if err != nil {
		t.Fatal(err)
	}
	if _, err := events.Recv(); err != nil { // 首条状态保证订阅已经就绪
		t.Fatal(err)
	}
	code, err := a.CreatePairingCode(aCtx, &pb.Empty{})
	if err != nil {
		t.Fatal(err)
	}
	paired, err := b.RedeemPairingCode(bCtx, &pb.RedeemPairingCodeRequest{Code: code.GetCode()})
	if err != nil {
		t.Fatal(err)
	}
	for {
		event, err := events.Recv()
		if err != nil {
			t.Fatal(err)
		}
		if session := event.GetDeviceChanged().GetPairingSession(); session != "" {
			if _, err := a.ConfirmPairing(aCtx, &pb.ConfirmPairingRequest{PairingSession: session, Accept: true}); err != nil {
				t.Fatal(err)
			}
			break
		}
	}
	if _, err := b.ConfirmPairing(bCtx, &pb.ConfirmPairingRequest{PairingSession: paired.GetPairingSession(), Accept: true}); err != nil {
		t.Fatal(err)
	}
	direct := func(client pb.DaemonServiceClient, ctx context.Context) *pb.Device {
		devices, err := client.ListDevices(ctx, &pb.Empty{})
		if err != nil {
			t.Fatal(err)
		}
		for _, d := range devices.GetPeers() {
			if d.GetConnection() == pb.ConnectionKind_CONNECTION_KIND_DIRECT && !d.GetLanReachable() && d.GetReceivesFiles() {
				return d
			}
		}
		return nil
	}
	var receiver *pb.Device
	waitForMobile(t, "双方建立直连并已交换收发文件能力", func() bool {
		receiver = direct(a, aCtx)
		return receiver != nil && direct(b, bCtx) != nil
	})

	const message = "Phone B to Phone A"
	if _, err := b.SubmitText(bCtx, &pb.SubmitTextRequest{Text: message}); err != nil {
		t.Fatal(err)
	}
	waitForMobile(t, "A 收到 B 的文字", func() bool {
		history, err := a.ListHistory(aCtx, &pb.ListHistoryRequest{Limit: 1})
		return err == nil && len(history.GetRecords()) == 1 && history.GetRecords()[0].GetTextPreview() == message
	})

	path := filepath.Join(t.TempDir(), "from-a.txt")
	const contents = "Phone A to Phone B"
	if err := os.WriteFile(path, []byte(contents), 0o600); err != nil {
		t.Fatal(err)
	}
	if _, err := a.SendFiles(aCtx, &pb.SendFilesRequest{DeviceId: receiver.GetId(), Paths: []string{path}}); err != nil {
		t.Fatal(err)
	}
	waitForMobile(t, "B 收到 A 的文件", func() bool {
		list, err := b.ListTransfers(bCtx, &pb.ListTransfersRequest{Limit: 1})
		if err != nil || len(list.GetTransfers()) == 0 || list.GetTransfers()[0].GetStatus() != "done" {
			return false
		}
		received := list.GetTransfers()[0]
		if received.GetRelayed() || len(received.GetPaths()) != 1 {
			t.Fatalf("文件没有直接送达: %v", received)
		}
		got, err := os.ReadFile(received.GetPaths()[0])
		if err != nil || string(got) != contents {
			t.Fatalf("收到的文件内容不一致: %q, %v", got, err)
		}
		return true
	})

	setMode(a, aCtx, pb.ServiceMode_SERVICE_MODE_LAN)
	waitForMobile(t, "关闭服务后断开信令和直连", func() bool {
		s, err := a.GetStatus(aCtx, &pb.Empty{})
		return err == nil && !s.GetServerConfigured() && !s.GetSignalingConnected() && direct(a, aCtx) == nil
	})
	setMode(a, aCtx, pb.ServiceMode_SERVICE_MODE_CUSTOM)
	waitForMobile(t, "再次开启后自动恢复已配对的直连", func() bool {
		return direct(a, aCtx) != nil && direct(b, bCtx) != nil
	})
}

func waitForMobile(t *testing.T, what string, check func() bool) {
	t.Helper()
	deadline := time.Now().Add(15 * time.Second)
	for !check() {
		if time.Now().After(deadline) {
			t.Fatalf("等不到：%s", what)
		}
		time.Sleep(50 * time.Millisecond)
	}
}
