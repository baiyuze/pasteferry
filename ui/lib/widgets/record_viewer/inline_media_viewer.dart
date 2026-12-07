import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../i18n.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../../pixel_art.dart';
import 'preview_toolbar.dart';

/// 跨端内联视频/音频播放器（零 FFmpeg 打包增量）：
/// - macOS：原生 AVPlayer + FlutterTexture 显卡硬解，直接内联播放/暂停/拖拽进度/静音
/// - Android：原生 MediaPlayer + SurfaceTexture 硬件解码，直接内联播放/暂停/拖拽进度/静音
/// - Windows / Linux：系统高清首帧海报 + 一键调起默认播放器
/// 严格内存生命周期：切换记录、销毁组件或隐藏窗口到托盘时，立即释放底层解码器与纹理。
class InlineMediaViewer extends StatefulWidget {
  const InlineMediaViewer({
    super.key,
    required this.localPath,
    required this.fileName,
    this.compact = false,
    this.maxHeight = 360,
    this.expand = false,
  });

  final String localPath;
  final String fileName;
  final bool compact;
  final double maxHeight;
  final bool expand;

  @override
  State<InlineMediaViewer> createState() => _InlineMediaViewerState();
}

class _InlineMediaViewerState extends State<InlineMediaViewer> {
  int _gen = 0;
  NativeMediaInfo? _info;
  bool _loading = true;
  bool _failed = false;
  bool _playing = false;
  bool _muted = true; // 默认静音播放，防止点击视频记录时突兀外放声音
  bool _seeking = false;
  int _positionMs = 0;
  int _durationMs = 0;
  Timer? _pollTimer;
  String? _posterPath;

  bool get _isAudioOnly {
    final ext = widget.fileName.toLowerCase();
    return ext.endsWith('.mp3') ||
        ext.endsWith('.m4a') ||
        ext.endsWith('.wav') ||
        ext.endsWith('.aif') ||
        ext.endsWith('.aiff') ||
        ext.endsWith('.caf') ||
        ext.endsWith('.aac') ||
        ext.endsWith('.ogg') ||
        ext.endsWith('.flac') ||
        ext.endsWith('.opus') ||
        ext.endsWith('.wma');
  }

  @override
  void initState() {
    super.initState();
    PreviewLifecycle.releaseRevision.addListener(_onGlobalRelease);
    _openMedia();
  }

  @override
  void didUpdateWidget(covariant InlineMediaViewer old) {
    super.didUpdateWidget(old);
    if (old.localPath != widget.localPath) {
      _disposePlayer();
      _openMedia();
    }
  }

  @override
  void dispose() {
    PreviewLifecycle.releaseRevision.removeListener(_onGlobalRelease);
    _disposePlayer();
    super.dispose();
  }

  void _onGlobalRelease() {
    if (!mounted) return;
    _disposePlayer();
    setState(() {
      _playing = false;
    });
  }

  void _disposePlayer() {
    _gen++;
    _pollTimer?.cancel();
    _pollTimer = null;
    final pid = _info?.playerId;
    _info = null;
    if (pid != null) {
      unawaited(nativeMediaDispose(pid));
    }
  }

  Future<void> _openMedia() async {
    final seq = ++_gen;
    setState(() {
      _loading = true;
      _failed = false;
      _playing = false;
      _positionMs = 0;
      _durationMs = 0;
      _posterPath = null;
    });

    if (!supportsNativeInlineMedia) {
      final thumb = await desktopFileThumbnail(widget.localPath, maxSize: 960);
      if (!mounted || seq != _gen) return;
      setState(() {
        _posterPath = thumb;
        _loading = false;
      });
      return;
    }

    final info = await nativeMediaOpen(widget.localPath);
    if (!mounted || seq != _gen) {
      if (info != null) unawaited(nativeMediaDispose(info.playerId));
      return;
    }
    if (info == null) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    setState(() {
      _info = info;
      _durationMs = info.durationMs;
      _muted = true;
      _loading = false;
      _failed = false;
    });
    unawaited(nativeMediaSetVolume(info.playerId, 0.0));
  }

