// Package update 检查、下载并安装新版本。
//
// 更新清单 updates/latest.json 放在 GitHub 仓库里，随发版提交更新，Gitee 镜像同步一份；
// 本地只下载、验签、解析。清单用 Ed25519 签名（updates/latest.json.sig），公钥编进程序：
// 镜像或 CDN 被篡改时，程序不会安装被替换的安装包。每个安装包再按清单里的 SHA-256 校验。
// 设计见 design/auto-update.md。
package update

import (
	"crypto/ed25519"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"strconv"
	"strings"

	"github.com/baiyuze/pasteferry/client-core/internal/lang"
)

// Schema 是清单格式的版本。不认识的格式一律当作没有更新，不去猜。
const Schema = 1

const (
	ChannelStable = "stable"
	ChannelBeta   = "beta"
)

// NormalizeChannel 把配置或请求里的通道名规范化为 "stable" 或 "beta"。
func NormalizeChannel(s string) string {
	if strings.EqualFold(strings.TrimSpace(s), ChannelBeta) {
		return ChannelBeta
	}
	return ChannelStable
}

// Manifest 是 updates/latest.json 的内容。
type Manifest struct {
	Schema int    `json:"schema"`
	Latest string `json:"latest"`
	Date   string `json:"date"`
	// Mirrors 是最新版安装包所在的目录，文件名见 Assets。source 与 Source.Name 对应：
	// 从哪个源拿到的清单，就先从同一个源下载
	Mirrors []Mirror         `json:"mirrors"`
	Assets  map[string]Asset `json:"assets"`
	// Releases 按版本从新到旧，最多保留最近 10 个版本的更新日志
	Releases []Release `json:"releases"`
}

type Mirror struct {
	Source string `json:"source"`
	Base   string `json:"base"`
}

type Asset struct {
	Name   string `json:"name"`
	Size   int64  `json:"size"`
	SHA256 string `json:"sha256"`
}

type Release struct {
	Version string `json:"version"`
	Date    string `json:"date"`
	// Notes uses interface language codes; older releases may contain only five.
	Notes map[string]Notes `json:"notes"`
}

type Notes struct {
	Changes []string `json:"changes,omitempty"`
	Fixes   []string `json:"fixes,omitempty"`
}

// Languages lists all interface languages supported by current release notes.
var Languages = append([]string(nil), lang.Supported...)

// fallback 是缺某种语言时依次尝试的语言：香港用台湾的繁体，繁体都没有时用简体，最后用英文。
var fallback = map[string][]string{
	"zh-Hant-HK": {"zh-Hant-HK", "zh-Hant-TW", "zh-Hans", "en"},
	"zh-Hant-TW": {"zh-Hant-TW", "zh-Hant-HK", "zh-Hans", "en"},
	"zh-Hans":    {"zh-Hans", "zh-Hant-TW", "en"},
	"ja":         {"ja", "en"},
	"en":         {"en"},
}

// Localized 按界面语言挑出这一版的更新日志。
func (r Release) Localized(language string) Notes {
	code := lang.Match(language)
	order, ok := fallback[code]
	if !ok {
		order = []string{code, "en"}
	}
	for _, l := range order {
		if n, ok := r.Notes[l]; ok && (len(n.Changes) > 0 || len(n.Fixes) > 0) {
			return n
		}
	}
	return Notes{}
}

// Verify 用编进程序的公钥验证清单签名。sig 是 base64，允许末尾的换行。
func Verify(raw, sig []byte, keys []ed25519.PublicKey) error {
	s, err := base64.StdEncoding.DecodeString(strings.TrimSpace(string(sig)))
	if err != nil || len(s) != ed25519.SignatureSize {
		return errors.New("更新清单的签名格式不对")
	}
	for _, k := range keys {
		if ed25519.Verify(k, raw, s) {
			return nil
		}
	}
	return errors.New("更新清单的签名不对")
}

