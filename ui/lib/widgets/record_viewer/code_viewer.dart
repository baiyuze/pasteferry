import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:re_highlight/languages/bash.dart';
import 'package:re_highlight/languages/c.dart';
import 'package:re_highlight/languages/cpp.dart';
import 'package:re_highlight/languages/csharp.dart';
import 'package:re_highlight/languages/css.dart';
import 'package:re_highlight/languages/dart.dart';
import 'package:re_highlight/languages/diff.dart';
import 'package:re_highlight/languages/dockerfile.dart';
import 'package:re_highlight/languages/go.dart';
import 'package:re_highlight/languages/ini.dart';
import 'package:re_highlight/languages/java.dart';
import 'package:re_highlight/languages/javascript.dart';
import 'package:re_highlight/languages/json.dart';
import 'package:re_highlight/languages/kotlin.dart';
import 'package:re_highlight/languages/lua.dart';
import 'package:re_highlight/languages/makefile.dart';
import 'package:re_highlight/languages/markdown.dart';
import 'package:re_highlight/languages/php.dart';
import 'package:re_highlight/languages/plaintext.dart';
import 'package:re_highlight/languages/powershell.dart';
import 'package:re_highlight/languages/protobuf.dart';
import 'package:re_highlight/languages/python.dart';
import 'package:re_highlight/languages/ruby.dart';
import 'package:re_highlight/languages/rust.dart';
import 'package:re_highlight/languages/scss.dart';
import 'package:re_highlight/languages/shell.dart';
import 'package:re_highlight/languages/sql.dart';
import 'package:re_highlight/languages/swift.dart';
import 'package:re_highlight/languages/typescript.dart';
import 'package:re_highlight/languages/xml.dart';
import 'package:re_highlight/languages/yaml.dart';
import 'package:re_highlight/re_highlight.dart';
import 'package:re_highlight/styles/atom-one-dark.dart';
import 'package:re_highlight/styles/github.dart';

import '../../i18n.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../common.dart';
import 'preview_toolbar.dart';
import 'smart_text.dart';

/// 单例纯 Dart 语法高亮引擎（仅按需引入 31 种常用语言，AOT 树摇后增量极小）。
final Highlight _highlightEngine = Highlight()
  ..registerLanguages({
    'bash': langBash,
    'c': langC,
    'cpp': langCpp,
    'csharp': langCsharp,
    'css': langCss,
    'dart': langDart,
    'diff': langDiff,
    'dockerfile': langDockerfile,
    'go': langGo,
    'ini': langIni,
    'java': langJava,
    'javascript': langJavascript,
    'json': langJson,
    'kotlin': langKotlin,
    'lua': langLua,
    'makefile': langMakefile,
    'markdown': langMarkdown,
    'php': langPhp,
    'plaintext': langPlaintext,
    'powershell': langPowershell,
    'protobuf': langProtobuf,
    'python': langPython,
    'ruby': langRuby,
    'rust': langRust,
    'scss': langScss,
    'shell': langShell,
    'sql': langSql,
    'swift': langSwift,
    'typescript': langTypescript,
    'xml': langXml,
    'yaml': langYaml,
  });

