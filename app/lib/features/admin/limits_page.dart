import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/features/admin/models_page.dart'
    show Finding, FindingsPanel;
import 'package:novelist_app/features/admin/models_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart' show ProblemLine;
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The two rate limits the API applies to every caller.
class LimitsPage extends ConsumerWidget {
  const LimitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<SystemView>(
      value: ref.watch(systemProvider),
      onRetry: () => ref.invalidate(systemProvider),
      skeleton: const SkeletonList(rows: 2, compact: true),
      data: (context, view) =>
          _LimitsForm(key: ValueKey(view.version), view: view),
    );
  }
}

/// A whole number from 0 to 1,000,000, or null.
int? parseLimit(String text) {
  final number = int.tryParse(text.trim());
  return number != null && number >= 0 && number <= 1000000 ? number : null;
}

class _LimitsForm extends ConsumerStatefulWidget {
  const _LimitsForm({super.key, required this.view});

  final SystemView view;

  @override
  ConsumerState<_LimitsForm> createState() => _LimitsFormState();
}

class _LimitsFormState extends ConsumerState<_LimitsForm> {
  late String _rate = '${widget.view.settings.rateLimitPerMinute ?? 600}';
  late String _auth = '${widget.view.settings.authFailuresPerMinute ?? 30}';
  bool _tried = false;
  bool _busy = false;
  AppError? _error;
  List<Finding>? _findings;
  String? _notice;

  SystemSettings? get _settings {
    final rate = parseLimit(_rate), auth = parseLimit(_auth);
    if (rate == null || auth == null) return null;
    return SystemSettings((b) {
      b
        ..rateLimitPerMinute = rate
        ..authFailuresPerMinute = auth;
    });
  }

  Future<void> _run(Future<void> Function(SystemSettings) job) async {
    setState(() {
      _tried = true;
      _error = null;
      _notice = null;
    });
    final settings = _settings;
    if (settings == null) return;
    setState(() => _busy = true);
    try {
      await job(settings);
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _check() => _run((settings) async {
    final found = await ref
        .read(modelsRepositoryProvider)!
        .checkSystem(settings);
    if (mounted) {
      setState(() => _findings = [for (final i in found) Finding.fromIssue(i)]);
    }
  });

  Future<void> _save() => _run((settings) async {
    await ref
        .read(modelsRepositoryProvider)!
        .saveSystem(settings, widget.view.version);
    final found = await ref
        .read(modelsRepositoryProvider)!
        .checkSystem(settings);
    ref.invalidate(systemProvider);
    if (mounted) {
      setState(() {
        _notice = context.l10n.systemSaved;
        _findings = [for (final i in found) Finding.fromIssue(i)];
      });
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.systemHint, style: theme.textTheme.muted),
          const SizedBox(height: 16),
          Text(l10n.systemRate, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            key: const ValueKey('rate'),
            initialValue: _rate,
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() {
              _rate = v;
              _findings = null;
            }),
          ),
          if (_tried && parseLimit(_rate) == null) ProblemLine(l10n.errLimit),
          const SizedBox(height: 12),
          Text(l10n.systemAuth, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            key: const ValueKey('auth'),
            initialValue: _auth,
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(() {
              _auth = v;
              _findings = null;
            }),
          ),
          if (_tried && parseLimit(_auth) == null) ProblemLine(l10n.errLimit),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton(
                onPressed: _busy ? null : _save,
                child: Text(l10n.modelsSave),
              ),
              ShadButton.outline(
                onPressed: _busy ? null : _check,
                child: Text(l10n.modelsCheck),
              ),
            ],
          ),
          if (_notice != null) ...[
            const SizedBox(height: 12),
            ShadAlert(description: Text(_notice!)),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
          if (_findings != null) ...[
            const SizedBox(height: 12),
            FindingsPanel(findings: _findings!),
          ],
        ],
      ),
    );
  }
}
