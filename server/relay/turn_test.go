package relay

import (
	"errors"
	"fmt"
	"net"
	"testing"
	"time"

	"github.com/pion/turn/v4"
)

func startTURN(t *testing.T, ttl time.Duration) *Server {
	t.Helper()
	probe, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	port := probe.LocalAddr().(*net.UDPAddr).Port
	_ = probe.Close()
	s, err := New(Options{PublicIP: "127.0.0.1", ListenIP: "127.0.0.1", Port: port, Secret: "test", CredentialTTL: ttl})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = s.Close() })
	return s
}

// dialTURN 用给定的凭证从一个新端口连上 TURN，返回客户端（还没申请中转地址）和它的本地地址。
func dialTURN(t *testing.T, s *Server, c Credential) (*turn.Client, net.Addr) {
	t.Helper()
	conn, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = conn.Close() })
	addr := net.JoinHostPort(s.publicIP, itoa(s.port))
	client, err := turn.NewClient(&turn.ClientConfig{STUNServerAddr: addr, TURNServerAddr: addr,
		Username: c.Username, Password: c.Password, Realm: "pasteferry", Conn: conn, RTO: 100 * time.Millisecond})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(client.Close)
	if err := client.Listen(); err != nil {
		t.Fatal(err)
	}
	return client, conn.LocalAddr()
}

func itoa(n int) string { return (&net.UDPAddr{Port: n}).String()[1:] }

// sendVia 经中转发一个包给 peer，peer 要能收到。发往新地址前客户端会先发 CreatePermission，它要鉴权。
func sendVia(relay net.PacketConn, peer net.PacketConn, payload string) error {
	if _, err := relay.WriteTo([]byte(payload), peer.LocalAddr()); err != nil {
		return err
	}
	_ = peer.SetReadDeadline(time.Now().Add(3 * time.Second))
	buf := make([]byte, 64)
	n, _, err := peer.ReadFrom(buf)
	if err != nil {
		return err
	}
	if string(buf[:n]) != payload {
		return errors.New("peer got " + string(buf[:n]))
	}
	return nil
}

func newPeerSocket(t *testing.T) net.PacketConn {
	t.Helper()
	peer, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = peer.Close() })
	return peer
}

// TestEstablishedRelayKeepsWorkingAfterCredentialsExpire：凭证过期后，已经用它建立的中转
// 照常续期、给新对端开权限；以前这些请求全被拒，一直连着的设备每 12 小时断一次中转。
func TestEstablishedRelayKeepsWorkingAfterCredentialsExpire(t *testing.T) {
	s := startTURN(t, 2*time.Second)
	cred := s.Issue("device-a")
	client, _ := dialTURN(t, s, cred)
	relay, err := client.Allocate()
	if err != nil {
		t.Fatal(err)
	}
	defer relay.Close()

	time.Sleep(time.Until(cred.ExpiresAt) + 1500*time.Millisecond)

	// 第一次发往对端：要先用已过期的凭证发 CreatePermission。
	// 权限按 IP 记，所以过期前不能先往 127.0.0.1 发过，否则这里不必再鉴权
	if err := sendVia(relay, newPeerSocket(t), "after expiry"); err != nil {
		t.Fatalf("established relay stopped working after its credentials expired: %v", err)
	}
}

// TestExpiredCredentialsCannotOpenNewRelay：过期凭证仍然不能申请新的中转地址，
// 换个地址冒用也不行；已有中转释放后，这份凭证也就彻底失效。
func TestExpiredCredentialsCannotOpenNewRelay(t *testing.T) {
	s := startTURN(t, 2*time.Second)
	cred := s.Issue("device-a")
	client, local := dialTURN(t, s, cred)
	relay, err := client.Allocate()
	if err != nil {
		t.Fatal(err)
	}

	time.Sleep(time.Until(cred.ExpiresAt) + 1500*time.Millisecond)

	other, _ := dialTURN(t, s, cred)
	if r, err := other.Allocate(); err == nil {
		r.Close()
		t.Fatal("expired credentials opened a new relay from another address")
	}

	_ = relay.Close() // 释放中转（lifetime 为 0 的 Refresh），服务端随后删掉它
	for deadline := time.Now().Add(3 * time.Second); ; time.Sleep(20 * time.Millisecond) {
		s.mu.Lock()
		left := len(s.allocs)
		s.mu.Unlock()
		if left == 0 {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("%d allocations still tracked after release", left)
		}
	}
	if _, ok := s.authenticate(cred.Username, "pasteferry", local); ok {
		t.Fatal("expired credentials still accepted after the relay was released")
	}
}

func TestFreshCredentialsWork(t *testing.T) {
	s := startTURN(t, time.Hour)
	client, _ := dialTURN(t, s, s.Issue("device-a"))
	relay, err := client.Allocate()
	if err != nil {
		t.Fatal(err)
	}
	defer relay.Close()
	if err := sendVia(relay, newPeerSocket(t), "hello"); err != nil {
		t.Fatal(err)
	}
	if _, ok := s.authenticate("not-a-credential", "pasteferry", nil); ok {
		t.Fatal("accepted a malformed username")
	}
}

func TestRenewalOnlyForTheSameAllocation(t *testing.T) {
	s := startTURN(t, time.Hour)
	expired := fmt.Sprintf("%d:device-a", time.Now().Add(-time.Minute).Unix())
	other := fmt.Sprintf("%d:device-b", time.Now().Add(-time.Minute).Unix())
	src := &net.UDPAddr{IP: net.IPv4(203, 0, 113, 7), Port: 40000}
	elsewhere := &net.UDPAddr{IP: net.IPv4(203, 0, 113, 8), Port: 40000}

	if _, ok := s.authenticate(expired, "pasteferry", src); ok {
		t.Fatal("expired credentials accepted without an established relay")
	}
	s.mu.Lock()
	s.allocs[src.String()] = &allocation{username: expired}
	s.mu.Unlock()
	if _, ok := s.authenticate(expired, "pasteferry", src); !ok {
		t.Fatal("renewal of the established relay rejected")
	}
	if _, ok := s.authenticate(expired, "pasteferry", elsewhere); ok {
		t.Fatal("expired credentials accepted from another address")
	}
	if _, ok := s.authenticate(other, "pasteferry", src); ok {
		t.Fatal("another device's expired credentials accepted on this relay")
	}
}
