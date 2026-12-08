import 'package:flutter/material.dart';

import '../i18n.dart';
import '../icons.dart';
import '../main.dart' show AppScope;
import '../star_prompt.dart';
import '../theme.dart';
import 'record_viewer/preview_toolbar.dart';

/// 里程碑 Star 引导弹窗：在用户真实用满门槛后轻量弹出一次，带真实同步次数与清晰的行动层级。
///
/// 规则见 [StarPrompt]：
/// - 绝不在首次启动或快捷粘贴窗口弹出；
/// - 点「去点 Star」或「不再提示」后永久不再出现；
/// - 点「以后再说」或点空白处/Esc 关闭则隔 7 天再提醒一次，最多 2 次。
Future<void> showStarDialog(
  BuildContext context, {
  required void Function(String url) openUrl,
}) => PreviewLifecycle.runWithModalOverlay<void>(
      () => showDialog<void>(
        context: context,
        builder: (_) => StarDialog(openUrl: openUrl),
      ),
    );

class StarDialog extends StatelessWidget {
  const StarDialog({super.key, required this.openUrl});

  final void Function(String url) openUrl;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final prompt = state.starPrompt;
    final l = context.l10n;
    final p = context.palette;
    final title = prompt.syncs >= StarPrompt.minSyncs
        ? l.starMilestoneTitle(prompt.syncs)
        : l.starTitle;

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(Insets.xxl, Insets.xxl, Insets.xxl, Insets.lg),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(context.shape.lg),
                ),
                alignment: Alignment.center,
                child: Icon(AppIcons.starFill, size: 24, color: p.accent),
              ),
              const SizedBox(height: Insets.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: Insets.sm),
              Text(
                l.starDialogBody,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(color: p.textDim, height: 1.5),
              ),
              const SizedBox(height: Insets.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    prompt.starred();
                    openUrl(StarPrompt.url);
                    Navigator.of(context).pop();
                  },
                  icon: Icon(AppIcons.starFill, size: 16),
                  label: Text(l.starAction),
                ),
              ),
              const SizedBox(height: Insets.sm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Insets.xs,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: p.textDim,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () {
                      prompt.later();
                      Navigator.of(context).pop();
                    },
                    child: Text(l.starLater),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: p.textFaint,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () {
                      prompt.dismiss();
                      Navigator.of(context).pop();
                    },
                    child: Text(l.starDismiss),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
