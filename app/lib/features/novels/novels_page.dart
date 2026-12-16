import 'package:flutter/widgets.dart';
import 'package:novelist_app/design/async_view.dart';
import 'package:novelist_app/l10n/l10n.dart';

/// A placeholder until the novel list exists.
class NovelsPage extends StatelessWidget {
  const NovelsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      EmptyState(message: context.l10n.novelsPlaceholder);
}
