import 'package:flutter/widgets.dart';
import 'package:novelist_app/design/typography.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Two versions of a text, paragraph by paragraph: unchanged paragraphs are
/// dimmed, removed ones are struck through on a red wash, added ones sit on a
/// green wash. Each change also has a text label, so colour is never the only
/// signal.
class ParagraphDiffView extends StatelessWidget {
  const ParagraphDiffView({
    super.key,
    required this.changes,
    this.fontSize = 15,
  });

  final List<TextChange> changes;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final base = proseStyle(
      fontSize: fontSize,
      color: theme.colorScheme.foreground,
    );
    Widget block(
      String label,
      Color wash,
      List<String> paragraphs, {
      bool strike = false,
    }) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: wash,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.small),
            const SizedBox(height: 4),
            for (final p in paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  p,
                  style: strike
                      ? base.copyWith(decoration: TextDecoration.lineThrough)
                      : base,
                ),
              ),
          ],
        ),
      );
    }

    final red = const Color(0xFFDC2626).withValues(alpha: 0.12);
    final green = const Color(0xFF16A34A).withValues(alpha: 0.12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final change in changes)
          switch (change.op) {
            ChangeOp.equal => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Opacity(
                opacity: 0.6,
                child: Text(
                  change.after.join('\n\n'),
                  style: base,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            ChangeOp.insert => block(l10n.diffAdded, green, change.after),
            ChangeOp.delete => block(
              l10n.diffRemoved,
              red,
              change.before,
              strike: true,
            ),
            ChangeOp.replace => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                block(l10n.diffRemoved, red, change.before, strike: true),
                block(l10n.diffAdded, green, change.after),
              ],
            ),
          },
      ],
    );
  }
}
