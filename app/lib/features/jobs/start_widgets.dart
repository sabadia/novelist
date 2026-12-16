import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/features/jobs/jobs_repository.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Whether the server says it has no model configured, so a job would fail.
final noModelsProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(serverInfoProvider).value?.modelsConfigured == false,
);

/// What would stop a job from doing anything, said before it is started.
class StartWarnings extends ConsumerWidget {
  const StartWarnings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final noModels = ref.watch(noModelsProvider);
    final noWorker = ref.watch(workerAliveProvider).value == false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (noModels) ...[
          const SizedBox(height: 12),
          ShadAlert.destructive(description: Text(l10n.noModels)),
        ],
        if (noWorker) ...[
          const SizedBox(height: 12),
          ShadAlert(description: Text(l10n.noWorker)),
        ],
      ],
    );
  }
}

/// A line under a field saying what is wrong with it.
class ProblemLine extends StatelessWidget {
  const ProblemLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: theme.textTheme.small.copyWith(
          color: theme.colorScheme.destructive,
        ),
      ),
    );
  }
}

/// The optional spending limit of a job about to be started.
class JobBudgetField extends StatelessWidget {
  const JobBudgetField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  /// Whether [text] can be sent: empty (no limit) or a valid amount.
  static bool accepts(String text) =>
      text.trim().isEmpty || isValidUsdLimit(text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.jobBudgetLabel, style: ShadTheme.of(context).textTheme.small),
        const SizedBox(height: 6),
        ShadInput(controller: controller, onChanged: (_) => onChanged()),
        if (!accepts(controller.text)) ProblemLine(l10n.moneyInvalid),
      ],
    );
  }
}