// Parse 解析已验签的清单，并检查它自洽：最新版本有安装包、有下载地址。
func Parse(raw []byte) (*Manifest, error) {
	var m Manifest
	if err := json.Unmarshal(raw, &m); err != nil {
		return nil, fmt.Errorf("解析更新清单: %w", err)
	}
	if m.Schema != Schema {
		return nil, fmt.Errorf("不认识的更新清单格式 %d", m.Schema)
	}
	if _, err := ParseVersion(m.Latest); err != nil {
		return nil, err
	}
	if len(m.Mirrors) == 0 || len(m.Assets) == 0 {
		return nil, errors.New("更新清单里没有安装包")
	}
	for key, a := range m.Assets {
		if a.Name == "" || strings.ContainsAny(a.Name, `/\`) || a.Size <= 0 || len(a.SHA256) != 64 {
			return nil, fmt.Errorf("更新清单里的安装包 %s 不完整", key)
		}
	}
	return &m, nil
}

// Newer 返回比 current 新的各版更新日志，从新到旧。
func (m *Manifest) Newer(current Version) []Release {
	var out []Release
	for _, r := range m.Releases {
		if v, err := ParseVersion(r.Version); err == nil && v.Compare(current) > 0 {
			out = append(out, r)
		}
	}
	return out
}

// Version 是 X.Y.Z，可以带 -后缀（开发与测试构建）。带后缀的比同号的正式版旧。
type Version struct {
	Major, Minor, Patch int
	Pre                 string
}

// IsPrerelease 表示这是带预发布后缀的版本（如 2.17.0-beta.2）。
func (v Version) IsPrerelease() bool { return v.Pre != "" }

// Core 返回不含预发布后缀的核心版本号 X.Y.Z，用于按大版本系列记录公测提示。
func (v Version) Core() string {
	return fmt.Sprintf("%d.%d.%d", v.Major, v.Minor, v.Patch)
}

func ParseVersion(s string) (Version, error) {
	core, pre, _ := strings.Cut(strings.TrimPrefix(strings.TrimSpace(s), "v"), "-")
	parts := strings.Split(core, ".")
	if len(parts) != 3 {
		return Version{}, fmt.Errorf("版本号 %q 不是 X.Y.Z", s)
	}
	var n [3]int
	for i, p := range parts {
		v, err := strconv.Atoi(p)
		if err != nil || v < 0 {
			return Version{}, fmt.Errorf("版本号 %q 不是 X.Y.Z", s)
		}
		n[i] = v
	}
	return Version{n[0], n[1], n[2], pre}, nil
}

func (v Version) Compare(o Version) int {
	for _, d := range [][2]int{{v.Major, o.Major}, {v.Minor, o.Minor}, {v.Patch, o.Patch}} {
		if d[0] != d[1] {
			if d[0] < d[1] {
				return -1
			}
			return 1
		}
	}
	switch {
	case v.Pre == o.Pre:
		return 0
	case v.Pre == "":
		return 1
	case o.Pre == "":
		return -1
	default:
		return comparePre(v.Pre, o.Pre)
	}
}

// comparePre 按 SemVer 2.0 规则比较点分预发布段：纯数字按数值比较（beta.10 > beta.2），
// 数字段小于非数字段，前缀相同时段数多的大。
func comparePre(a, b string) int {
	pa, pb := strings.Split(a, "."), strings.Split(b, ".")
	n := len(pa)
	if len(pb) < n {
		n = len(pb)
	}
	for i := 0; i < n; i++ {
		if pa[i] == pb[i] {
			continue
		}
		na, errA := strconv.Atoi(pa[i])
		nb, errB := strconv.Atoi(pb[i])
		switch {
		case errA == nil && errB == nil:
			if na < nb {
				return -1
			}
			return 1
		case errA == nil:
			return -1
		case errB == nil:
			return 1
		case pa[i] < pb[i]:
			return -1
		default:
			return 1
		}
	}
	if len(pa) < len(pb) {
		return -1
	}
	if len(pa) > len(pb) {
		return 1
	}
	return 0
}

func (v Version) String() string {
	s := fmt.Sprintf("%d.%d.%d", v.Major, v.Minor, v.Patch)
	if v.Pre != "" {
		s += "-" + v.Pre
	}
	return s
}
