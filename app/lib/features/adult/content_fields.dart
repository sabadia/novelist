import 'package:flutter/widgets.dart';
import 'package:novelist_app/features/adult/content_draft.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart' show ProblemLine;
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

String ratingName(AppLocalizations l10n, String wire) => switch (wire) {
  'mature' => l10n.ratingMature,
  'explicit' => l10n.ratingExplicit,
  _ => l10n.ratingGeneral,
};

String genreName(AppLocalizations l10n, String wire) =>
    wire == 'erotica' ? l10n.genreErotica : l10n.genreLiterary;

String formName(AppLocalizations l10n, String wire) => switch (wire) {
  'serial' => l10n.formSerial,
  'one_shot' => l10n.formOneShot,
  _ => l10n.formNovel,
};

String laneName(AppLocalizations l10n, String wire) => switch (wire) {
  'household' => l10n.laneHousehold,
  'step_family' => l10n.laneStepFamily,
  'blood_relation' => l10n.laneBloodRelation,
  'non_consent' => l10n.laneNonConsent,
  'power_play' => l10n.lanePowerPlay,
  'group' => l10n.laneGroup,
  'swap' => l10n.laneSwap,
  _ => l10n.laneExhibition,
};

String dialectName(AppLocalizations l10n, String wire) => switch (wire) {
  'bn_bd' => l10n.dialectBnBd,
  'bn_kolkata' => l10n.dialectBnKolkata,
  _ => l10n.dialectEn,
};

/// The content of a novel: rating, genre, form, the themes allowed, dialect,
/// dialogue style, youngest age and chapter length. Shown only where the
/// server and the token allow explicit fiction.
class ContentFields extends StatelessWidget {
  const ContentFields({
    super.key,
    required this.value,
    required this.language,
    required this.onChanged,
    required this.showProblems,
    this.beforeExplicit,
    this.readOnly = false,
  });

  final ContentDraft value;
  final String language;
  final ValueChanged<ContentDraft> onChanged;
  final bool showProblems;

  /// Asked when the person picks the explicit rating; false keeps the old one.
  final Future<bool> Function()? beforeExplicit;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final faults = showProblems ? value.faults() : <ContentFault>{};
    final dialects = dialectsFor(language);

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: theme.textTheme.small),
    );

    Widget choice(
      String text,
      List<String> options,
      String current,
      String Function(String) name,
      ValueChanged<String> pick,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label(text),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              (option == current ? ShadButton.new : ShadButton.outline)(
                size: ShadButtonSize.sm,
                onPressed: readOnly ? null : () => pick(option),
                child: Text(name(option)),
              ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.contentTitle, style: theme.textTheme.large),
        const SizedBox(height: 12),
        choice(
          l10n.contentRating,
          ratings,
          value.rating,
          (w) => ratingName(l10n, w),
          (rating) async {
            if (rating == 'explicit' && !value.explicit) {
              final go = beforeExplicit;
              if (go != null && !await go()) return;
            }
            onChanged(value.copyWith(rating: rating));
          },
        ),
        const SizedBox(height: 12),
        choice(
          l10n.contentGenre,
          genres,
          value.genre,
          (w) => genreName(l10n, w),
          (genre) => onChanged(value.copyWith(genre: genre)),
        ),
        const SizedBox(height: 12),
        choice(
          l10n.contentForm,
          forms,
          value.form,
          (w) => formName(l10n, w),
          (form) => onChanged(value.copyWith(form: form)),
        ),
        const SizedBox(height: 12),
        label(l10n.contentLanes),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final lane in lanes)
              (value.lanes.contains(lane)
                  ? ShadButton.new
                  : ShadButton.outline)(
                size: ShadButtonSize.sm,
                onPressed: readOnly
                    ? null
                    : () => onChanged(
                        value.copyWith(
                          lanes: value.lanes.contains(lane)
                              ? ({...value.lanes}..remove(lane))
                              : {...value.lanes, lane},
                        ),
                      ),
                child: Text(laneName(l10n, lane)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(l10n.contentLanesNote, style: theme.textTheme.muted),
        const SizedBox(height: 12),
        choice(
          l10n.contentDialect,
          dialects,
          dialects.contains(value.dialect) ? value.dialect! : '',
          (w) => dialectName(l10n, w),
          (dialect) => onChanged(value.copyWith(dialect: () => dialect)),
        ),
        const SizedBox(height: 12),
        choice(
          l10n.contentDialogue,
          dialogueFormats,
          value.dialogueFormat,
          (w) => w == 'script' ? l10n.dialogueScript : l10n.dialogueQuoted,
          (format) => onChanged(value.copyWith(dialogueFormat: format)),
        ),
        const SizedBox(height: 12),
        label(l10n.contentMinAge),
        SizedBox(
          width: 120,
          child: ShadInput(
            key: const ValueKey('min-age'),
            initialValue: value.minAge,
            readOnly: readOnly,
            keyboardType: TextInputType.number,
            onChanged: (v) => onChanged(value.copyWith(minAge: v)),
          ),
        ),
        if (faults.contains(ContentFault.minAge)) ProblemLine(l10n.errMinAge),
        const SizedBox(height: 4),
        Text(l10n.contentMinAgeNote, style: theme.textTheme.muted),
        const SizedBox(height: 12),
        label(l10n.contentWords),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            SizedBox(
              width: 140,
              child: ShadInput(
                key: const ValueKey('words-low'),
                initialValue: value.wordsLow,
                placeholder: Text(l10n.contentWordsLow),
                readOnly: readOnly,
                keyboardType: TextInputType.number,
                onChanged: (v) => onChanged(value.copyWith(wordsLow: v)),
              ),
            ),
            SizedBox(
              width: 140,
              child: ShadInput(
                key: const ValueKey('words-high'),
                initialValue: value.wordsHigh,
                placeholder: Text(l10n.contentWordsHigh),
                readOnly: readOnly,
                keyboardType: TextInputType.number,
                onChanged: (v) => onChanged(value.copyWith(wordsHigh: v)),
              ),
            ),
          ],
        ),
        if (faults.contains(ContentFault.words)) ProblemLine(l10n.errWords),
      ],
    );
  }
}