const Map<String, (String id, String label)> _extLanguages = {
  'sh': ('bash', 'Shell'),
  'bash': ('bash', 'Bash'),
  'zsh': ('bash', 'Zsh'),
  'fish': ('bash', 'Shell'),
  'c': ('c', 'C'),
  'h': ('c', 'C Header'),
  'cc': ('cpp', 'C++'),
  'cpp': ('cpp', 'C++'),
  'cxx': ('cpp', 'C++'),
  'hpp': ('cpp', 'C++'),
  'cs': ('csharp', 'C#'),
  'css': ('css', 'CSS'),
  'scss': ('scss', 'SCSS'),
  'less': ('css', 'Less'),
  'dart': ('dart', 'Dart'),
  'diff': ('diff', 'Diff'),
  'patch': ('diff', 'Patch'),
  'dockerfile': ('dockerfile', 'Dockerfile'),
  'go': ('go', 'Go'),
  'ini': ('ini', 'INI'),
  'toml': ('ini', 'TOML'),
  'conf': ('ini', 'Config'),
  'cfg': ('ini', 'Config'),
  'env': ('bash', 'Env'),
  'properties': ('ini', 'Properties'),
  'java': ('java', 'Java'),
  'js': ('javascript', 'JavaScript'),
  'mjs': ('javascript', 'JavaScript'),
  'cjs': ('javascript', 'JavaScript'),
  'jsx': ('javascript', 'JSX'),
  'ts': ('typescript', 'TypeScript'),
  'tsx': ('typescript', 'TSX'),
  'json': ('json', 'JSON'),
  'jsonc': ('json', 'JSON'),
  'jsonl': ('json', 'JSONL'),
  'kt': ('kotlin', 'Kotlin'),
  'kts': ('kotlin', 'Kotlin'),
  'lua': ('lua', 'Lua'),
  'md': ('markdown', 'Markdown'),
  'markdown': ('markdown', 'Markdown'),
  'php': ('php', 'PHP'),
  'ps1': ('powershell', 'PowerShell'),
  'bat': ('bash', 'Batch'),
  'cmd': ('bash', 'Batch'),
  'proto': ('protobuf', 'Protobuf'),
  'py': ('python', 'Python'),
  'rb': ('ruby', 'Ruby'),
  'rs': ('rust', 'Rust'),
  'sql': ('sql', 'SQL'),
  'swift': ('swift', 'Swift'),
  'html': ('xml', 'HTML'),
  'htm': ('xml', 'HTML'),
  'xml': ('xml', 'XML'),
  'svg': ('xml', 'SVG'),
  'yaml': ('yaml', 'YAML'),
  'yml': ('yaml', 'YAML'),
  'log': ('plaintext', 'Log'),
  'txt': ('plaintext', 'Text'),
};

/// 按文件名、Shebang 或内容特征自动识别编程语言。
(String id, String label) detectCodeLanguage({String? fileName, required String content, String? explicitLanguage}) {
  if (explicitLanguage != null && explicitLanguage.isNotEmpty) {
    final norm = explicitLanguage.toLowerCase();
    if (_extLanguages.containsKey(norm)) return _extLanguages[norm]!;
    if (norm == 'html') return ('xml', 'HTML');
    return (norm, explicitLanguage.toUpperCase());
  }
  if (fileName != null && fileName.isNotEmpty) {
    final base = fileName.split('/').last.split('\\').last.toLowerCase();
    if (base == 'dockerfile') return ('dockerfile', 'Dockerfile');
    if (base == 'makefile') return ('makefile', 'Makefile');
    final dot = base.lastIndexOf('.');
    if (dot > 0 && dot < base.length - 1) {
      final ext = base.substring(dot + 1);
      final hit = _extLanguages[ext];
      if (hit != null) return hit;
    }
  }
  final head = content.trimLeft();
  if (head.startsWith('#!')) {
    final firstLine = head.split('\n').first.toLowerCase();
    if (firstLine.contains('python')) return ('python', 'Python');
    if (firstLine.contains('node')) return ('javascript', 'JavaScript');
    if (firstLine.contains('ruby')) return ('ruby', 'Ruby');
    if (firstLine.contains('bash') || firstLine.contains('sh') || firstLine.contains('zsh')) {
      return ('bash', 'Shell');
    }
  }
  if (tryFormatJson(head) != null) return ('json', 'JSON');
  final lowerHead = head.substring(0, math.min(head.length, 200)).toLowerCase();
  if (lowerHead.startsWith('<!doctype html') || lowerHead.startsWith('<html')) {
    return ('xml', 'HTML');
  }
  if (lowerHead.startsWith('<?xml') || lowerHead.startsWith('<svg')) {
    return ('xml', 'XML');
  }
  if (RegExp(r'^(SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER|WITH)\s+', caseSensitive: false).hasMatch(head)) {
    return ('sql', 'SQL');
  }
  if (RegExp(r'^(diff --git|---\s+\S+\n\+\+\+\s+\S+)').hasMatch(head)) {
    return ('diff', 'Diff');
  }
  if (RegExp(r'^(package\s+\w+|func\s+\w+)').hasMatch(head)) return ('go', 'Go');
  if (RegExp(r'^(def\s+\w+|from\s+\w+\s+import|import\s+\w+)').hasMatch(head) && head.contains(':')) {
    return ('python', 'Python');
  }
  if (RegExp(r'^(git|docker|kubectl|curl|ssh|sudo|brew|apt|npm|pnpm|flutter|go)\s+').hasMatch(head)) {
    return ('bash', 'Shell');
  }
  return ('plaintext', 'Code');
}

