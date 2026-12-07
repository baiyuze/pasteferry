package main

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"context"
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"

	"google.golang.org/protobuf/proto"

	"github.com/baiyuze/pasteferry/client-core/internal/update"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

type mutableDaemonServer struct {
	queryServer
	mu          sync.Mutex
	cfg         *pb.Config
	unpairedID  string
	reconnectID string
	resumedID   string
	cancelledID string
	transfers   []*pb.Transfer
}

func newMutableDaemonServer() *mutableDaemonServer {
	return &mutableDaemonServer{
		queryServer: queryServer{
			devices: &pb.ListDevicesResponse{
				Self: &pb.Device{Id: "self", Name: "headless-box"},
				Peers: []*pb.Device{
					{Id: "dev-mac-1", Name: "MacBook Pro", Platform: "macos", Online: true, Connection: pb.ConnectionKind_CONNECTION_KIND_RELAY},
				},
			},
		},
		cfg: &pb.Config{
			DeviceName:           "headless-box",
			ServiceMode:          pb.ServiceMode_SERVICE_MODE_LAN,
			RealtimeSyncDisabled: true,
			QuickPasteDisabled:   true,
		},
		transfers: []*pb.Transfer{
			{Id: "abcdef123456", DeviceName: "MacBook Pro", Status: "interrupted"},
		},
	}
}

func (s *mutableDaemonServer) GetConfig(context.Context, *pb.Empty) (*pb.Config, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	return proto.Clone(s.cfg).(*pb.Config), nil
}

func (s *mutableDaemonServer) UpdateConfig(_ context.Context, in *pb.Config) (*pb.Config, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.cfg = proto.Clone(in).(*pb.Config)
	return proto.Clone(s.cfg).(*pb.Config), nil
}

func (s *mutableDaemonServer) CheckReceiveDir(_ context.Context, req *pb.CheckReceiveDirRequest) (*pb.CheckReceiveDirResponse, error) {
	st, err := os.Stat(req.GetPath())
	if err != nil || !st.IsDir() {
		return &pb.CheckReceiveDirResponse{Ok: false, Error: "not_directory"}, nil
	}
	return &pb.CheckReceiveDirResponse{Ok: true, Path: req.GetPath()}, nil
}

func (s *mutableDaemonServer) Unpair(_ context.Context, req *pb.UnpairRequest) (*pb.Empty, error) {
	s.mu.Lock()
	s.unpairedID = req.GetDeviceId()
	s.mu.Unlock()
	return &pb.Empty{}, nil
}

func (s *mutableDaemonServer) Reconnect(_ context.Context, req *pb.ReconnectRequest) (*pb.ReconnectResponse, error) {
	s.mu.Lock()
	s.reconnectID = req.GetDeviceId()
	s.mu.Unlock()
	return &pb.ReconnectResponse{Kind: pb.ConnectionKind_CONNECTION_KIND_DIRECT}, nil
}

func (s *mutableDaemonServer) ListTransfers(context.Context, *pb.ListTransfersRequest) (*pb.ListTransfersResponse, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	return &pb.ListTransfersResponse{Transfers: s.transfers}, nil
}

func (s *mutableDaemonServer) ResumeTransfer(_ context.Context, req *pb.TransferRef) (*pb.Empty, error) {
	s.mu.Lock()
	s.resumedID = req.GetId()
	s.mu.Unlock()
	return &pb.Empty{}, nil
}

func (s *mutableDaemonServer) CancelTransfer(_ context.Context, req *pb.TransferRef) (*pb.Empty, error) {
	s.mu.Lock()
	s.cancelledID = req.GetId()
	s.mu.Unlock()
	return &pb.Empty{}, nil
}

func TestHelpFlagsAndSubcommands(t *testing.T) {
	for _, args := range [][]string{
		{"-h"},
		{"--help"},
		{"help"},
		{"help", "config"},
		{"help", "service"},
		{"help", "update"},
		{"config", "--help"},
		{"service", "-h"},
		{"send", "--help"},
		{"update", "-h"},
	} {
		out, stderr, code := invokeCLI(t, args...)
		if code != 0 || stderr != "" || !strings.Contains(out, "用法:") {
			t.Fatalf("help %v: exit=%d stdout=%q stderr=%q", args, code, out, stderr)
		}
	}
	_, stderr, code := invokeCLI(t, "help", "no-such-cmd")
	if code == 0 || !strings.Contains(stderr, "未知命令") {
		t.Fatalf("expected error on unknown help topic: code=%d stderr=%q", code, stderr)
	}
}

