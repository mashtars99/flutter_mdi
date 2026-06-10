import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../window/window_entry.dart';
import '../window/window_lifecycle.dart';

/// A snapshot of a window's state for the menu bar.
class MdiWindowState {
  final WindowEntry entry;
  final WindowLifecycle lifecycle;
  final bool isFocused;
  final Rect currentRect;
  final Future<ui.Image?>? thumbnail;

  const MdiWindowState({
    required this.entry,
    required this.lifecycle,
    required this.isFocused,
    required this.currentRect,
    this.thumbnail,
  });
}