bool isMarkdownFileName(String? name) {
  if (name == null || name.isEmpty) return false;
  final lower = name.toLowerCase();
  return lower.endsWith('.md') || lower.endsWith('.markdown');
}

bool isHtmlFileName(String? name) {
  if (name == null || name.isEmpty) return false;
  final lower = name.toLowerCase();
  return lower.endsWith('.html') || lower.endsWith('.htm');
}

bool isSvgFileName(String? name) {
  if (name == null || name.isEmpty) return false;
  return name.toLowerCase().endsWith('.svg');
}

/// 判断剪贴板里的 `CLIP_KIND_HTML` 是否真的带有富文本/网页排版结构（表格、图片、标题、列表、链接、SVG/Canvas 等）。
/// 终端/编辑器/聊天软件复制普通文字或命令时常附带仅含 `<span>`/`<div>`/`<pre>` 的 HTML 外壳，这类应按普通文本/代码展示而非拉起 WebView。
bool isRichHtmlSnippet(String html) {
  final s = html.trim();
  if (s.isEmpty) return false;
  if (RegExp(r'<(table|tr|td|th|img|svg|canvas|iframe|video|audio|h[1-4]|ul|ol|li|blockquote|hr|style|script)\b', caseSensitive: false)
      .hasMatch(s)) {
    return true;
  }
  if (RegExp(r'<a\s+[^>]*href\s*=', caseSensitive: false).hasMatch(s)) {
    return true;
  }
  return false;
}

/// 启发式识别剪贴板纯文本是否为 Markdown 文档（需命中多项结构特征，避免误判普通短句）。
bool looksLikeMarkdown(String text) {
  final s = text.trim();
  if (s.length < 18 || s.length > 128 * 1024) return false;
  if (tryFormatJson(s) != null) return false;
  final lowerHead = s.substring(0, math.min(s.length, 80)).toLowerCase();
  if (lowerHead.startsWith('<!doctype html') || lowerHead.startsWith('<html')) return false;

  final lines = s.split('\n');
  if (lines.length < 2) return false;
  var score = 0;
  var hasHeading = false;
  var hasFence = false;
  final sample = lines.take(80);
  for (final raw in sample) {
    final l = raw.trimRight();
    if (RegExp(r'^#{1,6}\s+\S').hasMatch(l)) {
      hasHeading = true;
      score += 2;
    } else if (l.startsWith('```')) {
      hasFence = true;
      score += 2;
    } else if (RegExp(r'^[-*+]\s+(\[[ xX]\]\s+)?\S').hasMatch(l)) {
      score += 1;
    } else if (RegExp(r'^>\s+\S').hasMatch(l)) {
      score += 1;
    } else if (RegExp(r'^\|.+\|.+\|$').hasMatch(l)) {
      score += 2;
    }
  }
  if (RegExp(r'\*\*[^*\n]+\*\*').hasMatch(s)) score += 2;
  if (RegExp(r'`[^`\n]+`').hasMatch(s)) score += 1;
  if (RegExp(r'\[[^\]]+\]\(https?://[^)]+\)').hasMatch(s)) score += 2;
  return score >= 4 && (hasHeading || hasFence || score >= 6);
}

