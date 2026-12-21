package p2p

import (
	"context"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/gateway"
	"github.com/baiyuze/pasteferry/client-core/internal/identity"
)

// relayedPeer 搭一对经官方中转的连接：中转那条已连通，直连那条没连上。
// 对端 id 取字典序最大的值，让本端是负责重试直连的发起方。
func relayedPeer(t *testing.T) (*Manager, string, *Peer) {
	t.Helper()
	id := identity.FromSeed(make([]byte, 32))
	c, err := gateway.NewClient(id, "http://127.0.0.1:1", nil)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(c.Close)
	m := NewManager(ManagerOptions{SelfID: id.DeviceID, Gateway: c, Official: func() bool { return true }, DisableEgressProbe: true})
	t.Cleanup(m.Close)

	const peerID = "zzzzzzzzzzzzzzzzzzzzzzzzzz"
	relay, err := NewPeer(PeerOptions{DeviceID: peerID, SelfID: id.DeviceID, ForceRelay: true})
	if err != nil {
		t.Fatal(err)
	}
	relay.mu.Lock()
	relay.state = StateRelay
	relay.mu.Unlock()
	direct, err := NewPeer(PeerOptions{DeviceID: peerID, SelfID: id.DeviceID})
	if err != nil {
		t.Fatal(err)
	}
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	m.mu.Lock()
	m.relays[peerID] = &officialAttempt{id: "attempt", ctx: ctx, cancel: cancel, peer: relay}
	m.peers[peerID] = direct
	m.mu.Unlock()
	return m, peerID, direct
}

func TestOfficialDirectRetryBacksOff(t *testing.T) {
	m, _, direct := relayedPeer(t)
	now := time.Now()
	if due := m.officialRetryDue(now); len(due) != 0 {
		t.Fatalf("retried direct right after switching to the relay: %d", len(due))
	}

	// 每次重试之后的间隔逐次拉长，最后停在最长的那一段
	var got []time.Duration
	last := now
	for at := now; at.Before(now.Add(3 * time.Hour)); at = at.Add(10 * time.Second) {
		due := m.officialRetryDue(at)
		if len(due) == 0 {
			continue
		}
		if len(due) != 1 || due[0] != direct {
			t.Fatalf("unexpected peers due: %v", due)
		}
		got = append(got, at.Sub(last))
		last = at
	}
	want := []time.Duration{30 * time.Second, time.Minute, 2 * time.Minute, 5 * time.Minute, 15 * time.Minute,
		30 * time.Minute, 30 * time.Minute, 30 * time.Minute, 30 * time.Minute}
	if len(got) < len(want) {
		t.Fatalf("retries at %v, want at least %v", got, want)
	}
	for i, w := range want {
		if got[i] != w {
			t.Fatalf("retry %d after %v, want %v (all: %v)", i, got[i], w, got)
		}
	}
	// 三小时里重试约 10 次；以前每 30 秒一次，是 360 次
	if len(got) > 12 {
		t.Fatalf("%d retries in three hours", len(got))
	}
}

func TestOfficialDirectRetryStartsOverOnNewRelay(t *testing.T) {
	m, id, _ := relayedPeer(t)
	now := time.Now()
	m.officialRetryDue(now)
	for i := range 6 {
		m.officialRetryDue(now.Add(time.Duration(i+1) * time.Hour))
	}

	// 中转断了又重建：新的中转连接从第一段间隔重新计时
	m.mu.Lock()
	old := m.relays[id]
	m.relays[id] = &officialAttempt{id: "replacement", ctx: old.ctx, cancel: old.cancel, peer: old.peer}
	m.mu.Unlock()
	later := now.Add(10 * time.Hour)
	if due := m.officialRetryDue(later); len(due) != 0 {
		t.Fatal("retried direct right after the relay was replaced")
	}
	if due := m.officialRetryDue(later.Add(30 * time.Second)); len(due) != 1 {
		t.Fatal("did not retry 30 seconds after the relay was replaced")
	}
}

func TestOfficialDirectRetryStartsOverAfterNetworkChange(t *testing.T) {
	m, _, _ := relayedPeer(t)
	now := time.Now()
	m.officialRetryDue(now)
	for i := range 6 {
		m.officialRetryDue(now.Add(time.Duration(i+1) * time.Hour))
	}
	m.resetDirectRetry()
	later := now.Add(7 * time.Hour)
	m.officialRetryDue(later)
	if due := m.officialRetryDue(later.Add(30 * time.Second)); len(due) != 1 {
		t.Fatal("did not retry soon after the local network changed")
	}
}

func TestOfficialDirectRetryOnlyByOfferer(t *testing.T) {
	m, id, _ := relayedPeer(t)
	m.mu.Lock()
	a, p := m.relays[id], m.peers[id]
	delete(m.relays, id)
	delete(m.peers, id)
	// 对端 id 比本端小：本端是应答方，由对方来重试
	m.relays["2"], m.peers["2"] = a, p
	m.mu.Unlock()
	now := time.Now()
	for i := range 10 {
		if due := m.officialRetryDue(now.Add(time.Duration(i) * time.Hour)); len(due) != 0 {
			t.Fatal("answerer retried direct")
		}
	}
}
