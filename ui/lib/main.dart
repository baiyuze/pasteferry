import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'application_lifecycle.dart';
import 'gen/pasteferry/v1/daemon.pb.dart' show TransferDirection;
import 'background_service.dart';
import 'i18n.dart';
import 'pages/devices_page.dart';
import 'widgets/web_share.dart';
import 'pages/favorites_page.dart';
import 'pages/history_page.dart';
import 'pages/friends_page.dart';
import 'pages/send_page.dart';
import 'pages/shared_space_page.dart';
import 'pages/service_page.dart';
import 'pages/settings_page.dart';
import 'pages/official_service_page.dart';
import 'mobile/mobile_app.dart';
import 'picker/picker_main.dart';
import 'platform.dart';
import 'star_prompt.dart';
import 'theme.dart';
import 'theme_controller.dart' show ZoomShortcuts;
import 'widgets/common.dart';
import 'widgets/pairing_dialog.dart';
import 'widgets/friends_dialog.dart';
import 'widgets/incoming_dialog.dart';
import 'widgets/backdrop.dart';
import 'widgets/star_dialog.dart';
import 'widgets/update_dialog.dart';
import 'icons.dart';
import 'notices.dart';
import 'pixel_art.dart';
import 'external_share.dart';
import 'widgets/external_share_host.dart';
import 'widgets/record_viewer/preview_toolbar.dart';

/// 带 --picker 启动的是快捷粘贴窗口进程，见 picker/picker_main.dart。
void main(List<String> args) {
  // Android 是另一套外壳：底部标签、触控尺寸，Go 核心跑在 App 进程里（design/phone-sync.md 3.3.4 节）
  if (Platform.isAndroid) {
    runMobile();
    return;
  }
  if (args.contains('--picker')) {
    runPicker();
    return;
  }
  runApp(const PasteFerryApp());
}

class PasteFerryApp extends StatefulWidget {
  const PasteFerryApp({super.key, this.state});

  /// 测试与截图用：注入预先填好数据的状态，不去连真实的后台服务。
  final AppState? state;

  @override
  State<PasteFerryApp> createState() => _PasteFerryAppState();
}

class _PasteFerryAppState extends State<PasteFerryApp> {
  late final AppState _state;
  final _shares = ExternalShares();

  /// 按界面语言缓存的浅色、深色主题：Windows 上中文和日文的汉字用不同的字体
  final _themes = <String, (ThemeData, ThemeData)>{};

  /// 告诉原生窗口的界面缩放倍数（原生窗口按它放大最小尺寸）；原生窗口一开始是 1
  double _windowScale = 1;

  void _syncWindowScale() {
    final s = _state.theme.uiScale;
    if (s == _windowScale) return;
    _windowScale = s;
    unawaited(setWindowUiScale(s));
  }

  @override
  void initState() {
    super.initState();
    // 严格限制图片内存缓存上限（64 MB / 80 张），防止连续预览大量图片或 PDF 页导致内存膨胀
    PaintingBinding.instance.imageCache.maximumSize = 80;
    PaintingBinding.instance.imageCache.maximumSizeBytes = 64 << 20;
    _state = widget.state ?? (AppState()..connect());
    if (widget.state == null) installApplicationLifecycle(_state);
    if (widget.state == null) _state.theme.addListener(_syncWindowScale);
    if (widget.state == null) {
      unawaited(
        _shares.start().catchError((Object e) {
          debugPrint('Share startup: $e');
        }),
      );
    }
  }