/// 返回匹配当前浅/深主题的语法高亮样式表（去掉 root 的白/黑背景以融合面板背景）。
Map<String, TextStyle> syntaxThemeFor(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final src = dark ? atomOneDarkTheme : githubTheme;
  final out = <String, TextStyle>{};
  src.forEach((k, v) {
    out[k] = k == 'root' ? v.copyWith(backgroundColor: Colors.transparent) : v;
  });
  return out;
}

/// 使用 re_highlight 将代码渲染为语法高亮 TextSpan（超 80 KB 时退回纯文本保证流畅）。
TextSpan highlightCodeToSpan({
  required String code,
  required String languageId,
  required TextStyle baseStyle,
  required Map<String, TextStyle> theme,
}) {
  if (code.isEmpty || languageId == 'plaintext' || code.length > 80 * 1024) {
    return TextSpan(text: code, style: baseStyle);
  }
  try {
    final res = _highlightEngine.highlight(code: code, language: languageId, ignoreIllegals: true);
    final renderer = TextSpanRenderer(baseStyle, theme);
    res.render(renderer);
    return renderer.span ?? TextSpan(text: code, style: baseStyle);
  } catch (_) {
    return TextSpan(text: code, style: baseStyle);
  }
}

/// 将 TextSpan 树按换行符 `\n` 拆分为逐行 TextSpan 列表，确保自动换行模式下行号与代码严格逐行对齐。
List<TextSpan> _splitSpanByLines(TextSpan root) {
  final lines = <List<TextSpan>>[<TextSpan>[]];

  void walk(InlineSpan node, TextStyle? inherited) {
    if (node is! TextSpan) return;
    final style = inherited == null ? node.style : inherited.merge(node.style);
    final text = node.text;
    if (text != null && text.isNotEmpty) {
      final parts = text.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) lines.add(<TextSpan>[]);
        if (parts[i].isNotEmpty) {
          lines.last.add(TextSpan(text: parts[i], style: style));
        }
      }
    }
    final children = node.children;
    if (children != null) {
      for (final c in children) {
        walk(c, style);
      }
    }
  }

  walk(root, root.style);
  return [
    for (final segs in lines)
      segs.isEmpty ? TextSpan(text: '', style: root.style) : TextSpan(children: segs),
  ];
}

/// 编辑器级只读代码展示组件：
/// - re_highlight 语法高亮（浅色/深色主题自适应）
/// - 固定左侧行号栏（SelectionContainer.disabled，框选复制绝不带入行号）
/// - 虚拟化 ListView.builder，支持千行日志/脚本流畅滚动
/// - 支持自动换行 / 横向滚动切换，以及顶部语言标签与一键复制
class CodeEditorPreview extends StatefulWidget {
  const CodeEditorPreview({
    super.key,
    required this.code,
    this.fileName,
    this.language,
    this.showToolbar = true,
    this.showLineNumbers = true,
    this.initialWrap = true,
    this.maxHeight = 420,
    this.expand = false,
    this.leadingToolbar = const [],
    this.extraTrailingToolbar = const [],
    this.highlightQuery,
  });

  final String code;
  final String? fileName;
  final String? language;
  final bool showToolbar;
  final bool showLineNumbers;
  final bool initialWrap;
  final double maxHeight;
  final bool expand;
  final List<Widget> leadingToolbar;
  final List<Widget> extraTrailingToolbar;
  final String? highlightQuery;

  @override
  State<CodeEditorPreview> createState() => _CodeEditorPreviewState();
}

class _CodeEditorPreviewState extends State<CodeEditorPreview> {
  late bool _wrapLines = widget.initialWrap;
  final ScrollController _vScroll = ScrollController();
  String? _cachedKey;
  List<TextSpan> _cachedLines = const [];
  String _langLabel = 'Code';

  @override
  void dispose() {
    _vScroll.dispose();
    super.dispose();
  }

