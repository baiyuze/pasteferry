import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;

import '../../i18n.dart';
import '../../icons.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../common.dart';
import 'code_viewer.dart';
import 'preview_toolbar.dart';

enum _HtmlViewMode { preview, plain, code }

/// HTML 双模式 / 三模式预览组件（默认「预览」模式，支持 `[预览 | 代码]` 及剪贴板 HTML 的 `纯文本` 模式）：
/// - macOS / Android：嵌入系统原生沙箱 WKWebView / WebView（0 MB 引擎打包增量），完整渲染 CSS/SVG/Canvas/JS
/// - Windows / Linux：纯 Dart 富文本结构化渲染 + 交互网页一键在浏览器预览
class HtmlDualPreview extends StatefulWidget {
  const HtmlDualPreview({
    super.key,
    required this.html,
    this.plainText,
    this.filePath,
    this.fileName,
    this.compact = false,
    this.maxHeight = 440,
    this.expand = false,
    this.isSvg = false,
  });

  final String html;
  final String? plainText;
  final String? filePath;
  final String? fileName;
  final bool compact;
  final double maxHeight;
  final bool expand;
  final bool isSvg;

  @override
  State<HtmlDualPreview> createState() => _HtmlDualPreviewState();
}

class _HtmlDualPreviewState extends State<HtmlDualPreview> {
  _HtmlViewMode _mode = _HtmlViewMode.preview;

  @override
  void didUpdateWidget(covariant HtmlDualPreview old) {
    super.didUpdateWidget(old);
    if (old.filePath != widget.filePath || old.html != widget.html) {
      _mode = _HtmlViewMode.preview;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final hasPlain = widget.plainText != null && widget.plainText!.trim().isNotEmpty;

    final segments = <(_HtmlViewMode, String)>[
      (_HtmlViewMode.preview, l.previewModePreview),
      if (hasPlain) (_HtmlViewMode.plain, l.previewPlainText),
      (_HtmlViewMode.code, l.previewModeCode),
    ];

    final modeSwitch = Segmented<_HtmlViewMode>(
      value: _mode,
      segments: segments,
      onChanged: (v) => setState(() => _mode = v),
    );

    if (_mode == _HtmlViewMode.code && !widget.compact) {
      return CodeEditorPreview(
        code: widget.html,
        fileName: widget.fileName ?? (widget.isSvg ? 'vector.svg' : 'index.html'),
        language: widget.isSvg ? 'svg' : 'html',
        maxHeight: widget.maxHeight,
        expand: widget.expand,
        leadingToolbar: [modeSwitch],
      );
    }

    if (_mode == _HtmlViewMode.plain && hasPlain) {
      final plainBox = Container(
        constraints: widget.expand ? null : BoxConstraints(minHeight: 88, maxHeight: widget.maxHeight),
        padding: const EdgeInsets.all(Insets.md),
        decoration: BoxDecoration(
          color: p.fill,
          borderRadius: BorderRadius.circular(context.shape.md),
          border: Border.all(color: p.border),
        ),
        child: SingleChildScrollView(
          child: SelectableText(
            widget.plainText!,
            style: context.text.bodyMedium?.copyWith(height: 1.55, color: p.text),
          ),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (!widget.compact)
            PreviewToolbar(
              leading: [modeSwitch],
              trailing: [
                PreviewActionPill(
                  icon: AppIcons.copy,
                  label: l.mCopy,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: widget.plainText!));
                    showToast(context, copiedToastText(l));
                  },
                ),
              ],
            ),
          if (widget.expand) Expanded(child: plainBox) else plainBox,
        ],
      );
    }

    // ── 默认：渲染预览模式 ──
    final dark = Theme.of(context).brightness == Brightness.dark;
    final stageHeight = widget.compact ? 220.0 : widget.maxHeight.clamp(280.0, 460.0);
    final renderHtml = widget.isSvg
        ? '<!doctype html><html><head><meta charset="utf-8"><style>html,body{margin:0;width:100%;height:100%;display:flex;align-items:center;justify-content:center;background:${dark ? "#1b1d22" : "#f5f6f8"};background-image:linear-gradient(45deg,${dark ? "#24272f" : "#e9ecef"} 25%,transparent 25%,transparent 75%,${dark ? "#24272f" : "#e9ecef"} 75%),linear-gradient(45deg,${dark ? "#24272f" : "#e9ecef"} 25%,transparent 25%,transparent 75%,${dark ? "#24272f" : "#e9ecef"} 75%);background-size:20px 20px;background-position:0 0,10px 10px;}svg{max-width:92%;max-height:92%;height:auto;width:auto;}</style></head><body>${widget.html}</body></html>'
        : widget.html;

    Widget previewStage;
    if (supportsNativeInlineWebView) {
      previewStage = ValueListenableBuilder<int>(
        valueListenable: PreviewLifecycle.modalOverlayDepth,
        builder: (context, modalDepth, _) {
          if (modalDepth > 0) {
            return Container(
              height: widget.expand ? null : stageHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.fill,
                borderRadius: BorderRadius.circular(context.shape.md),
                border: Border.all(color: p.border),
              ),
              child: Text(widget.fileName ?? 'HTML', style: context.text.bodySmall?.copyWith(color: p.textDim)),
            );
          }
          return ValueListenableBuilder<int>(
            valueListenable: PreviewLifecycle.releaseRevision,
            builder: (context, rev, _) {
              final innerRadius = (context.shape.md - 1).clamp(0.0, 24.0);
              final viewKey = ValueKey(
                'web_${rev}_${dark}_${innerRadius}_${widget.filePath ?? ''}_${renderHtml.hashCode}_${renderHtml.length}',
              );
              final creationParams = <String, Object?>{
                'html': renderHtml,
                'filePath': widget.isSvg ? '' : (widget.filePath ?? ''),
                'dark': dark,
                'cornerRadius': innerRadius,
              };
              final platformView = Platform.isMacOS
                  ? AppKitView(
                      key: viewKey,
                      viewType: 'com.pasteferry.app/web_preview_view',
                      creationParams: creationParams,
                      creationParamsCodec: const StandardMessageCodec(),
                    )
                  : AndroidView(
                      key: viewKey,
                      viewType: 'com.pasteferry.app/web_preview_view',
                      creationParams: creationParams,
                      creationParamsCodec: const StandardMessageCodec(),
                    );
              return Container(
                height: widget.expand ? null : stageHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF18181B) : Colors.white,
                  borderRadius: BorderRadius.circular(context.shape.md),
                  border: Border.all(color: p.border),
                ),
                // 内缩 1px 让原生视图完全落在 1px 边框内侧，不压住四角弧线
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: platformView,
                ),
              );
            },
          );
        },
      );
    } else {
      // Windows / Linux / 快捷窗口零重型依赖降级：结构化 Markdown 渲染；若无可读正文（如纯 SVG/Canvas）退回语法高亮源码，绝不白屏
      final mdText = _htmlToReadableMarkdown(widget.html);
      final readable = mdText.isNotEmpty ? mdText : (widget.plainText?.trim() ?? '');
      final looksInteractive = widget.isSvg || RegExp(r'<(script|canvas|svg)\b', caseSensitive: false).hasMatch(widget.html);
      if (readable.isEmpty) {
        previewStage = CodeEditorPreview(
          code: widget.html,
          fileName: widget.fileName ?? (widget.isSvg ? 'vector.svg' : 'index.html'),
          language: widget.isSvg ? 'svg' : 'html',
          showToolbar: false,
          maxHeight: stageHeight,
          expand: widget.expand,
        );
      } else {
        previewStage = Container(
          constraints: widget.expand ? null : BoxConstraints(minHeight: 120, maxHeight: stageHeight),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(context.shape.md),
            border: Border.all(color: p.border),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (looksInteractive && widget.filePath != null && widget.filePath!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
                    margin: const EdgeInsets.only(bottom: Insets.md),
                    decoration: BoxDecoration(
                      color: p.fill,
                      borderRadius: BorderRadius.circular(context.shape.sm),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        Icon(AppIcons.globe, size: 15, color: p.accent),
                        const SizedBox(width: Insets.sm),
                        Expanded(
                          child: Text(
                            widget.fileName ?? 'HTML',
                            style: context.text.bodySmall?.copyWith(color: p.textDim),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PreviewActionPill(
                          icon: AppIcons.openExternal,
                          label: l.previewOpenInBrowser,
                          onTap: () => openFile(widget.filePath!),
                        ),
                      ],
                    ),
                  ),
                ],
                MarkdownBody(
                  data: readable,
                  selectable: true,
                  extensionSet: md.ExtensionSet.gitHubFlavored,
                ),
              ],
            ),
          ),
        );
      }
    }

    if (widget.compact) return previewStage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        PreviewToolbar(
          leading: [modeSwitch],
          trailing: [
            if (widget.filePath != null && widget.filePath!.isNotEmpty && !Platform.isAndroid)
              PreviewActionPill(
                icon: AppIcons.openExternal,
                label: l.previewOpenInBrowser,
                onTap: () => openFile(widget.filePath!),
              ),
            PreviewActionPill(
              icon: AppIcons.copy,
              label: l.mCopy,
              onTap: () {
                Clipboard.setData(ClipboardData(text: widget.html));
                showToast(context, copiedToastText(l));
              },
            ),
          ],
        ),
        if (widget.expand) Expanded(child: previewStage) else previewStage,
      ],
    );
  }
}

