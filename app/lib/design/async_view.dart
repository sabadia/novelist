import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Shows an [AsyncValue] the same way everywhere: a skeleton while it loads
/// (and no spinner flashing in front of quick answers), the data, a plain
/// "nothing yet" when there is none, or the error with a way to try again.
///
/// While a refresh is under way the data already on screen stays, so a list
/// does not blink away to a skeleton.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.isEmpty,
    this.empty,
    this.onRetry,
    this.skeleton,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) data;

  /// Whether [T] holds nothing worth listing. Defaults to an empty collection.
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final VoidCallback? onRetry;
  final Widget? skeleton;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => skeleton ?? const SkeletonList(),
      error: (error, _) => ErrorPanel(error: error, onRetry: onRetry),
      data: (loaded) {
        final custom = isEmpty;
        final nothing = custom != null
            ? custom(loaded)
            : (loaded is Iterable && loaded.isEmpty) ||
                  (loaded is Map && loaded.isEmpty);
        if (nothing) {
          return empty ?? EmptyState(message: context.l10n.emptyDefault);
        }
        return data(context, loaded);
      },
    );
  }
}

/// A plain statement that there is nothing here, optionally with what to do.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: theme.textTheme.muted,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// An error in words, with the request id to quote and a retry when there is one.
/// Only a known [AppError] is described; anything else is the generic message,
/// so a raw exception (which can hold an address or a path) never reaches the screen.
class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final app = error is AppError ? error as AppError : null;
    final message = app == null ? l10n.errUnknown : errorText(l10n, app);
    final stale = app?.kind == AppErrorKind.stale;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          // Scrolls rather than overflows when large text leaves little room.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShadAlert.destructive(description: Text(message)),
                if (app?.requestId != null) ...[
                  const SizedBox(height: 8),
                  SelectableText(
                    l10n.requestId(app!.requestId!),
                    style: theme.textTheme.muted,
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  ShadButton.outline(
                    onPressed: onRetry,
                    child: Text(stale ? l10n.reload : l10n.retry),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grey bars where content will be. They pulse gently, and hold still when the
/// person has asked for less motion.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.rows = 4, this.compact = false});

  final int rows;

  /// Thin bars with no padding, for a small spot such as one scene's prose.
  final bool compact;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muted = ShadTheme.of(context).colorScheme.muted;
    return Semantics(
      label: context.l10n.loadingLabel,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => SingleChildScrollView(
            // Bars that do not fit are cut off, never an overflow stripe.
            physics: const NeverScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(widget.compact ? 0 : 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < widget.rows; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Opacity(
                        opacity: 0.55 + 0.45 * _controller.value,
                        child: Container(
                          height: widget.compact ? 16 : 48,
                          decoration: BoxDecoration(
                            color: muted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