  @override
  void dispose() {
    _shares.dispose();
    _state.theme.removeListener(_syncWindowScale);
    if (widget.state == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AppScope 必须包在 MaterialApp 外面：showDialog 推出的路由挂在 Navigator 上，
    // 与 home 是兄弟而非后代，放在 home 里的话对话框里就取不到 AppState。
    return AppScope(
      state: _state,
      // 语言设置存在后台服务的配置里，配置变了要重建 MaterialApp 才会换语言
      child: ListenableBuilder(
        listenable: Listenable.merge([_state, _state.theme]),
        builder: (context, _) {
          final locale = localeFromSetting(_state.config?.language ?? '');
          // zh、zh-Hant-TW、zh-Hant-HK、en、ja：Windows 与 Linux 上按它挑汉字字体
          final language =
              (locale ??
                      resolveLocale(
                        WidgetsBinding.instance.platformDispatcher.locales,
                      ))
                  .toLanguageTag();
          final theme = _state.theme;
          final spec = theme.spec;
          final (light, dark) = _themes.putIfAbsent(
            '$language#${theme.revision}',
            () => (
              buildTheme(Brightness.light, spec: spec, language: language),
              buildTheme(Brightness.dark, spec: spec, language: language),
            ),
          );
          return MaterialApp(
            title: 'PasteFerry',
            navigatorKey: appNavigatorKey,
            debugShowCheckedModeBanner: false,
            theme: light,
            darkTheme: dark,
            themeMode: theme.mode,
            locale: locale,
            supportedLocales: supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            localeListResolutionCallback: (preferred, _) =>
                resolveLocale(preferred),
            builder: (context, child) {
              appL10n = context.l10n;
              return ThemeTextScale(
                child: PixelScanlinesLayer(
                  on: theme.scanlines,
                  child: UiScale(
                    scale: theme.uiScale,
                    minSize: mainContentMinSize,
                    child: ZoomShortcuts(
                      theme: theme,
                      child: ExternalShareHost(
                        shares: _shares,
                        state: _state,
                        child: ThemedBackdrop(
                          controller: theme,
                          window: 'main',
                          child: child!,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            home: const Shell(),
          );
        },
      ),
    );
  }
}

/// 把 AppState 传递给整棵子树。用 InheritedNotifier 而非引入
/// provider 之类的依赖——状态只有一个，没必要为此多一个包。
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 未在上层提供');
    return scope!.notifier!;
  }

  /// 只读取一次、不订阅变化。用于事件回调里拿实例。
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

enum Section {
  history,
  favorites,
  send,
  sharedSpace,
  friends,
  devices,
  official,
  settings,
}

class Shell extends StatefulWidget {
  const Shell({super.key, this.initialSection = Section.history});

  final Section initialSection;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  late Section _section = widget.initialSection;
  bool _pairingDialogOpen = false;
  bool _officialDialogOpen = false;
  // 加好友的确认框、别人发来文件等接受的弹窗（2.6.0）
  bool _friendDialogOpen = false;
  bool _incomingDialogOpen = false;
  bool _starDialogOpen = false;
  bool _starPromptHandledThisSession = false;
  int _seenOfficialNavigation = 0;
  int _seenPageRequest = 0;
  int _seenNotice = 0;
  String? _shownUpdateResult;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      PreviewLifecycle.releaseAllHeavyResources();
    }
    if (mounted) setState(() => _lifecycle = state);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.officialNavigationSerial != _seenOfficialNavigation) {
      _seenOfficialNavigation = state.officialNavigationSerial;
      if (state.officialEnabled) _section = Section.official;
    }
    // 与某条记录无关的小提示（比如复制的文件读不到）
    if (state.noticeSerial != _seenNotice) {
      _seenNotice = state.noticeSerial;
      final text = noticeText(context.l10n, state.notice);
      if (text != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showToast(context, text, error: true);
        });
      }
    }
    // 点了隔空传送的通知：后台服务让界面切到隔空传送页
    if (state.pageRequestSerial != _seenPageRequest) {
      _seenPageRequest = state.pageRequestSerial;
      if (state.pageRequest == 'send') _section = Section.send;
      if (state.pageRequest == 'friends') _section = Section.friends;
      if (state.pageRequest == 'settings') _section = Section.settings;
      // Windows 托盘的「手机扫码连接」：切到设备页并打开二维码窗口
      if (state.pageRequest == 'webshare' &&
          (state.webShare?.listening ?? false)) {
        _section = Section.devices;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showWebShareDialog(context);
        });
      }
    }
    // 对端发起配对时主动弹出确认——指纹核对不能等用户自己去翻页面
    final pending = state.pendingPairing;
    if (pending != null && !_pairingDialogOpen && !_officialDialogOpen) {
      _pairingDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (state.pendingPairing?.pairingSession != pending.pairingSession) {
          setState(() => _pairingDialogOpen = false);
          return;
        }
        await showPairingConfirmDialog(context, pending);
        if (mounted) setState(() => _pairingDialogOpen = false);
      });
    }
    // 有人兑换了本机的好友码：弹出确认框
    final friendRequest = state.pendingFriendRequest;
    if (friendRequest != null &&
        pending == null &&
        !_pairingDialogOpen &&
        !_friendDialogOpen) {
      _friendDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (state.pendingFriendRequest?.session != friendRequest.session) {
          setState(() => _friendDialogOpen = false);
          return;
        }
        // 「添加好友」窗口还开着：先关掉，确认框接着它
        Navigator.of(context).popUntil((r) => r.isFirst);
        state.dismissPendingFriend();
        await showFriendConfirmDialog(context, friendRequest);
        if (mounted) setState(() => _friendDialogOpen = false);
      });
    }
    // 好友或附近的陌生设备发来文件，等用户接受
    final asking = state.askingIncoming.firstOrNull;
    if (asking != null &&
        pending == null &&
        !_pairingDialogOpen &&
        !_friendDialogOpen &&
        !_incomingDialogOpen) {
      _incomingDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await showIncomingDialog(context, asking);
        state.dismissAsk(asking.id);
        if (mounted) setState(() => _incomingDialogOpen = false);
      });
    }
    final notice = state.officialNoticeKey;
    if (notice != null &&
        pending == null &&
        !_pairingDialogOpen &&
        !_officialDialogOpen &&
        _lifecycle == AppLifecycleState.resumed) {
      _officialDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (state.officialNoticeKey != notice ||
            _lifecycle != AppLifecycleState.resumed) {
          setState(() => _officialDialogOpen = false);
          return;
        }
        final l = context.l10n;
        final reason = state.officialUsage?.reason;
        final view = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(
              reason == 'quota_exhausted'
                  ? l.officialQuotaTitle
                  : l.officialService,
            ),
            content: Text(
              reason == 'quota_exhausted'
                  ? l.officialQuotaBody
                  : reason == 'peer_quota_exhausted'
                  ? l.officialPeerQuota
                  : l.officialPaused,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l.officialAcknowledge),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l.officialViewUsage),
              ),
            ],
          ),
        );
        try {
          await state.acknowledgeOfficialNotice(notice);
        } catch (e) {
          if (context.mounted) {
            showToast(context, AppState.describeError(e), error: true);
          }
        }
        if (mounted) {
          setState(() {
            _officialDialogOpen = false;
            if (view == true && state.officialEnabled) {
              _section = Section.official;
            }
          });
        }
      });
    }

    // 自动更新后重新打开时提示一次结果
    final updated = state.lastUpdate;
    if (updated != null) {
      final key =
          '${updated.fromVersion}>${updated.toVersion}@${updated.atUnix}';
      if (key != _shownUpdateResult) {
        _shownUpdateResult = key;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final l = context.l10n;
          showToast(
            context,
            updated.ok
                ? l.updatedTo(updated.toVersion)
                : updated.error.isEmpty
                ? l.updateNotFinished(updated.fromVersion)
                : l.updateNotFinishedWhy(updated.fromVersion, updated.error),
            error: !updated.ok,
          );
        });
      }
    }

    // 满足使用门槛后，在主窗口空闲时弹出一次里程碑 Star 引导（绝不与其他弹窗撞车）
    if (state.isOnline &&
        state.starPrompt.visible &&
        pending == null &&
        friendRequest == null &&
        asking == null &&
        notice == null &&
        !_pairingDialogOpen &&
        !_friendDialogOpen &&
        !_incomingDialogOpen &&
        !_officialDialogOpen &&
        !_starDialogOpen &&
        !_starPromptHandledThisSession &&
        _lifecycle == AppLifecycleState.resumed) {
      _starDialogOpen = true;
      _starPromptHandledThisSession = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await state.starPrompt.reload();
        if (!context.mounted) return;
        if (!state.isOnline ||
            !state.starPrompt.visible ||
            _lifecycle != AppLifecycleState.resumed) {
          setState(() => _starDialogOpen = false);
          return;
        }
        await showStarDialog(context, openUrl: openUrl);
        if (!state.starPrompt.done && state.starPrompt.visible) {
          state.starPrompt.later();
        }
        if (mounted) setState(() => _starDialogOpen = false);
      });
    }

    // 后台服务没装或没在跑时，其他页面都无从谈起，先引导把它启用
    final service = state.serviceState;
    final needsService =
        state.link == LinkState.offline &&
        service != null &&
        service != ServiceState.running;

    return Scaffold(
      body: Row(
        children: [
          _Sidebar(
            current: _section,
            onSelect: (s) => setState(() => _section = s),
          ),
          Expanded(
            // 像素主题：页面顶部垫一块场景（夜里的远山、白天的云），其他主题不画
            child: Stack(
              children: [
                if (context.showScenery)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: SceneHeader(controller: state.theme),
                  ),
                Positioned.fill(
                  child: needsService
                      ? const ServicePage()
                      : switch (_section) {
                          Section.history => const HistoryPage(),
                          Section.favorites => const FavoritesPage(),
                          Section.send => const SendPage(),
                          Section.sharedSpace => const SharedSpacePage(),
                          Section.friends => const FriendsPage(),
                          Section.devices => const DevicesPage(),
                          Section.official => const OfficialServicePage(),
                          Section.settings => const SettingsPage(),
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.current, required this.onSelect});

  final Section current;
  final ValueChanged<Section> onSelect;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;

    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: context.panel(p.sidebar),
        border: BorderDirectional(end: BorderSide(color: p.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mac 上顶部留白是红绿灯按钮所在的标题栏（内容铺满了整个窗口）；
          // Windows 用系统标题栏，内容从标题栏下面开始
          SizedBox(height: Platform.isMacOS ? 52 : Insets.lg),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              0,
              Insets.lg,
              Insets.lg,
            ),
            child: Row(
              children: [
                const AppMark(size: 22),
                const SizedBox(width: Insets.sm),
                Text(l.appName, style: context.text.titleSmall),
              ],
            ),
          ),
          _NavItem(
            icon: AppIcons.clock,
            label: l.navHistory,
            selected: current == Section.history,
            trailing: state.records.isEmpty ? null : '${state.records.length}',
            onTap: () => onSelect(Section.history),
          ),
          _NavItem(
            icon: AppIcons.star,
            label: l.navFavorites,
            selected: current == Section.favorites,
            trailing: state.favorites.isEmpty
                ? null
                : '${state.favorites.length}',
            onTap: () => onSelect(Section.favorites),
          ),
          _NavItem(
            icon: AppIcons.send,
            label: l.navSend,
            selected: current == Section.send,
            // 有文件在收发时显示进度环，否则显示新收到、还没看过的批数
            trailingWidget: _SendBadge(state: state),
            onTap: () => onSelect(Section.send),
          ),
          _NavItem(
            icon: AppIcons.folder,
            label: '共享空间',
            selected: current == Section.sharedSpace,
            trailingWidget: _SharedSpaceBadge(state: state),
            onTap: () => onSelect(Section.sharedSpace),
          ),
          _NavItem(
            icon: AppIcons.people,
            label: l.friendsTitle,
            selected: current == Section.friends,
            // 好友发来、等你接受的文件
            trailing: () {
              final n = state.askingIncoming
                  .where((t) => t.peerRole == 'friend')
                  .length;
              return n == 0 ? null : '$n';
            }(),
            onTap: () => onSelect(Section.friends),
          ),
          // 分两组：上面是用的（复制的内容、发文件），下面是管的（设备、服务、设置）
          const SizedBox(height: Insets.lg),
          _NavItem(
            icon: AppIcons.deviceLaptop,
            label: l.navDevices,
            selected: current == Section.devices,
            onTap: () => onSelect(Section.devices),
          ),
          _NavItem(
            icon: AppIcons.cloud,
            label: l.officialService,
            selected: current == Section.official,
            onTap: () => onSelect(Section.official),
          ),
          _NavItem(
            icon: AppIcons.gear,
            label: l.navSettings,
            selected: current == Section.settings,
            onTap: () => onSelect(Section.settings),
          ),
          const Spacer(),
          const _StarHint(),
          const _UpdateHint(),
          // 像素主题：底下一小块营地（深色是帐篷与篝火，浅色是小房子与花）
          if (context.showScenery) SceneSidebar(controller: state.theme),
          const _ConnectionFooter(),
        ],
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
    this.trailingWidget,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailing;
  final Widget? trailingWidget;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final selected = widget.selected;
    // 像素主题：选中项不整块填色，左边一条强调色竖条
    final bar = context.shape.pixel && selected;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 1),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          // 像素主题：选中项左边一个一闪一闪的 ▶，像游戏菜单的光标（从右到左时在右边，朝左）
          child: bar
              ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _navBox(context, p, selected, bar),
                    const PositionedDirectional(
                      start: -9,
                      top: 10,
                      child: PixelCursor(),
                    ),
                  ],
                )
              : _navBox(context, p, selected, bar),
        ),
      ),
    );
  }

  Widget _navBox(BuildContext context, AppPalette p, bool selected, bool bar) {
    return Container(
      height: 30,
      padding: EdgeInsetsDirectional.only(start: bar ? 6 : 10, end: 10),
      decoration: bar
          ? BoxDecoration(
              color: p.selection,
              border: BorderDirectional(
                start: BorderSide(color: p.accent, width: 4),
              ),
            )
          : context.shape.box(
              color: selected
                  ? p.selection
                  : (_hovered ? p.hover : Colors.transparent),
              radius: context.shape.sm,
            ),
      child: Row(
        children: [
          Icon(widget.icon, size: 16, color: selected ? p.accent : p.textDim),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.label,
              style: context.text.labelLarge?.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          if (widget.trailing != null)
            Text(widget.trailing!, style: context.text.labelSmall),
          ?widget.trailingWidget,
        ],
      ),
    );
  }
}

