import 'dart:ui';
import '../window/window_constraints.dart';
import 'resize_direction.dart';

class GeometryEngine {
  /// Computes the new `Rect` based on drag `delta`, applying constraints.
  static Rect computeResizedRect({
    required Rect current,
    required ResizeDirection direction,
    required Offset delta,
    required WindowConstraints constraints,
    required Rect workspaceBounds,
  }) {
    double left = current.left;
    double top = current.top;
    double width = current.width;
    double height = current.height;

    switch (direction) {
      case ResizeDirection.n:
        top += delta.dy;
        height -= delta.dy;
        break;
      case ResizeDirection.s:
        height += delta.dy;
        break;
      case ResizeDirection.e:
        width += delta.dx;
        break;
      case ResizeDirection.w:
        left += delta.dx;
        width -= delta.dx;
        break;
      case ResizeDirection.ne:
        top += delta.dy;
        height -= delta.dy;
        width += delta.dx;
        break;
      case ResizeDirection.nw:
        top += delta.dy;
        height -= delta.dy;
        left += delta.dx;
        width -= delta.dx;
        break;
      case ResizeDirection.se:
        height += delta.dy;
        width += delta.dx;
        break;
      case ResizeDirection.sw:
        height += delta.dy;
        left += delta.dx;
        width -= delta.dx;
        break;
      case ResizeDirection.move:
        left += delta.dx;
        top += delta.dy;
        break;
    }

    if (direction != ResizeDirection.move) {
      // Apply min/max constraints
      final constrainedSize = constraints.clamp(Size(width, height));
      
      // Adjust left/top if the constraint clamped the resize
      if (direction == ResizeDirection.w || direction == ResizeDirection.nw || direction == ResizeDirection.sw) {
        left += (width - constrainedSize.width);
      }
      if (direction == ResizeDirection.n || direction == ResizeDirection.nw || direction == ResizeDirection.ne) {
        top += (height - constrainedSize.height);
      }

      width = constrainedSize.width;
      height = constrainedSize.height;
    }

    // Optional: Clamp to workspaceBounds to ensure the window remains accessible
    // For moving, just clamp the top left to stay partially visible.
    // For simplicity, we just return the Rect here, clamping can be applied iteratively.

    return Rect.fromLTWH(left, top, width, height);
  }
}
