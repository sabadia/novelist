import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A placeholder landing page until the connection screen exists.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ColoredBox(
      color: theme.colorScheme.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Novelist', style: theme.textTheme.h1),
            const SizedBox(height: 8),
            Text(
              'Write long novels in English and Bangla.',
              style: theme.textTheme.muted,
            ),
          ],
        ),
      ),
    );
  }
}
