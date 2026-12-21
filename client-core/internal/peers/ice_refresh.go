package peers

import (
	"strconv"
	"strings"
	"time"

	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// iceRefreshMin 是两次换 TURN 凭证之间至少隔多久：服务器给的有效期再短，也不会反复重连信令。
const iceRefreshMin = time.Minute

// iceRefreshAt 算出何时该换一份新的 TURN 凭证。
//
// 凭证由信令服务器在连接认证后签发，默认 12 小时有效，过期后 TURN 拒绝分配中转地址，
// 已有的中转在下一次续期时断开。以前只有信令断线重连才会换新凭证：一直开着、网络又稳的
// 电脑（比如服务器）12 小时后中转就再也连不上。现在在剩余有效期过去八分之七时
// （12 小时的凭证约在 10.5 小时后）主动重连信令换一份。没有可换的凭证时返回零值。
//
// 到期时间按服务器的钟算，offset 是服务器时钟减本机时钟。返回值去掉了单调时钟读数，
// 与 time.Now() 比较时按墙上时间：电脑睡眠时单调时钟不走，按它算会在醒来很久后才发觉过期。
func iceRefreshAt(servers []*pb.IceServer, now time.Time, offset time.Duration) time.Time {
	var earliest int64
	for _, s := range servers {
		if s.GetUsername() == "" {
			continue // STUN 不需要凭证
		}
		e := s.GetExpiresAtUnix()
		if e <= 0 {
			e = usernameExpiry(s.GetUsername())
		}
		if e > 0 && (earliest == 0 || e < earliest) {
			earliest = e
		}
	}
	if earliest == 0 {
		return time.Time{}
	}
	now = now.Round(0)
	life := time.Unix(earliest, 0).Sub(now.Add(offset))
	return now.Add(max(life*7/8, iceRefreshMin))
}

// usernameExpiry 从 TURN REST 约定的用户名「到期时间:设备」里取出到期时间；不是这种格式时返回 0。
func usernameExpiry(username string) int64 {
	head, _, ok := strings.Cut(username, ":")
	if !ok {
		return 0
	}
	e, err := strconv.ParseInt(head, 10, 64)
	if err != nil || e <= 0 {
		return 0
	}
	return e
}

// refreshICEIfDue 在 TURN 凭证快到期时重连信令，换一份新的。
func (m *Manager) refreshICEIfDue(now time.Time) {
	m.mu.Lock()
	at := m.iceRefreshAt
	due := !at.IsZero() && !now.Round(0).Before(at)
	if due {
		m.iceRefreshAt = time.Time{}
	}
	m.mu.Unlock()
	if !due || !m.client.Connected() {
		return // 没连着时，正在进行的重连本身就会拿到新凭证
	}
	m.log.Info("中转凭证快到期，重新连接服务器换一份新的")
	go m.client.Reconnect("refresh TURN credentials")
}

// setICEServers 收下信令服务器下发的 STUN/TURN 配置，并记下何时该换新凭证。
func (m *Manager) setICEServers(servers []*pb.IceServer) {
	m.p2p.SetICEServers(servers)
	at := iceRefreshAt(servers, time.Now(), m.client.ClockOffset())
	m.mu.Lock()
	m.iceRefreshAt = at
	m.mu.Unlock()
}
