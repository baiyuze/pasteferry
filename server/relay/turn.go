// Package relay 是自建的 TURN 中转服务，供 P2P 打洞失败时兜底。
//
// TURN 只转发 UDP 数据包，看不到 DTLS 内层——即便走中转，
// 设备间的内容对服务器仍然是密文。
package relay

import (
	"crypto/hmac"
	"crypto/sha1"
	"encoding/base64"
	"fmt"
	"log/slog"
	"net"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/pion/turn/v4"
)

// Server 封装 pion/turn，并按标准的 TURN REST API 方式签发短期凭证。
type Server struct {
	turn     *turn.Server
	secret   []byte
	publicIP string
	port     int
	ttl      time.Duration
	log      *slog.Logger

	mu sync.Mutex
	// allocs 是已建立的中转：来源地址 → 建立时用的用户名，见 authenticate
	allocs map[string]*allocation
}

type allocation struct {
	username string
	renewed  bool // 已经用过期凭证续过期（只记一次日志）
}

type Options struct {
	// PublicIP 是客户端能访问到的地址。NAT 后部署时必须显式指定，
	// 否则 TURN 会把内网地址写进 relay candidate，外部设备连不上。
	PublicIP string
	// ListenIP 是本机监听的地址，默认 0.0.0.0。服务器有多个 IP 时指定它，
	// 回包的源地址才会与客户端发往的地址一致——否则客户端的 NAT 会把回包当作陌生来源丢掉。
	ListenIP string
	Port     int
	Realm    string
	// Secret 用于派生短期凭证。与签发方共享，不下发给客户端。
	Secret string
	// CredentialTTL 决定签发的凭证多久过期
	CredentialTTL time.Duration
	Logger        *slog.Logger
}

func New(opts Options) (*Server, error) {
	if opts.PublicIP == "" {
		return nil, fmt.Errorf("必须指定 TURN 的公网地址")
	}
	if opts.Port == 0 {
		opts.Port = 3478
	}
	if opts.ListenIP == "" {
		opts.ListenIP = "0.0.0.0"
	}
	if opts.Realm == "" {
		opts.Realm = "pasteferry"
	}
	if opts.CredentialTTL == 0 {
		opts.CredentialTTL = 12 * time.Hour
	}
	log := opts.Logger
	if log == nil {
		log = slog.Default()
	}

	udpConn, err := net.ListenPacket("udp4", net.JoinHostPort(opts.ListenIP, strconv.Itoa(opts.Port)))
	if err != nil {
		return nil, fmt.Errorf("监听 TURN 端口 %d: %w", opts.Port, err)
	}

	secret := []byte(opts.Secret)
	s := &Server{
		secret:   secret,
		publicIP: opts.PublicIP,
		port:     opts.Port,
		ttl:      opts.CredentialTTL,
		log:      log,
		allocs:   make(map[string]*allocation),
	}

	ts, err := turn.NewServer(turn.ServerConfig{
		Realm: opts.Realm,
		// 凭证是 HMAC 派生的，无需维护用户表：
		// username = "<过期时间戳>:<device_id>"，password = HMAC-SHA1(username, secret)
		AuthHandler: func(username, realm string, srcAddr net.Addr) ([]byte, bool) {
			key, ok := s.authenticate(username, realm, srcAddr)
			if !ok {
				log.Debug("TURN 认证失败", "username", username, "from", srcAddr)
			}
			return key, ok
		},
		EventHandler: turn.EventHandler{
			OnAllocationCreated: func(src, _ net.Addr, _, username, _ string, _ net.Addr, _ int) {
				s.mu.Lock()
				s.allocs[src.String()] = &allocation{username: username}
				s.mu.Unlock()
			},
			OnAllocationDeleted: func(src, _ net.Addr, _, username, _ string) {
				s.mu.Lock()
				if a := s.allocs[src.String()]; a != nil && a.username == username {
					delete(s.allocs, src.String())
				}
				s.mu.Unlock()
			},
		},
		PacketConnConfigs: []turn.PacketConnConfig{{
			PacketConn: udpConn,
			RelayAddressGenerator: &turn.RelayAddressGeneratorStatic{
				RelayAddress: net.ParseIP(opts.PublicIP),
				Address:      opts.ListenIP,
			},
		}},
	})
	if err != nil {
		udpConn.Close()
		return nil, fmt.Errorf("启动 TURN 服务: %w", err)
	}
	s.turn = ts

	log.Info("TURN 中转已启动", "addr", opts.PublicIP, "port", opts.Port, "realm", opts.Realm)
	return s, nil
}

func (s *Server) Close() error {
	if s.turn == nil {
		return nil
	}
	return s.turn.Close()
}

// Credential 是签发给客户端的一次性 TURN 凭证。
type Credential struct {
	Username  string
	Password  string
	ExpiresAt time.Time
	URLs      []string
}

// Issue 为指定设备签发短期 TURN 凭证。
//
// 采用标准的 TURN REST API 约定：用户名里编码过期时间，
// 密码由服务端密钥 HMAC 派生。服务器因此无需存储任何凭证。
func (s *Server) Issue(deviceID string) Credential {
	expires := time.Now().Add(s.ttl)
	username := fmt.Sprintf("%d:%s", expires.Unix(), deviceID)

	mac := hmac.New(sha1.New, s.secret)
	mac.Write([]byte(username))
	password := base64.StdEncoding.EncodeToString(mac.Sum(nil))

	return Credential{
		Username:  username,
		Password:  password,
		ExpiresAt: expires,
		URLs: []string{
			fmt.Sprintf("turn:%s:%d?transport=udp", s.publicIP, s.port),
		},
	}
}

// authenticate 校验凭证并返回 TURN 所需的鉴权 key。
//
// 过期的凭证不能再申请新的中转地址，但已经用它建立的中转可以继续续期。中转建立后，
// 续期（Refresh）、给对端开权限（CreatePermission）、绑定通道（ChannelBind）都要鉴权，
// 而客户端一直用建立时的那份凭证。以前凭证一过期这些请求全被拒，中转几分钟后就断，
// 一直连着的设备每 12 小时断一次。现在像会话续期一样：同一个来源地址、用建立时那份凭证的
// 请求照常放行；换个地址或换份凭证不行，凭证被别人拿去也开不了新的中转。
// 签名照常由 TURN 按返回的 key 校验，伪造的用户名过不了。
func (s *Server) authenticate(username, realm string, src net.Addr) ([]byte, bool) {
	head, device, ok := strings.Cut(username, ":")
	if !ok {
		return nil, false
	}
	exp, err := strconv.ParseInt(head, 10, 64)
	if err != nil {
		return nil, false
	}
	if time.Now().After(time.Unix(exp, 0)) && !s.renewing(src, username, device) {
		return nil, false
	}

	mac := hmac.New(sha1.New, s.secret)
	mac.Write([]byte(username))
	password := base64.StdEncoding.EncodeToString(mac.Sum(nil))

	return turn.GenerateAuthKey(username, realm, password), true
}

// renewing 报告这是不是在为已建立的中转续期：这个来源地址正有一个用同一份凭证建立的中转。
func (s *Server) renewing(src net.Addr, username, device string) bool {
	if src == nil {
		return false
	}
	s.mu.Lock()
	a := s.allocs[src.String()]
	ok := a != nil && a.username == username
	first := ok && !a.renewed
	if first {
		a.renewed = true
	}
	s.mu.Unlock()
	if first {
		s.log.Info("凭证已过期，为已建立的中转续期", "device", device, "from", src)
	}
	return ok
}
