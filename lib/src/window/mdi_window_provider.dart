import 'package:flutter/widgets.dart';
import '../state/window_model.dart';
import '../workspace/mdi_window_controller.dart';

class MdiWindowProvider extends InheritedWidget {
  final WindowModel model;

  const MdiWindowProvider({
    super.key,
    required this.model,
    required super.child,
  });

  static WindowModel? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MdiWindowProvider>()?.model;
  }

  @override
  bool updateShouldNotify(MdiWindowProvider oldWidget) {
    return model != oldWidget.model;
  }
}
