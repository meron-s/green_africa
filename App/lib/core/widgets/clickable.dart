import 'package:flutter/material.dart';

/// A wrapper widget that ensures a pointer/hand cursor ([SystemMouseCursors.click])
/// is displayed on hover across Web and Desktop platforms.
class Clickable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final HitTestBehavior behavior;
  final MouseCursor cursor;

  const Clickable({
    super.key,
    required this.child,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.behavior = HitTestBehavior.opaque,
    this.cursor = SystemMouseCursors.click,
  });

  @override
  Widget build(BuildContext context) {
    final isInteractive = onTap != null || onDoubleTap != null || onLongPress != null;
    return MouseRegion(
      cursor: isInteractive ? cursor : MouseCursor.defer,
      child: GestureDetector(
        behavior: behavior,
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: child,
      ),
    );
  }
}
