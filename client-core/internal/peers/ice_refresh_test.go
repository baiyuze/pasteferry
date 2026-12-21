package peers

import (
	"fmt"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
	"github.com/baiyuze/pasteferry/server/signal"
)

func TestICERefreshAtBeforeCredentialsExpire(t *testing.T) {
	now := time.Date(2026, 12, 20, 1, 10, 0, 0, time.Local)
	exp := now.Add(12 * time.Hour)
	turn := &pb.IceServer{Urls: []string{"turn:203.0.113.1:3478"}, Username: "u", Credential: "p", ExpiresAtUnix: exp.Unix()}

	got := iceRefreshAt([]*pb.IceServer{turn}, now, 0)
	if want := now.Add(10*time.Hour + 30*time.Minute); !got.Equal(want) {
		t.Fatalf("refresh at %v, want %v", got, want)
	}
	if !got.Before(exp) {
		t.Fatal("refresh is not before the credentials expire")
	}
}

func TestICERefreshAtUsesServerClock(t *testing.T) {
	// 本机时钟慢了三天（虚拟机休眠后常见）：到期时间按服务器的钟算，仍在剩余 12 小时的八分之七处换
	server := time.Date(2026, 12, 20, 1, 10, 0, 0, time.Local)
	local := server.Add(-72 * time.Hour)
	turn := &pb.IceServer{Username: "u", ExpiresAtUnix: server.Add(12 * time.Hour).Unix()}
	got := iceRefreshAt([]*pb.IceServer{turn}, local, server.Sub(local))
	if want := local.Add(10*time.Hour + 30*time.Minute); !got.Equal(want) {
		t.Fatalf("refresh at %v, want %v", got, want)
	}
}

func TestICERefreshAtReadsExpiryFromUsername(t *testing.T) {
	// 没填 expires_at_unix 的服务器：TURN REST 约定的用户名「到期时间:设备」里也有到期时间
	now := time.Date(2026, 12, 20, 1, 10, 0, 0, time.Local)
	turn := &pb.IceServer{Username: fmt.Sprintf("%d:device", now.Add(12*time.Hour).Unix())}
	got := iceRefreshAt([]*pb.IceServer{turn}, now, 0)
	if want := now.Add(10*time.Hour + 30*time.Minute); !got.Equal(want) {
		t.Fatalf("refresh at %v, want %v", got, want)
	}
}

func TestICERefreshAtPicksEarliestTURN(t *testing.T) {
	now := time.Date(2026, 12, 20, 1, 10, 0, 0, time.Local)
	servers := []*pb.IceServer{
		{Urls: []string{"stun:203.0.113.1:3478"}},
		{Username: "a", ExpiresAtUnix: now.Add(12 * time.Hour).Unix()},
		{Username: "b", ExpiresAtUnix: now.Add(8 * time.Hour).Unix()},
	}
	if got, want := iceRefreshAt(servers, now, 0), now.Add(7*time.Hour); !got.Equal(want) {
		t.Fatalf("refresh at %v, want %v", got, want)
	}
}

func TestICERefreshAtNothingToRefresh(t *testing.T) {
	now := time.Now()
	for _, servers := range [][]*pb.IceServer{
		nil,
		{{Urls: []string{"stun:203.0.113.1:3478"}}},
		{{Username: "static-user", Credential: "secret"}},
	} {
		if got := iceRefreshAt(servers, now, 0); !got.IsZero() {
			t.Fatalf("%v: refresh at %v, want none", servers, got)
		}
	}
}

func TestICERefreshAtNotTooSoon(t *testing.T) {
	// 有效期很短或本机时钟快了：至少隔一分钟，不会接连重连信令
	now := time.Now()
	for _, life := range []time.Duration{10 * time.Second, -time.Hour} {
		turn := &pb.IceServer{Username: "u", ExpiresAtUnix: now.Add(life).Unix()}
		got := iceRefreshAt([]*pb.IceServer{turn}, now, 0)
		if d := got.Sub(now.Round(0)); d != iceRefreshMin {
			t.Fatalf("life %v: refresh after %v, want %v", life, d, iceRefreshMin)
		}
	}
}

func TestICERefreshAtIgnoresMonotonicClock(t *testing.T) {
	// 返回值要按墙上时间比较：睡眠时单调时钟停走，带着它比较会在醒来很久后才发觉过期
	turn := &pb.IceServer{Username: "u", ExpiresAtUnix: time.Now().Add(12 * time.Hour).Unix()}
	got := iceRefreshAt([]*pb.IceServer{turn}, time.Now(), 0)
	if got != got.Round(0) {
		t.Fatal("refresh time carries a monotonic clock reading")
	}
}

// TestDeviceRefreshesTURNCredentialsBeforeExpiry 串起整条路径：连上服务器后记下何时换凭证，
// 到时间就重连信令、拿到一份新签发的凭证。以前一直不断线的设备 12 小时后中转就再也连不上。
func TestDeviceRefreshesTURNCredentialsBeforeExpiry(t *testing.T) {
	var issued atomic.Int64
	srv := httptest.NewServer(signal.NewServer(signal.Options{ICEServers: func(id string) []*pb.IceServer {
		issued.Add(1)
		exp := time.Now().Add(12 * time.Hour).Unix()
		return []*pb.IceServer{{Urls: []string{"turn:127.0.0.1:3478?transport=udp"},
			Username: fmt.Sprintf("%d:%s", exp, id), Credential: "secret", ExpiresAtUnix: exp}}
	}}))
	t.Cleanup(srv.Close)
	cfg := config.Default()
	cfg.SignalingURL = "ws" + strings.TrimPrefix(srv.URL, "http") + "/signal"
	cfg.LANDisabled = true
	cfg.OnlyOwnSTUN = true
	d := newDevice(t, "a", nil, cfg)

	refreshAt := func() time.Time {
		d.m.mu.RLock()
		defer d.m.mu.RUnlock()
		return d.m.iceRefreshAt
	}
	waitFor(t, "收到中转凭证", func() bool { return d.m.Connected() && !refreshAt().IsZero() })
	first := refreshAt()
	if wait := time.Until(first); wait < 10*time.Hour || wait > 11*time.Hour {
		t.Fatalf("will refresh in %v, want about 10.5h", wait)
	}

	d.m.refreshICEIfDue(time.Now().Add(9 * time.Hour))
	if n := issued.Load(); n != 1 {
		t.Fatalf("refreshed before it was due: %d credentials issued", n)
	}

	d.m.refreshICEIfDue(time.Now().Add(11 * time.Hour))
	waitFor(t, "换到新凭证", func() bool { return issued.Load() == 2 && d.m.Connected() && !refreshAt().IsZero() })
	if !refreshAt().After(first) {
		t.Fatalf("next refresh %v is not after the previous one %v", refreshAt(), first)
	}
}
