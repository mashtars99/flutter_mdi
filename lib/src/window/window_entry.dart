import 'package:flutter/widgets.dart';
import 'window_constraints.dart';
import 'window_position.dart';

/// Configuration for a single MDI window.
class WindowEntry {
  /// Unique identifier for the window. Opening a window with an existing ID will focus it instead.
  final String id;

  /// The title displayed in the window's title bar and taskbar.
  final String title;

  /// Optional icon displayed in the title bar and taskbar.
  final IconData? icon;

  /// The content widget to render inside the window.
  final Widget content;

  /// The initial size of the window when opened.
  final Size initialSize;

  /// The initial position strategy for the window.
  final WindowPosition initialPosition;

  /// The constraints applied to the window during resizing.
  final WindowConstraints constraints;

  /// Whether the window can be closed by the user.
  final bool closable;

  /// Whether the window can be minimized to the taskbar.
  final bool minimizable;

  /// Whether the window can be maximized.
  final bool maximizable;

  /// Whether the window can be resized by dragging its edges/corners.
  final bool resizable;

  /// Controls the state-preservation strategy (whether it survives minimize/maximize without state loss).
  final bool restorable;

  /// Arbitrary metadata attached to the window for application use.
  final Map<String, dynamic>? meta;

  const WindowEntry({
    required this.id,
    required this.title,
    this.icon,
    required this.content,
    this.initialSize = const Size(800, 600),
    this.initialPosition = const WindowPosition(isCascade: true), // defaults to cascade
    this.constraints = const WindowConstraints(),
    this.closable = true,
    this.minimizable = true,
    this.maximizable = true,
    this.resizable = true,
    this.restorable = true,
    this.meta,
  });
}
