import 'package:flutter/widgets.dart';
import 'mdi_theme_data.dart';

class MdiTheme extends InheritedWidget {
  final MdiThemeData data;

  const MdiTheme({
    super.key,
    required this.data,
    required super.child,
  });

  static MdiThemeData of(BuildContext context) {
    final MdiTheme? inherited = context.dependOnInheritedWidgetOfExactType<MdiTheme>();
    return inherited?.data ?? const MdiThemeData();
  }

  @override
  bool updateShouldNotify(MdiTheme oldWidget) => data != oldWidget.data;
}
