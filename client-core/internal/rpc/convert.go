package rpc

import (
	"strings"
	"time"

	"google.golang.org/protobuf/proto"

	"github.com/baiyuze/pasteferry/client-core/internal/clipboard"
	"github.com/baiyuze/pasteferry/client-core/internal/config"
	"github.com/baiyuze/pasteferry/client-core/internal/imagepreview"
	"github.com/baiyuze/pasteferry/client-core/internal/store"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// 内部类型与 proto 类型的互转。store 层刻意不直接用 proto 类型，
// 以免持久化格式被 wire 格式绑死。

func clipToProto(c store.Clip) *pb.ClipRecord {
	items := make([]*pb.ClipItem, 0, len(c.Items))
	for _, it := range c.Items {
		items = append(items, &pb.ClipItem{
			Name:        it.Name,
			Size:        it.Size,
			IsDir:       it.IsDir,
			ContentType: it.ContentType,
		})
	}
	r := &pb.ClipRecord{
		Id:               c.ID,
		Kind:             pb.ClipKind(c.Kind),
		Status:           pb.ClipStatus(c.Status),
		OriginDeviceId:   c.OriginDeviceID,
		OriginDeviceName: c.OriginDeviceName,
		Outgoing:         c.Outgoing,
		Items:            items,
		TotalSize:        c.TotalSize,
		TextPreview:      c.TextPreview,
		CreatedAtUnix:    c.CreatedAt.Unix(),
		ExpiresAtUnix:    c.ExpiresAt.Unix(),
		Error:            c.Error,
		ImageCount:       imagepreview.ImageCount(c),
		Favorite:         c.Favorite,
		Favorited:        c.Favorited,
		IsLink:           c.IsLink,
		ViaName:          c.Via,
	}
	if c.Favorite {
		r.ExpiresAtUnix = 0 // 收藏不会过期
		r.FavoritedAtUnix = c.FavoritedAt.Unix()
		r.Alias = c.Alias // 取消收藏后别名还留在库里，只是不再显示
	}
	return r
}

// filterFromProto 把界面的筛选条件换成 store 的。kind_filter 为 TEXT 是界面上的「文字」：
// 纯文本与网页格式，不含链接。
func filterFromProto(req *pb.ListHistoryRequest) store.Filter {
	f := store.Filter{Favorites: req.GetFavorites(), LinksOnly: req.GetLinksOnly()}
	switch k := req.GetKindFilter(); k {
	case pb.ClipKind_CLIP_KIND_UNSPECIFIED:
	case pb.ClipKind_CLIP_KIND_TEXT:
		f.Text = true
	default:
		f.Kind = store.Kind(k)
	}
	return f
}

func configToProto(c config.Config) *pb.Config {
	return &pb.Config{
		AutoSyncThresholdBytes: c.AutoSyncThresholdBytes,
		HistoryTtlSeconds:      int64(c.HistoryTTL.Std() / time.Second),
		CacheTtlSeconds:        int64(c.CacheTTL.Std() / time.Second),
		KeepHistoryForever:     proto.Bool(c.KeepHistoryForever),
		SyncText:               c.SyncText,
		SyncHtml:               c.SyncHTML,
		SyncImage:              c.SyncImage,
		SyncFile:               c.SyncFile,
		AutoApplyToClipboard:   c.AutoApplyToClipboard,
		LaunchAtLogin:          c.LaunchAtLogin,
		DeviceName:             c.DeviceName,
		SignalingUrl:           c.SignalingURL,
		OnlyOwnStun:            c.OnlyOwnSTUN,
		Language:               c.Language,
		LanDisabled:            c.LANDisabled,
		ServiceMode:            serviceModeToProto(c), CustomSignalingUrl: c.CustomSignalingURL, OfficialNoticeAck: c.OfficialNoticeAck,
		UpdateCheckDisabled:     c.UpdateCheckDisabled,
		UpdateSkipVersion:       c.UpdateSkipVersion,
		UpdateChannel:           c.UpdateChannel,
		QuickPasteDisabled:      c.QuickPasteDisabled,
		QuickPasteHotkey:        c.QuickPasteHotkey,
		QuickPasteCopyOnly:      c.QuickPasteCopyOnly,
		QuickPasteIndexModifier: c.QuickPasteIndexModifier,
		SentRetentionDays:       int32(c.SentRetentionDays),
		ReceiveDir:              c.ReceiveDir,
		ReceiveDisabled:         c.ReceiveDisabled,
		ReceiveNotifyDisabled:   c.ReceiveNotifyDisabled,
		SendLayoutStacked:       c.SendLayoutStacked,
		RealtimeSyncDisabled:    c.RealtimeSyncDisabled,
		SyncBacklog:             c.SyncBacklog,
		SyncDisabledPeers:       append([]string(nil), c.SyncDisabledPeers...),
		ReceiveFrom:             receiveFromToProto(c),
		EveryoneUntilUnix:       c.EveryoneUntil,
		DisplayName:             c.DisplayName,
		ThemeId:                 c.ThemeID,
		ThemeMode:               themeModeToProto(c.ThemeMode),
		ThemeScanlines:                 c.ThemeScanlines,
		UiScalePercent:                 int32(uiScaleOrDefault(c.UIScalePercent)),
		SharedSpaceEnabled:             proto.Bool(c.SharedSpaceEnabled),
		SharedSpaceDir:                 c.SharedSpaceDir,
		SharedSpaceSyncMode:            c.EffectiveSharedSpaceSyncMode(),
		SharedSpaceSyncIntervalMinutes: int32(c.EffectiveSharedSpaceIntervalMinutes()),
		SharedSpaceExcludedPeers:       append([]string(nil), c.SharedSpaceExcludedPeers...),
		SharedSpaceTrashRetentionDays:  int32(c.EffectiveSharedSpaceTrashRetentionDays()),
		SharedSpaceTrashMaxBytes:       c.EffectiveSharedSpaceTrashMaxBytes(),
		SharedSpaceMaxFileBytes:        c.EffectiveSharedSpaceMaxFileBytes(),
		SharedSpaceMaxFiles:            int32(c.EffectiveSharedSpaceMaxFiles()),
	}
}

// uiScaleOrDefault 把配置里的 0（没设置）换成 100，界面拿到的总是实际的百分比
func uiScaleOrDefault(p int) int {
	if p == 0 {
		return 100
	}
	return p
}

func themeModeToProto(m string) pb.ThemeMode {
	switch m {
	case "light":
		return pb.ThemeMode_THEME_MODE_LIGHT
	case "dark":
		return pb.ThemeMode_THEME_MODE_DARK
	}
	return pb.ThemeMode_THEME_MODE_UNSPECIFIED
}

func themeModeFromProto(m pb.ThemeMode) string {
	switch m {
	case pb.ThemeMode_THEME_MODE_LIGHT:
		return "light"
	case pb.ThemeMode_THEME_MODE_DARK:
		return "dark"
	}
	return ""
}

// receiveFromToProto 报告此刻实际的接收范围：「所有人」到时间了就是「仅限好友」
func receiveFromToProto(c config.Config) string {
	return c.EffectiveReceiveFrom(time.Now())
}

// configFromProto 以 base 打底再覆盖，这样 UI 只改动部分字段时
// 不会把没填的字段清零（proto3 无法区分"未设置"与"零值"）。
func configFromProto(in *pb.Config, base config.Config) config.Config {
	c := base
	if in == nil {
		return c
	}
	if in.GetAutoSyncThresholdBytes() > 0 {
		c.AutoSyncThresholdBytes = in.GetAutoSyncThresholdBytes()
	}
	if in.GetHistoryTtlSeconds() > 0 {
		c.HistoryTTL = config.Duration(time.Duration(in.GetHistoryTtlSeconds()) * time.Second)
	}
	if in.GetCacheTtlSeconds() > 0 {
		c.CacheTTL = config.Duration(time.Duration(in.GetCacheTtlSeconds()) * time.Second)
	}
	if in.KeepHistoryForever != nil {
		c.KeepHistoryForever = in.GetKeepHistoryForever()
	}
	if in.GetDeviceName() != "" {
		c.DeviceName = in.GetDeviceName()
	}
	// 布尔项没有"未设置"语义，UI 每次都会带全量值，直接覆盖
	c.SyncText = in.GetSyncText()
	c.SyncHTML = in.GetSyncHtml()
	c.SyncImage = in.GetSyncImage()
	c.SyncFile = in.GetSyncFile()
	c.AutoApplyToClipboard = in.GetAutoApplyToClipboard()
	c.LaunchAtLogin = in.GetLaunchAtLogin()
	c.RealtimeSyncDisabled = in.GetRealtimeSyncDisabled()
	c.SyncBacklog = in.GetSyncBacklog()
	c.SyncDisabledPeers = append([]string(nil), in.GetSyncDisabledPeers()...)
	c.OnlyOwnSTUN = in.GetOnlyOwnStun()
	// 空字符串就是「跟随系统」，与「没设置」同义，直接覆盖
	c.Language = in.GetLanguage()
	// 服务器地址同理：空字符串就是不用服务器
	c.SignalingURL = in.GetSignalingUrl()
	if in.GetServiceMode() != pb.ServiceMode_SERVICE_MODE_UNSPECIFIED {
		c.CustomSignalingURL = in.GetCustomSignalingUrl()
	}
	switch in.GetServiceMode() {
	case pb.ServiceMode_SERVICE_MODE_OFFICIAL:
		c.ServiceMode = "official"
		c.SignalingURL = ""
	case pb.ServiceMode_SERVICE_MODE_CUSTOM:
		c.ServiceMode = "custom"
		c.CustomSignalingURL = in.GetCustomSignalingUrl()
		if c.CustomSignalingURL == "" {
			c.CustomSignalingURL = in.GetSignalingUrl()
		}
		c.SignalingURL = c.CustomSignalingURL
	case pb.ServiceMode_SERVICE_MODE_LAN:
		c.ServiceMode = "lan"
		c.SignalingURL = ""
	default:
		if c.SignalingURL != "" {
			c.ServiceMode = "custom"
			c.CustomSignalingURL = c.SignalingURL
		} else {
			c.ServiceMode = "lan"
		}
	}
	if in.GetCustomSignalingUrl() != "" {
		c.CustomSignalingURL = in.GetCustomSignalingUrl()
	}
	c.OfficialNoticeAck = in.GetOfficialNoticeAck()
	c.LANDisabled = in.GetLanDisabled()
	c.UpdateCheckDisabled = in.GetUpdateCheckDisabled()
	c.UpdateSkipVersion = in.GetUpdateSkipVersion()
	if ch := strings.ToLower(strings.TrimSpace(in.GetUpdateChannel())); ch == "beta" {
		c.UpdateChannel = "beta"
	} else {
		c.UpdateChannel = ""
	}
	c.QuickPasteDisabled = in.GetQuickPasteDisabled()
	// 空字符串就是默认快捷键
	c.QuickPasteHotkey = in.GetQuickPasteHotkey()
	c.QuickPasteCopyOnly = in.GetQuickPasteCopyOnly()
	// 旧界面不带这一项，不改
	if m := in.GetQuickPasteIndexModifier(); m != "" {
		c.QuickPasteIndexModifier = m
	}
	if d := in.GetSentRetentionDays(); d > 0 {
		c.SentRetentionDays = int(d)
	}
	// 空字符串就是默认主题、跟随系统，与「没设置」同义，直接覆盖
	c.ThemeID = in.GetThemeId()
	c.ThemeMode = themeModeFromProto(in.GetThemeMode())
	c.ThemeScanlines = in.GetThemeScanlines()
	// 旧界面不带这一项，不改；100 由 Validate 记成 0
	if p := in.GetUiScalePercent(); p > 0 {
		c.UIScalePercent = int(p)
	}
	// 空字符串就是系统的「下载」文件夹
	c.ReceiveDir = in.GetReceiveDir()
	c.ReceiveDisabled = in.GetReceiveDisabled()
	c.ReceiveNotifyDisabled = in.GetReceiveNotifyDisabled()
	c.SendLayoutStacked = in.GetSendLayoutStacked()
	// 旧界面不带这一项，不改。打开「所有人」时从现在起算 10 分钟；显示名由 SetDisplayName 改，这里不动
	if from := in.GetReceiveFrom(); from != "" {
		wasEveryone := base.EffectiveReceiveFrom(time.Now()) == config.ReceiveFromEveryone
		c.ReceiveFrom = from
		switch {
		case from != config.ReceiveFromEveryone:
			c.EveryoneUntil = 0
		case !wasEveryone:
			c.EveryoneUntil = time.Now().Add(config.EveryoneWindow).Unix()
		}
	}
	if in.SharedSpaceEnabled != nil {
		c.SharedSpaceEnabled = in.GetSharedSpaceEnabled()
	}
	if in.GetSharedSpaceDir() != "" {
		c.SharedSpaceDir = in.GetSharedSpaceDir()
	}
	if in.GetSharedSpaceSyncMode() != "" {
		c.SharedSpaceSyncMode = in.GetSharedSpaceSyncMode()
	}
	if in.GetSharedSpaceSyncIntervalMinutes() > 0 {
		c.SharedSpaceSyncIntervalMinutes = int(in.GetSharedSpaceSyncIntervalMinutes())
	}
	if in.GetSharedSpaceTrashRetentionDays() > 0 {
		c.SharedSpaceTrashRetentionDays = int(in.GetSharedSpaceTrashRetentionDays())
	}
	if in.GetSharedSpaceTrashMaxBytes() > 0 {
		c.SharedSpaceTrashMaxBytes = in.GetSharedSpaceTrashMaxBytes()
	}
	if in.GetSharedSpaceMaxFileBytes() > 0 {
		c.SharedSpaceMaxFileBytes = in.GetSharedSpaceMaxFileBytes()
	}
	if in.GetSharedSpaceMaxFiles() > 0 {
		c.SharedSpaceMaxFiles = int(in.GetSharedSpaceMaxFiles())
	}
	return c
}

func serviceModeToProto(c config.Config) pb.ServiceMode {
	switch c.ServiceMode {
	case "official":
		return pb.ServiceMode_SERVICE_MODE_OFFICIAL
	case "custom":
		return pb.ServiceMode_SERVICE_MODE_CUSTOM
	case "lan":
		return pb.ServiceMode_SERVICE_MODE_LAN
	default:
		if c.SignalingURL != "" {
			return pb.ServiceMode_SERVICE_MODE_CUSTOM
		}
		return pb.ServiceMode_SERVICE_MODE_LAN
	}
}

func permissionToProto(p clipboard.Permission) pb.ClipboardPermission {
	switch p {
	case clipboard.PermissionNotApplicable:
		return pb.ClipboardPermission_CLIPBOARD_PERMISSION_NOT_APPLICABLE
	case clipboard.PermissionDefault:
		return pb.ClipboardPermission_CLIPBOARD_PERMISSION_DEFAULT
	case clipboard.PermissionAsk:
		return pb.ClipboardPermission_CLIPBOARD_PERMISSION_ASK
	case clipboard.PermissionAlwaysAllow:
		return pb.ClipboardPermission_CLIPBOARD_PERMISSION_ALWAYS_ALLOW
	case clipboard.PermissionAlwaysDeny:
		return pb.ClipboardPermission_CLIPBOARD_PERMISSION_ALWAYS_DENY
	default:
		return pb.ClipboardPermission_CLIPBOARD_PERMISSION_UNSPECIFIED
	}
}

// ClipToProto exposes the same record projection to desktop notifications.
func ClipToProto(c store.Clip) *pb.ClipRecord { return clipToProto(c) }

// ConfigToProto 用于设置保存后推送 config_changed。
func ConfigToProto(c config.Config) *pb.Config { return configToProto(c) }
