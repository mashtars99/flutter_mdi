import 'package:flutter/widgets.dart';
import '../state/mdi_window_state.dart';

abstract class MdiWindowActions {
  void focus(String id);
  void close(String id);
  void minimize(String id);
  void maximize(String id);
  void restore(String id);
}

abstract class MenuBarDelegate {
  Widget buildBar(
    BuildContext context,
    List<MdiWindowState> windows,
    MdiWindowActions actions,
  );
}
