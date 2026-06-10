import 'dart:ui';

/// Defines the initial position strategy for a newly opened window.
class WindowPosition {
  final Offset? offset;
  final bool isCenter;
  final bool isCascade;

  const WindowPosition({
    this.offset,
    this.isCenter = false,
    this.isCascade = false,
  });

  /// Positions the window cascading from the last opened window.
  factory WindowPosition.cascade() => const WindowPosition(isCascade: true);

  /// Positions the window exactly in the center of the workspace.
  factory WindowPosition.center() => const WindowPosition(isCenter: true);

  /// Positions the window at a specific (x, y) offset relative to the workspace.
  factory WindowPosition.at(double dx, double dy) => WindowPosition(offset: Offset(dx, dy));
}
