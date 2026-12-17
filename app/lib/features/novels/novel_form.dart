import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/adult/content_draft.dart';
import 'package:novelist_app/features/adult/content_fields.dart';
import 'package:novelist_app/features/novels/novel_draft.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The form for a novel's brief: used to create a novel and to edit one.
///
/// The language is chosen only on creation: it cannot be changed afterwards.
class NovelForm extends ConsumerStatefulWidget {
  const NovelForm({
    super.key,
    required this.initial,
    required this.submitLabel,
    required this.busyLabel,
    required this.onSubmit,
    this.chooseLanguage = false,
    this.readOnly = false,
    this.showContent = false,
  });

  final NovelDraft initial;
  final String submitLabel;
  final String busyLabel;

  /// Sends the draft. Throws an [AppError] to show it in the form.
  final Future<void> Function(NovelDraft draft) onSubmit;
  final bool chooseLanguage;
  final bool readOnly;

  /// Offer the content settings (only where explicit fiction is allowed).
  final bool showContent;

  @override
  ConsumerState<NovelForm> createState() => _NovelFormState();
}

class _NovelFormState extends ConsumerState<NovelForm> {
  late final _title = TextEditingController(text: widget.initial.title);
  late final _premise = TextEditingController(text: widget.initial.premise);
  late final _style = TextEditingController(text: widget.initial.styleGuide);
  late String _language = widget.initial.language;
  late ContentDraft _content = widget.initial.content ?? const ContentDraft();

  bool _tried = false;
  bool _busy = false;
  bool _saved = false;
  AppError? _error;

  @override
  void dispose() {
    _title.dispose();
    _premise.dispose();
    _style.dispose();
    super.dispose();
  }

  NovelDraft get _draft => NovelDraft(
    title: _title.text.trim(),
    language: _language,
    premise: _premise.text,
    styleGuide: _style.text,
    content: widget.showContent ? _content : null,
  );

  Future<void> _submit() async {
    setState(() {
      _tried = true;
      _error = null;
      _saved = false;
    });
    final limits = ref.read(limitsProvider);
    if (validateNovelDraft(_draft, limits).isNotEmpty) return;
    if (widget.showContent && _content.faults().isNotEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.onSubmit(_draft);
      if (mounted) setState(() => _saved = true);
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _message(
    AppLocalizations l10n,
    String field,
    Map<String, FieldIssue> local,
  ) {
    final issue = local[field];
    if (issue != null && (_tried || issue.fault == FieldFault.tooLong)) {
      return switch (issue.fault) {
        FieldFault.required => l10n.fieldRequired,
        FieldFault.tooLong => l10n.fieldTooLong(issue.max, issue.count),
      };
    }
    final server = _error?.forField(field);
    return server == null || server.isEmpty ? null : server.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final limits = ref.watch(limitsProvider);
    final local = validateNovelDraft(_draft, limits);

    Widget field({
      required String label,
      required String name,
      required TextEditingController controller,
      required int max,
      String? hint,
      int lines = 1,
    }) {
      final message = _message(l10n, name, local);
      final count = controller.text.runes.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.small),
          const SizedBox(height: 6),
          lines == 1
              ? ShadInput(
                  controller: controller,
                  readOnly: widget.readOnly,
                  onChanged: (_) => setState(() => _saved = false),
                )
              : ShadTextarea(
                  controller: controller,
                  readOnly: widget.readOnly,
                  minHeight: 24.0 * lines,
                  maxHeight: 320,
                  onChanged: (_) => setState(() => _saved = false),
                ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: message != null
                    ? Text(
                        message,
                        style: theme.textTheme.small.copyWith(
                          color: theme.colorScheme.destructive,
                        ),
                      )
                    : hint != null
                    ? Text(hint, style: theme.textTheme.muted)
                    : const SizedBox.shrink(),
              ),
              Text(l10n.charCount(count, max), style: theme.textTheme.muted),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field(
          label: l10n.novelTitleLabel,
          name: 'title',
          controller: _title,
          max: limits['title'],
        ),
        const SizedBox(height: 16),
        if (widget.chooseLanguage) ...[
          Text(l10n.novelLanguageLabel, style: theme.textTheme.small),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in {
                'en': l10n.novelLanguageEn,
                'bn': l10n.novelLanguageBn,
              }.entries)
                (entry.key == _language ? ShadButton.new : ShadButton.outline)(
                  size: ShadButtonSize.sm,
                  onPressed: () => setState(() => _language = entry.key),
                  child: Text(entry.value),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.novelLanguageNote, style: theme.textTheme.muted),
          const SizedBox(height: 16),
        ],
        field(
          label: l10n.novelPremiseLabel,
          name: 'premise',
          controller: _premise,
          max: limits['premise'],
          hint: l10n.novelPremiseHint,
          lines: 6,
        ),
        const SizedBox(height: 16),
        if (widget.showContent) ...[
          ContentFields(
            value: _content,
            language: _language,
            showProblems: _tried,
            readOnly: widget.readOnly,
            beforeExplicit: () => confirmAdult(context, ref),
            onChanged: (v) => setState(() {
              _content = v;
              _saved = false;
            }),
          ),
          const SizedBox(height: 16),
        ],
        field(
          label: l10n.novelStyleLabel,
          name: 'style_guide',
          controller: _style,
          max: limits['style_guide'],
          hint: l10n.novelStyleHint,
          lines: 4,
        ),
        if (_error != null && _error!.fields.isEmpty) ...[
          const SizedBox(height: 12),
          ShadAlert.destructive(
            description: Text(
              _error!.kind == AppErrorKind.stale
                  ? l10n.changedElsewhere
                  : errorText(l10n, _error!),
            ),
          ),
        ],
        if (_saved) ...[
          const SizedBox(height: 12),
          Text(l10n.saved, style: theme.textTheme.small),
        ],
        const SizedBox(height: 16),
        if (!widget.readOnly)
          ShadButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? widget.busyLabel : widget.submitLabel),
          ),
      ],
    );
  }
}
