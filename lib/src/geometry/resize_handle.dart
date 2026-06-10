import 'package:flutter/widgets.dart';
import 'resize_direction.dart';

class ResizeHandle extends StatelessWidget {
  final ResizeDirection direction;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragStartCallback? onPanStart;
  final GestureDragEndCallback? onPanEnd;
  final Widget? child;

  const ResizeHandle({
    super.key,
    required this.direction,
    required this.onPanUpdate,
    this.onPanStart,
    this.onPanEnd,
    this.child,
  });

  MouseCursor _getCursor() {
    switch (direction) {
      case ResizeDirection.n:
      case ResizeDirection.s:
        return SystemMouseCursors.resizeUpDown;
      case ResizeDirection.e:
      case ResizeDirection.w:
        return SystemMouseCursors.resizeLeftRight;
      case ResizeDirection.ne:
      case ResizeDirection.sw:
        return SystemMouseCursors.resizeUpRightDownLeft;
      case ResizeDirection.nw:
      case ResizeDirection.se:
        return SystemMouseCursors.resizeUpLeftDownRight;
      case ResizeDirection.move:
        return SystemMouseCursors.basic;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: _getCursor(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: onPanStart,
        onPanUpdate: onPanUpdate,
        onPanEnd: onPanEnd,
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}