func TestConfigSetAndDeviceTransferManagement(t *testing.T) {
	s := newMutableDaemonServer()
	dir := startQueryServer(t, &s.queryServer)
	// Replace the registered gRPC server with mutableDaemonServer using a fresh endpoint
	dir = startCustomServer(t, s)

	inbox := filepath.Join(t.TempDir(), "inbox")
	cases := []struct {
		args []string
		want string
	}{
		{[]string{"config", "set", "name", "nas-01"}, "nas-01"},
		{[]string{"config", "set", "service", "official"}, "官方服务"},
		{[]string{"config", "set", "service", "ws://10.0.0.8:8787/signal"}, "ws://10.0.0.8:8787/signal"},
		{[]string{"config", "set", "service", "lan"}, "仅局域网"},
		{[]string{"config", "set", "receive-dir", inbox}, inbox},
		{[]string{"config", "set", "receive", "off"}, "关闭"},
		{[]string{"config", "set", "receive-from", "everyone"}, "everyone"},
		{[]string{"config", "set", "lan", "off"}, "关闭"},
		{[]string{"config", "set", "only-own-stun", "on"}, "true"},
		{[]string{"config", "set", "update-check", "off"}, "关闭"},
	}
	for _, c := range cases {
		out, stderr, code := invokeCLI(t, append([]string{"-data-dir", dir}, c.args...)...)
		if code != 0 || stderr != "" || !strings.Contains(out, c.want) {
			t.Fatalf("%v: code=%d stdout=%q stderr=%q (want %q)", c.args, code, out, stderr, c.want)
		}
	}

	// 无效的信令 URL 应被拒绝
	if _, stderr, code := invokeCLI(t, "-data-dir", dir, "config", "set", "service", "http://bad-scheme"); code == 0 || stderr == "" {
		t.Fatalf("expected bad service URL to fail")
	}

	// reconnect / unpair / resume / cancel
	out, stderr, code := invokeCLI(t, "-data-dir", dir, "reconnect", "macbook pro")
	if code != 0 || stderr != "" || !strings.Contains(out, "直连") || s.reconnectID != "dev-mac-1" {
		t.Fatalf("reconnect: %d %q %q id=%q", code, out, stderr, s.reconnectID)
	}
	out, stderr, code = invokeCLI(t, "-data-dir", dir, "resume", "abcdef")
	if code != 0 || stderr != "" || s.resumedID != "abcdef123456" {
		t.Fatalf("resume: %d %q %q id=%q", code, out, stderr, s.resumedID)
	}
	out, stderr, code = invokeCLI(t, "-data-dir", dir, "cancel", "abcdef")
	if code != 0 || stderr != "" || s.cancelledID != "abcdef123456" {
		t.Fatalf("cancel: %d %q %q id=%q", code, out, stderr, s.cancelledID)
	}
	out, stderr, code = invokeCLI(t, "-data-dir", dir, "unpair", "MacBook Pro")
	if code != 0 || stderr != "" || s.unpairedID != "dev-mac-1" {
		t.Fatalf("unpair: %d %q %q id=%q", code, out, stderr, s.unpairedID)
	}
}

func startCustomServer(t *testing.T, srv pb.DaemonServiceServer) string {
	t.Helper()
	// Reuse the exact auth interceptor convention from startQueryServer
	return startAuthGRPCServer(t, srv)
}

