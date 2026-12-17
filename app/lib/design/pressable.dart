import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A tappable area that the keyboard can use too.
///
/// A bare `GestureDetector` answers a tap and nothing else: Tab skips it and
/// Enter and Space do nothing, so a person who cannot use a mouse or a touch
/// screen cannot reach it (WCAG 2.1.1). This takes focus, activates on Enter
/// and Space, shows a ring while it has focus, shows a pointer over it, and
/// tells a screen reader it is a button.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
    this.radius,
    this.excludeChildSemantics = false,
  });

  final VoidCallback onTap;
  final Widget child;

  /// The name a screen reader says. Left out, it is read from the child.
  final String? label;
  final bool? selected;

  /// The corners of the focus ring. The theme's radius when left out.
  final BorderRadius? radius;

  /// Say only [label], not what is inside.
  final bool excludeChildSemantics;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.excludeChildSemantics,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: widget.radius ?? theme.radius,
              border: _focused
                  ? Border.all(color: theme.colorScheme.ring, width: 2)
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