  Future<void> _togglePlay() async {
    if (_info == null) {
      await _openMedia();
      if (_info == null) return;
    }
    final pid = _info!.playerId;
    if (_playing) {
      await nativeMediaPause(pid);
      _pollTimer?.cancel();
      _pollTimer = null;
      if (mounted) setState(() => _playing = false);
    } else {
      await nativeMediaPlay(pid);
      if (mounted) setState(() => _playing = true);
      _startPolling();
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 250), (_) async {
      final pid = _info?.playerId;
      if (pid == null || !mounted || _seeking) return;
      final st = await nativeMediaStatus(pid);
      if (!mounted || st == null || _info?.playerId != pid) return;
      setState(() {
        _positionMs = st.positionMs;
        if (st.durationMs > 0) _durationMs = st.durationMs;
        _playing = st.playing;
      });
      if (!st.playing) {
        _pollTimer?.cancel();
        _pollTimer = null;
      }
    });
  }

  Future<void> _seekTo(int ms) async {
    final pid = _info?.playerId;
    if (pid == null) return;
    setState(() {
      _positionMs = ms;
      _seeking = false;
    });
    await nativeMediaSeek(pid, ms);
  }

  Future<void> _toggleMute() async {
    final pid = _info?.playerId;
    if (pid == null) return;
    final next = !_muted;
    setState(() => _muted = next);
    await nativeMediaSetVolume(pid, next ? 0.0 : 1.0);
  }

  String _fmtTime(int ms) {
    final sec = (ms / 1000).floor().clamp(0, 359999);
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;

    if (!supportsNativeInlineMedia) {
      return _posterFallbackCard(context, p, l);
    }

    if (_loading) {
      return Container(
        height: _isAudioOnly ? 110 : 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.fill,
          borderRadius: BorderRadius.circular(context.shape.md),
          border: Border.all(color: p.border),
        ),
        child: const ThemedSpinner(strokeWidth: 2),
      );
    }

    if (_failed) {
      return _posterFallbackCard(context, p, l);
    }

    final info = _info;
    final hasVideo = info != null && info.hasVideo && info.textureId != null;
    double aspect = 16 / 9;
    if (hasVideo && info.width > 0 && info.height > 0) {
      final rotated = info.rotationQuarterTurns.isOdd;
      final w = rotated ? info.height : info.width;
      final h = rotated ? info.width : info.height;
      aspect = (w / h).clamp(0.45, 2.6);
    }

    final maxDur = (_durationMs > 0 ? _durationMs : 1).toDouble();
    final sliderVal = _positionMs.clamp(0, _durationMs > 0 ? _durationMs : 1).toDouble();

    final videoStage = hasVideo
        ? GestureDetector(
            onTap: _togglePlay,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: AspectRatio(
                    aspectRatio: aspect,
                    child: RotatedBox(
                      quarterTurns: info.rotationQuarterTurns,
                      child: Texture(textureId: info.textureId!),
                    ),
                  ),
                ),
                if (!_playing)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xAA000000),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
                  ),
              ],
            ),
          )
        : null;

    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: hasVideo ? Colors.black : p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: (widget.expand && hasVideo) ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasVideo)
            if (widget.expand)
              Expanded(child: videoStage!)
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: widget.compact ? 200 : widget.maxHeight),
                child: videoStage,
              )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.sm),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(context.shape.sm),
                    ),
                    child: Icon(Icons.audiotrack_rounded, color: p.accent, size: 22),
                  ),
                  const SizedBox(width: Insets.md),
                  Expanded(
                    child: Text(
                      widget.fileName,
                      style: context.text.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            color: hasVideo ? const Color(0xFF14161A) : p.fill,
            padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  color: hasVideo ? Colors.white : p.text,
                  onPressed: _togglePlay,
                  icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 22),
                ),
                Text(
                  _fmtTime(_positionMs),
                  style: context.text.labelSmall?.copyWith(
                    color: hasVideo ? Colors.white70 : p.textDim,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                      activeTrackColor: p.accent,
                      inactiveTrackColor: (hasVideo ? Colors.white : p.textDim).withValues(alpha: 0.25),
                      thumbColor: p.accent,
                    ),
                    child: Slider(
                      value: sliderVal,
                      min: 0,
                      max: maxDur,
                      onChangeStart: (_) => setState(() => _seeking = true),
                      onChanged: (v) => setState(() => _positionMs = v.round()),
                      onChangeEnd: (v) => _seekTo(v.round()),
                    ),
                  ),
                ),
                Text(
                  _fmtTime(_durationMs),
                  style: context.text.labelSmall?.copyWith(
                    color: hasVideo ? Colors.white70 : p.textDim,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  color: hasVideo ? Colors.white70 : p.textDim,
                  onPressed: _toggleMute,
                  icon: Icon(_muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return (widget.expand && !hasVideo) ? Center(child: card) : card;
  }

  Widget _posterFallbackCard(BuildContext context, AppPalette p, AppLocalizations l) {
    final hasPoster = _posterPath != null && File(_posterPath!).existsSync();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: hasPoster ? Colors.black : p.fill,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: InkWell(
        onTap: () => openFile(widget.localPath),
        child: SizedBox(
          height: hasPoster ? 240 : 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (hasPoster)
                Positioned.fill(
                  child: Image.file(
                    File(_posterPath!),
                    fit: BoxFit.contain,
                    cacheWidth: 960,
                  ),
                ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: hasPoster ? const Color(0xAA000000) : p.accent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isAudioOnly ? Icons.audiotrack_rounded : Icons.play_arrow_rounded,
                      color: hasPoster ? Colors.white : p.accent,
                      size: 28,
                    ),
                  ),
                  if (!hasPoster) ...[
                    const SizedBox(height: Insets.sm),
                    Text(
                      widget.fileName,
                      style: context.text.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(l.previewOpenFile, style: context.text.bodySmall?.copyWith(color: p.textDim)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