/// 侧边栏「隔空传送」右边的标记：有文件在收发时是一个小进度环（悬停列出每一批），
/// 否则是新收到、还没看过的批数，都没有时不显示。
class _SendBadge extends StatelessWidget {
  const _SendBadge({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final active = state.activeTransfers;
    if (active.isEmpty) {
      final n = state.unseenTransfers;
      return n == 0
          ? const SizedBox.shrink()
          : Text('$n', style: context.text.labelSmall);
    }
    final lines = [
      for (final t in active)
        () {
          final percent = t.totalBytes > 0
              ? '${(t.doneBytes.toInt() * 100 / t.totalBytes.toInt()).floor()}%'
              : '…';
          return t.direction == TransferDirection.TRANSFER_DIRECTION_OUTGOING
              ? l.sendingTo(t.deviceName, percent)
              : l.receivingFrom(t.deviceName, percent);
        }(),
    ];
    return Tooltip(
      message: lines.join('\n'),
      child: SizedBox.square(
        dimension: 12,
        child: ThemedSpinner(strokeWidth: 1.6, value: state.transferProgress),
      ),
    );
  }
}

/// 侧边栏「共享空间」右边的状态指示：同步中显示进度环，有冲突/熔断/异常显示告警点，
/// 手动或周期模式下有远端待同步条目显示数量，静默已同步时不打扰。
class _SharedSpaceBadge extends StatelessWidget {
  const _SharedSpaceBadge({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final st = state.sharedSpace;
    if (st == null || !st.enabled) return const SizedBox.shrink();
    final p = context.palette;

    if (st.circuitBreaker.triggered ||
        st.state == 'paused_root' ||
        st.state == 'paused_permission' ||
        st.conflictCount > 0) {
      final tip = st.circuitBreaker.triggered
          ? '批量删除保护已触发，请确认'
          : st.conflictCount > 0
          ? '有 ${st.conflictCount} 个文件冲突待处理'
          : (st.errorDetail.isNotEmpty ? st.errorDetail : '共享空间已暂停');
      return Tooltip(
        message: tip,
        child: Icon(
          AppIcons.exclamationmarkCircle,
          size: 13,
          color: st.circuitBreaker.triggered ? p.danger : p.warning,
        ),
      );
    }

    if (st.activeTransfers > 0 || st.state == 'scanning') {
      final pct = (st.transferProgress * 100).round();
      return Tooltip(
        message: st.activeTransfers > 0
            ? '正在同步 ${st.activeFile} · $pct%'
            : '正在扫描共享空间…',
        child: SizedBox.square(
          dimension: 12,
          child: ThemedSpinner(
            strokeWidth: 1.6,
            value: st.activeTransfers > 0 ? st.transferProgress : null,
          ),
        ),
      );
    }

    if (st.pendingRemoteCount > 0) {
      return Tooltip(
        message: '有 ${st.pendingRemoteCount} 项远端更新待同步',
        child: Text('${st.pendingRemoteCount}', style: context.text.labelSmall),
      );
    }

    return const SizedBox.shrink();
  }
}

/// 侧边栏底部的轻量常驻 GitHub Star 入口：点完或明确关闭后自动收起。
class _StarHint extends StatelessWidget {
  const _StarHint();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.isOnline || !state.starPrompt.showSidebarHint) {
      return const SizedBox.shrink();
    }
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.sm, 0, Insets.sm, Insets.xs),
      child: TextButton.icon(
        style: TextButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: p.textDim,
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        onPressed: () {
          state.starPrompt.starred();
          openUrl(StarPrompt.url);
        },
        icon: Icon(AppIcons.star, size: 15, color: p.accent),
        label: Text(
          context.l10n.starSidebar,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// 自动检查发现新版本时，侧边栏底部多一行，点开是更新窗口。不弹窗打扰。
class _UpdateHint extends StatelessWidget {
  const _UpdateHint();

  @override
  Widget build(BuildContext context) {
    final version = AppScope.of(context).updateAvailable;
    if (version.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.sm, 0, Insets.sm, Insets.xs),
      child: TextButton.icon(
        style: TextButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: p.accent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        onPressed: () => showUpdateDialog(context),
        icon: Icon(AppIcons.arrowDownCircle, size: 16),
        label: Text(
          context.l10n.updateSidebar(version),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// 侧边栏底部的连接状态。常驻可见，用户不必进设置页就知道能不能用。
class _ConnectionFooter extends StatelessWidget {
  const _ConnectionFooter();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final signaling = state.status?.signalingConnected ?? false;
    final online = state.onlinePeerCount;
    final l = context.l10n;

    // 服务器是可选的：没填地址时只在局域网里同步，是正常状态，不用警示色
    final (color, label) = switch (state.link) {
      LinkState.connecting => (p.textFaint, l.linkConnecting),
      LinkState.offline => (p.danger, state.error ?? l.linkServiceNotRunning),
      LinkState.online when state.lanBlocked => (p.warning, l.linkLanBlocked),
      LinkState.online when online > 0 => (p.online, l.linkOnlinePeers(online)),
      LinkState.online when state.serverConfigured && !signaling => (
        p.warning,
        state.lanEnabled ? l.linkServerUnreachable : l.notConnected,
      ),
      LinkState.online when state.serverConfigured => (
        p.online,
        l.linkServerConnected,
      ),
      LinkState.online when state.lanEnabled => (p.textFaint, l.linkLanMode),
      LinkState.online => (p.warning, l.linkNothingOn),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(
        Insets.lg,
        Insets.md,
        Insets.lg,
        Insets.md,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: context.shape.circle(color: color),
          ),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              label,
              style: context.text.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (state.runningBeta) ...[
            const SizedBox(width: Insets.xs),
            InkWell(
              borderRadius: BorderRadius.circular(context.shape.scaled(99)),
              onTap: () => showUpdateDialog(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: p.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(context.shape.scaled(99)),
                  border: Border.all(color: p.warning.withValues(alpha: 0.45)),
                ),
                child: Text(
                  'BETA',
                  style: context.text.labelSmall?.copyWith(
                    color: p.warning,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
