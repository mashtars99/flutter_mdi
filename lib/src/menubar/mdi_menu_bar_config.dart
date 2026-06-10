import 'package:flutter/widgets.dart';
import 'menu_bar_position.dart';
import 'menu_bar_delegate.dart';

class MdiMenuBarConfig {
  final MenuBarPosition position;
  final double height; // or width for left/right
  final Color backgroundColor;
  final bool showWhenEmpty;
  final MenuBarDelegate? builder;

  const MdiMenuBarConfig({
    this.position = MenuBarPosition.bottom,
    this.height = 40,
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.showWhenEmpty = false,
    this.builder,
  });
}