  void _ensureHighlighted(BuildContext context, TextStyle baseStyle) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (langId, label) = detectCodeLanguage(
      fileName: widget.fileName,
      content: widget.code,
      explicitLanguage: widget.language,
    );
    final key = '$langId|$dark|${widget.code.hashCode}|${widget.code.length}|${baseStyle.fontSize}';
    if (_cachedKey == key) return;
    _cachedKey = key;
    _langLabel = label;
    final span = highlightCodeToSpan(
      code: widget.code,
      languageId: langId,
      baseStyle: baseStyle,
      theme: syntaxThemeFor(context),
    );
    _cachedLines = _splitSpanByLines(span);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final codeBg = dark ? const Color(0xFF16181D) : p.surface;
    final gutterBg = dark ? const Color(0xFF1C1F26) : p.fill;

    final baseStyle = (context.text.bodySmall ?? const TextStyle(fontSize: 12.5)).copyWith(
      fontFamily: monospaceFamily(context),
      fontFamilyFallback: monospaceFallbacks(context),
      fontSize: 12.5,
      height: 1.55,
      color: p.text,
    );

    _ensureHighlighted(context, baseStyle);
    final lineCount = _cachedLines.length;
    final digits = math.max(2, lineCount.toString().length);
    final gutterWidth = (digits * 8.5 + 18).clamp(36.0, 68.0);

    final editorBox = Container(
      constraints: widget.expand ? null : BoxConstraints(minHeight: 88, maxHeight: widget.maxHeight),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: codeBg,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: _wrapLines
          ? PreviewScrollbar(
              controller: _vScroll,
              child: SelectionArea(
                child: ListView.builder(
                  controller: _vScroll,
                  shrinkWrap: !widget.expand,
                  padding: const EdgeInsetsDirectional.fromSTEB(0, Insets.sm, 20, Insets.lg),
                  itemCount: lineCount,
                  itemBuilder: (context, i) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.showLineNumbers)
                        SelectionContainer.disabled(
                          child: Container(
                            width: gutterWidth,
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              '${i + 1}',
                              style: baseStyle.copyWith(
                                color: p.textFaint,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      if (widget.showLineNumbers)
                        Container(width: 1, height: 19, color: p.border.withValues(alpha: 0.45)),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Insets.sm + 2),
                          child: Text.rich(
                            _cachedLines[i],
                            softWrap: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : PreviewScrollbar(
              controller: _vScroll,
              child: SelectionArea(
                child: SingleChildScrollView(
                  controller: _vScroll,
                  padding: const EdgeInsetsDirectional.fromSTEB(0, Insets.sm, 20, Insets.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.showLineNumbers)
                        SelectionContainer.disabled(
                          child: Container(
                            width: gutterWidth,
                            color: gutterBg.withValues(alpha: 0.55),
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var i = 0; i < lineCount; i++)
                                  Text(
                                    '${i + 1}',
                                    style: baseStyle.copyWith(
                                      color: p.textFaint,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      if (widget.showLineNumbers)
                        Container(width: 1, color: p.border.withValues(alpha: 0.45)),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: Insets.sm + 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < lineCount; i++)
                                Text.rich(_cachedLines[i], softWrap: false),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );

    if (!widget.showToolbar) return editorBox;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        PreviewToolbar(
          leading: [
            ...widget.leadingToolbar,
            PreviewBadge(label: '$_langLabel · $lineCount'),
          ],
          trailing: [
            PreviewPillToggle(
              label: l.previewWrapLines,
              icon: Icons.wrap_text_rounded,
              selected: _wrapLines,
              onTap: () => setState(() => _wrapLines = !_wrapLines),
            ),
            PreviewActionPill(
              icon: AppIcons.copy,
              label: l.mCopy,
              onTap: () {
                Clipboard.setData(ClipboardData(text: widget.code));
                showToast(context, l.mCopied);
              },
            ),
            ...widget.extraTrailingToolbar,
          ],
        ),
        if (widget.expand) Expanded(child: editorBox) else editorBox,
      ],
    );
  }
}
