import 'dart:ui';

/// Constraints that a window must adhere to when resizing.
class WindowConstraints {
  final Size minSize;
  final Size maxSize;

  const WindowConstraints({
    this.minSize = const Size(200, 150),
    this.maxSize = Size.infinite,
  });

  /// Clamps a given size so it adheres to these constraints.
  Size clamp(Size size) {
    double w = size.width.clamp(minSize.width, maxSize.width);
    double h = size.height.clamp(minSize.height, maxSize.height);
    return Size(w, h);
  }
}
