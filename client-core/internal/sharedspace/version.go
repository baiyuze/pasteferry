package sharedspace

import (
	"encoding/json"
	"fmt"
	"path"
	"sort"
	"strings"
	"time"
)

// VersionVector 是紧凑版本向量：device_id -> 单调递增修改次数。
type VersionVector map[string]uint64

type VersionOrder int

const (
	VersionEqual VersionOrder = iota
	VersionLess
	VersionGreater
	VersionConcurrent
)

func (v VersionVector) Clone() VersionVector {
	out := make(VersionVector, len(v))
	for k, n := range v {
		if n > 0 {
			out[k] = n
		}
	}
	return out
}

func (v VersionVector) Bump(deviceID string) VersionVector {
	out := v.Clone()
	out[deviceID]++
	return out
}

// Compare 精确比较两个版本向量的因果关系。
func CompareVersions(a, b VersionVector) VersionOrder {
	aGreater := false
	bGreater := false
	for k, va := range a {
		if va == 0 {
			continue
		}
		vb := b[k]
		if va > vb {
			aGreater = true
		} else if va < vb {
			bGreater = true
		}
	}
	for k, vb := range b {
		if vb == 0 {
			continue
		}
		if _, seen := a[k]; !seen {
			bGreater = true
		}
	}
	switch {
	case !aGreater && !bGreater:
		return VersionEqual
	case aGreater && !bGreater:
		return VersionGreater
	case !aGreater && bGreater:
		return VersionLess
	default:
		return VersionConcurrent
	}
}

func MergeVersions(a, b VersionVector) VersionVector {
	out := a.Clone()
	for k, vb := range b {
		if vb > out[k] {
			out[k] = vb
		}
	}
	return out
}

func EncodeVersion(v VersionVector) string {
	if len(v) == 0 {
		return "{}"
	}
	// 确定性输出键顺序，方便 root_hash 计算。
	keys := make([]string, 0, len(v))
	for k, n := range v {
		if n > 0 {
			keys = append(keys, k)
		}
	}
	sort.Strings(keys)
	var b strings.Builder
	b.WriteByte('{')
	for i, k := range keys {
		if i > 0 {
			b.WriteByte(',')
		}
		kb, _ := json.Marshal(k)
		b.Write(kb)
		b.WriteByte(':')
		fmt.Fprintf(&b, "%d", v[k])
	}
	b.WriteByte('}')
	return b.String()
}

func DecodeVersion(raw string) VersionVector {
	if raw == "" || raw == "{}" {
		return VersionVector{}
	}
	var m map[string]uint64
	if err := json.Unmarshal([]byte(raw), &m); err != nil {
		return VersionVector{}
	}
	return VersionVector(m)
}

// ConflictRelPath 生成确定性的冲突副本相对路径，保留原扩展名。
func ConflictRelPath(relPath, deviceName string, at time.Time) string {
	dir := ParentDir(relPath)
	base := path.Base(relPath)
	ext := path.Ext(base)
	stem := strings.TrimSuffix(base, ext)
	if stem == "" {
		stem = base
		ext = ""
	}
	tag := sanitizeShortTag(deviceName)
	if tag == "" {
		tag = "peer"
	}
	ts := at.UTC().Format("20060102-150405")
	name := fmt.Sprintf("%s.conflict-%s-%s%s", stem, tag, ts, ext)
	if dir == "" {
		return name
	}
	return dir + "/" + name
}

func sanitizeShortTag(s string) string {
	var b strings.Builder
	count := 0
	for _, r := range strings.TrimSpace(s) {
		if count >= 12 {
			break
		}
		if (r >= 'a' && r <= 'z') || (r >= 'A' && r <= 'Z') || (r >= '0' && r <= '9') || r == '-' || r == '_' || r >= 0x4e00 && r <= 0x9fff {
			b.WriteRune(r)
			count++
		}
	}
	return b.String()
}