func TestRunCLIUpdateCheckAndInstall(t *testing.T) {
	pub, priv, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	pkgBytes := buildCLITarGz(t, "pasteferry-cli-linux-amd64", map[string]string{
		"pasteferryd":    "#!/bin/sh\necho daemon-2.16.0\n",
		"pasteferry-cli": "#!/bin/sh\necho cli-2.16.0\n",
	})
	sum := sha256.Sum256(pkgBytes)

	var srvURL string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/latest.json", "/latest.json.sig":
			m := update.Manifest{
				Schema:  update.Schema,
				Latest:  "2.16.0",
				Date:    "2026-12-07",
				Mirrors: []update.Mirror{{Source: "test", Base: srvURL + "/pkg/"}},
				Assets: map[string]update.Asset{
					"linux-amd64-cli": {
						Name:   "pasteferry-cli-linux-amd64.tar.gz",
						Size:   int64(len(pkgBytes)),
						SHA256: hex.EncodeToString(sum[:]),
					},
				},
				Releases: []update.Release{
					{
						Version: "2.16.0",
						Date:    "2026-12-07",
						Notes: map[string]update.Notes{
							"zh-Hans": {Changes: []string{"支持 Linux 无桌面命令行在线升级"}},
							"en":      {Changes: []string{"Headless Linux CLI online update"}},
						},
					},
				},
			}
			raw, _ := json.Marshal(m)
			if strings.HasSuffix(r.URL.Path, ".sig") {
				sig := base64.StdEncoding.EncodeToString(ed25519.Sign(priv, raw)) + "\n"
				w.Write([]byte(sig))
				return
			}
			w.Write(raw)
		case "/pkg/pasteferry-cli-linux-amd64.tar.gz":
			w.Write(pkgBytes)
		default:
			http.NotFound(w, r)
		}
	}))
	defer srv.Close()
	srvURL = srv.URL

	installDir := t.TempDir()
	if err := os.WriteFile(filepath.Join(installDir, "pasteferryd"), []byte("old-d"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(installDir, "pasteferry-cli"), []byte("old-cli"), 0o755); err != nil {
		t.Fatal(err)
	}

	// 1. -check 只检查，不覆盖二进制
	var checkOut bytes.Buffer
	err = runCLIUpdate(context.Background(), cliUpdateOptions{
		CurrentVersion: "2.15.1",
		DataRoot:       t.TempDir(),
		InstallDir:     installDir,
		AssetKey:       "linux-amd64-cli",
		ArchiveSubdir:  "pasteferry-cli-linux-amd64",
		CheckOnly:      true,
		Lang:           "zh-Hans",
		HTTP:           update.NewHTTPClient(),
		Sources:        []update.Source{{Name: "test", Manifest: srv.URL + "/latest.json"}},
		Keys:           []ed25519.PublicKey{pub},
		Stdout:         &checkOut,
	})
	if err != nil {
		t.Fatalf("check failed: %v", err)
	}
	if !strings.Contains(checkOut.String(), "2.16.0") || !strings.Contains(checkOut.String(), "支持 Linux 无桌面命令行在线升级") {
		t.Fatalf("unexpected check output: %s", checkOut.String())
	}
	if got, _ := os.ReadFile(filepath.Join(installDir, "pasteferryd")); string(got) != "old-d" {
		t.Fatalf("check mode modified binary: %q", got)
	}

	// 2. 桌面版目录保护（存在 pasteferry GUI 二进制时拒绝用 CLI 包覆盖）
	guiMarker := filepath.Join(installDir, "pasteferry")
	os.WriteFile(guiMarker, []byte("gui"), 0o755)
	err = runCLIUpdate(context.Background(), cliUpdateOptions{
		CurrentVersion: "2.15.1",
		DataRoot:       t.TempDir(),
		InstallDir:     installDir,
		AssetKey:       "linux-amd64-cli",
		ArchiveSubdir:  "pasteferry-cli-linux-amd64",
		AssumeYes:      true,
		HTTP:           update.NewHTTPClient(),
		Sources:        []update.Source{{Name: "test", Manifest: srv.URL + "/latest.json"}},
		Keys:           []ed25519.PublicKey{pub},
		Stdout:         &bytes.Buffer{},
	})
	if err == nil || !strings.Contains(err.Error(), "桌面图形版") {
		t.Fatalf("expected desktop guard error, got: %v", err)
	}
	os.Remove(guiMarker)

	// 3. 正式升级（-y）：下载验签、原子替换两个二进制并触发服务重启
	restarted := false
	var upOut bytes.Buffer
	err = runCLIUpdate(context.Background(), cliUpdateOptions{
		CurrentVersion: "2.15.1",
		DataRoot:       t.TempDir(),
		InstallDir:     installDir,
		AssetKey:       "linux-amd64-cli",
		ArchiveSubdir:  "pasteferry-cli-linux-amd64",
		AssumeYes:      true,
		Lang:           "zh-Hans",
		HTTP:           update.NewHTTPClient(),
		Sources:        []update.Source{{Name: "test", Manifest: srv.URL + "/latest.json"}},
		Keys:           []ed25519.PublicKey{pub},
		Stdout:         &upOut,
		RestartService: func() (bool, error) {
			restarted = true
			return true, nil
		},
	})
	if err != nil {
		t.Fatalf("upgrade failed: %v", err)
	}
	if !restarted {
		t.Fatal("expected RestartService to be called")
	}
	gotD, err := os.ReadFile(filepath.Join(installDir, "pasteferryd"))
	if err != nil || !strings.Contains(string(gotD), "daemon-2.16.0") {
		t.Fatalf("pasteferryd not updated: %q, %v", gotD, err)
	}
	gotCLI, err := os.ReadFile(filepath.Join(installDir, "pasteferry-cli"))
	if err != nil || !strings.Contains(string(gotCLI), "cli-2.16.0") {
		t.Fatalf("pasteferry-cli not updated: %q, %v", gotCLI, err)
	}

	// 4. 已是最新版时不重复下载
	var sameOut bytes.Buffer
	err = runCLIUpdate(context.Background(), cliUpdateOptions{
		CurrentVersion: "2.16.0",
		DataRoot:       t.TempDir(),
		InstallDir:     installDir,
		AssetKey:       "linux-amd64-cli",
		ArchiveSubdir:  "pasteferry-cli-linux-amd64",
		AssumeYes:      true,
		HTTP:           update.NewHTTPClient(),
		Sources:        []update.Source{{Name: "test", Manifest: srv.URL + "/latest.json"}},
		Keys:           []ed25519.PublicKey{pub},
		Stdout:         &sameOut,
	})
	if err != nil || !strings.Contains(sameOut.String(), "已是最新版本") {
		t.Fatalf("latest check failed: err=%v out=%q", err, sameOut.String())
	}
}

func buildCLITarGz(t *testing.T, top string, files map[string]string) []byte {
	t.Helper()
	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	tw := tar.NewWriter(gz)
	_ = tw.WriteHeader(&tar.Header{Name: top + "/", Typeflag: tar.TypeDir, Mode: 0o755})
	for name, body := range files {
		_ = tw.WriteHeader(&tar.Header{
			Name:     top + "/" + name,
			Typeflag: tar.TypeReg,
			Mode:     0o755,
			Size:     int64(len(body)),
		})
		_, _ = tw.Write([]byte(body))
	}
	_ = tw.Close()
	_ = gz.Close()
	return buf.Bytes()
}
