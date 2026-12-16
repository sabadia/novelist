import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/shell/commands.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Opens the palette over whatever is on screen.
Future<void> showCommandPalette(BuildContext context) {
  return showShadDialog<void>(
    context: context,
    builder: (_) => const CommandPalette(),
  );
}

/// Type to find a command, arrows to move, Enter to run, Escape to close.
class CommandPalette extends ConsumerStatefulWidget {
  const CommandPalette({super.key});

  @override
  ConsumerState<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<CommandPalette> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  int _selected = 0;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<AppCommand> _results() {
    final session = ref.read(sessionProvider).value;
    final identity = session is SignedIn ? session.identity : null;
    return searchCommands(commandsFor(context.l10n, identity), _query.text);
  }

  void _run(AppCommand command) {
    Navigator.of(context).pop();
    command.run(context, ref);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final results = _results();
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(
        () =>
            _selected = results.isEmpty ? 0 : (_selected + 1) % results.length,
      );
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(
        () => _selected = results.isEmpty
            ? 0
            : (_selected - 1 + results.length) % results.length,
      );
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter && results.isNotEmpty) {
      _run(results[_selected.clamp(0, results.length - 1)]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final results = _results();
    final selected = results.isEmpty
        ? 0
        : _selected.clamp(0, results.length - 1);
    return ShadDialog(
      title: Text(l10n.commandPaletteTitle),
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Focus(
            onKeyEvent: _onKey,
            child: ShadInput(
              controller: _query,
              focusNode: _focus,
              autofocus: true,
              placeholder: Text(l10n.searchPlaceholder),
              leading: const Icon(LucideIcons.search, size: 16),
              onChanged: (_) => setState(() => _selected = 0),
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.commandNoResults,
                      style: theme.textTheme.muted,
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final command = results[index];
                      final active = index == selected;
                      return GestureDetector(
                        onTap: () => _run(command),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: active ? theme.colorScheme.accent : null,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(command.icon, size: 16),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  command.label,
                                  style: theme.textTheme.small,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
