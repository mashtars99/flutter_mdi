import 'package:flutter/widgets.dart';

enum ResizeHandleVisibility {
  always,
  onHover,
  never,
}

class WindowButtonTheme {
  final Color minimizeColor;
  final Color maximizeColor;
  final Color closeColor;
  final double iconSize;
  final double spacing;

  const WindowButtonTheme({
    this.minimizeColor = const Color(0xFFE5A910), // typical amber
    this.maximizeColor = const Color(0xFF28C840), // typical green
    this.closeColor = const Color(0xFFFF5F57),    // typical red
    this.iconSize = 12,
    this.spacing = 8,
  });
}

class MdiThemeData {
  final double titleBarHeight;
  final Color titleBarColor;
  final Color titleBarColorFocused;
  final TextStyle titleTextStyle;
  final double borderRadius;
  final Color borderColor;
  final Color borderColorFocused;
  final double shadowElevation;
  final double resizeHandleSize;
  final double resizeCornerSize;
  final ResizeHandleVisibility showResizeHandles;
  final WindowButtonTheme buttonTheme;

  const MdiThemeData({
    this.titleBarHeight = 36,
    this.titleBarColor = const Color(0xFFF3F3F3),
    this.titleBarColorFocused = const Color(0xFFE5E5E5),
    this.titleTextStyle = const TextStyle(fontSize: 13, color: Color(0xFF333333), fontWeight: FontWeight.w500),
    this.borderRadius = 8,
    this.borderColor = const Color(0x1F000000), // Colors.black12 equivalent
    this.borderColorFocused = const Color(0x33000000), // slightly darker when focused
    this.shadowElevation = 8,
    this.resizeHandleSize = 8,
    this.resizeCornerSize = 16,
    this.showResizeHandles = ResizeHandleVisibility.onHover,
    this.buttonTheme = const WindowButtonTheme(),
  });
}