/// Windows / Linux 轻量 HTML -> Markdown 静态渲染器（0 第三方依赖）。
String _htmlToReadableMarkdown(String html) {
  var s = html;
  s = s.replaceAll(RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), '');
  s = s.replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), '');
  s = s.replaceAll(RegExp(r'<head[\s\S]*?</head>', caseSensitive: false), '');
  s = s.replaceAllMapped(RegExp(r'<h([1-6])[^>]*>([\s\S]*?)</h\1>', caseSensitive: false), (m) {
    final lvl = int.tryParse(m.group(1) ?? '1') ?? 1;
    return '\n\n${'#' * lvl} ${_stripTags(m.group(2) ?? '').trim()}\n\n';
  });
  s = s.replaceAllMapped(RegExp(r'<a[^>]*href="([^"]+)"[^>]*>([\s\S]*?)</a>', caseSensitive: false), (m) {
    final label = _stripTags(m.group(2) ?? '').trim();
    return '[${label.isEmpty ? m.group(1)! : label}](${m.group(1)!})';
  });
  s = s.replaceAllMapped(RegExp(r'<(strong|b)[^>]*>([\s\S]*?)</\1>', caseSensitive: false), (m) => '**${_stripTags(m.group(2) ?? '')}**');
  s = s.replaceAllMapped(RegExp(r'<(em|i)[^>]*>([\s\S]*?)</\1>', caseSensitive: false), (m) => '*${_stripTags(m.group(2) ?? '')}*');
  s = s.replaceAllMapped(RegExp(r'<code[^>]*>([\s\S]*?)</code>', caseSensitive: false), (m) => '`${_stripTags(m.group(1) ?? '')}`');
  s = s.replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n- ');
  s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  s = s.replaceAll(RegExp(r'</(p|div|tr|blockquote)>', caseSensitive: false), '\n\n');
  s = _stripTags(s);
  s = s
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");
  s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return s.trim();
}

String _stripTags(String s) => s.replaceAll(RegExp(r'<[^>]+>'), '');
