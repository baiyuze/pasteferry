import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;

import '../../i18n.dart';
import '../../icons.dart';
import '../../mobile/host.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../common.dart';
import 'code_viewer.dart';
import 'preview_toolbar.dart';
import 'smart_text.dart';

/// Markdown 双模式预览组件（默认「预览」模式，顶栏支持 `[预览 | 代码]` 一键切换）。
/// 代码块自动联动 re_highlight 着色。
class MarkdownDualPreview extends StatefulWidget {
  const MarkdownDualPreview({
    super.key,
    required this.content,
    this.fileName,
    this.compact = false,
    this.maxHeight = 440,
    this.expand = false,
  });

  final String content;
  final String? fileName;
  final bool compact;
  final double maxHeight;
  final bool expand;

  @override
  State<MarkdownDualPreview> createState() => _MarkdownDualPreviewState();
}

class _MarkdownDualPreviewState extends State<MarkdownDualPreview> {
  bool _showCode = false;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MarkdownDualPreview old) {
    super.didUpdateWidget(old);
    if (old.fileName != widget.fileName && old.content != widget.content) {
      _showCode = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;

    final modeSwitch = Segmented<bool>(
      value: _showCode,
      segments: [
        (false, l.previewModePreview),
        (true, l.previewModeCode),
      ],
      onChanged: (v) => setState(() => _showCode = v),
    );

    if (_showCode && !widget.compact) {
      return CodeEditorPreview(
        code: widget.content,
        fileName: widget.fileName ?? 'document.md',
        language: 'markdown',
        maxHeight: widget.maxHeight,
        expand: widget.expand,
        leadingToolbar: [modeSwitch],
      );
    }

    final mono = monospaceFamily(context);
    final monoFallbacks = monospaceFallbacks(context);
    final bodyStyle = context.text.bodyMedium?.copyWith(height: 1.65, color: p.text);
    final sheet = MarkdownStyleSheet(
      p: bodyStyle,
      h1: context.text.titleLarge?.copyWith(color: p.text, fontWeight: FontWeight.w700, height: 1.35),
      h2: context.text.titleMedium?.copyWith(color: p.text, fontWeight: FontWeight.w700, height: 1.35),
      h3: context.text.titleSmall?.copyWith(color: p.text, fontWeight: FontWeight.w600, height: 1.4),
      h4: context.text.labelLarge?.copyWith(color: p.text, fontWeight: FontWeight.w600),
      h5: context.text.labelMedium?.copyWith(color: p.text, fontWeight: FontWeight.w600),
      h6: context.text.labelSmall?.copyWith(color: p.textDim, fontWeight: FontWeight.w600),
      strong: bodyStyle?.copyWith(fontWeight: FontWeight.w700),
      em: bodyStyle?.copyWith(fontStyle: FontStyle.italic),
      a: bodyStyle?.copyWith(color: p.accent, decoration: TextDecoration.underline),
      code: context.text.bodySmall?.copyWith(
        fontFamily: mono,
        fontFamilyFallback: monoFallbacks,
        color: p.accent,
        backgroundColor: p.fill,
      ),
      codeblockPadding: EdgeInsets.zero,
      codeblockDecoration: const BoxDecoration(color: Colors.transparent),
      blockquote: bodyStyle?.copyWith(color: p.textDim),
      blockquotePadding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
      blockquoteDecoration: BoxDecoration(
        color: p.fill.withValues(alpha: 0.6),
        border: Border(left: BorderSide(color: p.accent, width: 3)),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.border, width: 1)),
      ),
      tableHead: context.text.labelMedium?.copyWith(color: p.text, fontWeight: FontWeight.w600),
      tableBody: context.text.bodySmall?.copyWith(color: p.text),
      tableBorder: TableBorder.all(color: p.border, width: 0.75),
      tableCellsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      listBullet: bodyStyle?.copyWith(color: p.accent),
      h1Padding: const EdgeInsets.only(top: 12, bottom: 6),
      h2Padding: const EdgeInsets.only(top: 12, bottom: 5),
      h3Padding: const EdgeInsets.only(top: 10, bottom: 4),
      pPadding: const EdgeInsets.only(bottom: 8),
    );

    final renderedBox = Container(
      constraints: widget.expand ? null : BoxConstraints(minHeight: 88, maxHeight: widget.maxHeight),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: PreviewScrollbar(
        controller: _scroll,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsetsDirectional.fromSTEB(
            widget.compact ? Insets.md : Insets.lg,
            widget.compact ? Insets.md : Insets.lg,
            (widget.compact ? Insets.md : Insets.lg) + 12,
            widget.compact ? Insets.lg : Insets.xl,
          ),
          child: MarkdownBody(
          data: widget.content,
          selectable: true,
          extensionSet: md.ExtensionSet.gitHubFlavored,
          styleSheet: sheet,
          builders: {
            'pre': _MarkdownCodeBlockBuilder(context),
          },
          onTapLink: (_, href, _) {
            if (href == null || href.isEmpty) return;
            final uri = Uri.tryParse(href);
            if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
            if (Platform.isAndroid) {
              Host.openUrl(href);
            } else {
              openUrl(href);
            }
          },
        ),
        ),
      ),
    );

    if (widget.compact) return renderedBox;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        PreviewToolbar(
          leading: [modeSwitch],
          trailing: [
            PreviewActionPill(
              icon: AppIcons.copy,
              label: l.mCopy,
              onTap: () {
                Clipboard.setData(ClipboardData(text: widget.content));
                showToast(context, copiedToastText(l));
              },
            ),
          ],
        ),
        if (widget.expand) Expanded(child: renderedBox) else renderedBox,
      ],
    );
  }
}

class _MarkdownCodeBlockBuilder extends MarkdownElementBuilder {
  _MarkdownCodeBlockBuilder(this.buildContext);

  final BuildContext buildContext;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    var codeText = element.textContent;
    if (codeText.endsWith('\n')) {
      codeText = codeText.substring(0, codeText.length - 1);
    }
    String? lang;
    final children = element.children;
    if (children != null && children.isNotEmpty && children.first is md.Element) {
      final cls = (children.first as md.Element).attributes['class'] ?? '';
      if (cls.startsWith('language-')) {
        lang = cls.substring('language-'.length).trim();
      }
    }
    final (langId, label) = detectCodeLanguage(content: codeText, explicitLanguage: lang);
    final baseStyle = (context.text.bodySmall ?? const TextStyle(fontSize: 12)).copyWith(
      fontFamily: monospaceFamily(context),
      fontFamilyFallback: monospaceFallbacks(context),
      fontSize: 12,
      height: 1.5,
      color: p.text,
    );
    final span = highlightCodeToSpan(
      code: codeText,
      languageId: langId,
      baseStyle: baseStyle,
      theme: syntaxThemeFor(context),
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: Insets.xs),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF16181D) : p.fill,
        borderRadius: BorderRadius.circular(context.shape.sm),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: p.fill.withValues(alpha: dark ? 0.45 : 0.9),
              border: Border(bottom: BorderSide(color: p.border, width: 0.5)),
            ),
            child: Row(
              children: [
                Text(label, style: context.text.labelSmall?.copyWith(color: p.textDim)),
                const Spacer(),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: codeText));
                    showToast(context, copiedToastText(context.l10n));
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.copy, size: 12, color: p.textDim),
                      const SizedBox(width: 4),
                      Text(context.l10n.mCopy, style: context.text.labelSmall?.copyWith(color: p.textDim)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(Insets.sm + 2),
            child: SelectableText.rich(span),
          ),
        ],
      ),
    );
  }
}
