package signaling_test

import (
	"context"
	"fmt"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/identity"
	"github.com/baiyuze/pasteferry/client-core/internal/transport/signaling"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
	"github.com/baiyuze/pasteferry/server/signal"
)

// TestReconnectFetchesFreshTURNCredentials：TURN 凭证只在连接认证后下发一次，
// Reconnect 要马上重连并拿到一份新的，否则长期不断线的设备凭证过期后中转再也连不上。
func TestReconnectFetchesFreshTURNCredentials(t *testing.T) {
	var issued atomic.Int64
	mux := http.NewServeMux()
	mux.Handle("/signal", signal.NewServer(signal.Options{ICEServers: func(deviceID string) []*pb.IceServer {
		n := issued.Add(1)
		return []*pb.IceServer{{Urls: []string{"turn:127.0.0.1:3478?transport=udp"},
			Username: fmt.Sprintf("%d:%s", time.Now().Add(12*time.Hour).Unix(), deviceID), Credential: fmt.Sprint(n)}}
	}}))
	srv := httptest.NewServer(mux)
	t.Cleanup(srv.Close)

	id, err := identity.LoadOrCreate(filepath.Join(t.TempDir(), "identity.json"))
	if err != nil {
		t.Fatal(err)
	}
	configs := make(chan string, 4)
	c := signaling.New(signaling.Options{
		Identity:   id,
		URL:        "ws" + strings.TrimPrefix(srv.URL, "http") + "/signal",
		DeviceInfo: func() (string, string, []string) { return "test", "test", nil },
		Handlers: signaling.Handlers{OnIceConfig: func(servers []*pb.IceServer) {
			configs <- servers[0].GetCredential()
		}},
	})
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	go c.Run(ctx)

	recv := func() string {
		t.Helper()
		select {
		case got := <-configs:
			return got
		case <-time.After(5 * time.Second):
			t.Fatal("no ICE config received")
			return ""
		}
	}
	if first := recv(); first != "1" {
		t.Fatalf("first credential %q", first)
	}
	if off := c.ClockOffset(); off < -2*time.Second || off > 2*time.Second {
		t.Fatalf("clock offset against a local server is %v", off)
	}

	start := time.Now()
	c.Reconnect("refresh TURN credentials")
	if second := recv(); second != "2" {
		t.Fatalf("after Reconnect got credential %q, want a freshly issued one", second)
	}
	// 主动重连不走断线退避
	if d := time.Since(start); d > 3*time.Second {
		t.Fatalf("reconnect took %v", d)
	}
}
