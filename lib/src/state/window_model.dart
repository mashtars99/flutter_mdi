import 'package:flutter/widgets.dart';
import '../window/window_entry.dart';
import '../window/window_lifecycle.dart';
import 'mdi_window_state.dart';

class WindowModel extends ChangeNotifier {
  final WindowEntry entry;
  final int createdAt = DateTime.now().millisecondsSinceEpoch;
  
  Rect _currentRect;
  Rect _restoredRect;
  WindowLifecycle _lifecycle;
  WindowLifecycle _preMinimizedLifecycle;
  bool _isFocused;

  WindowModel({
    required this.entry,
    required Rect initialRect,
  })  : _currentRect = initialRect,
        _restoredRect = initialRect,
        _lifecycle = WindowLifecycle.normal,
        _preMinimizedLifecycle = WindowLifecycle.normal,
        _isFocused = true;

  Rect get currentRect => _currentRect;
  Rect get restoredRect => _restoredRect;
  WindowLifecycle get lifecycle => _lifecycle;
  bool get isFocused => _isFocused;

  void updateRect(Rect newRect) {
    _currentRect = newRect;
    if (_lifecycle == WindowLifecycle.normal) {
      _restoredRect = newRect;
    }
    notifyListeners();
  }

  void minimize() {
    if (!entry.minimizable || _lifecycle == WindowLifecycle.minimized) return;
    _preMinimizedLifecycle = _lifecycle;
    _lifecycle = WindowLifecycle.minimized;
    _isFocused = false;
    notifyListeners();
  }

  void maximize(Rect workspaceBounds) {
    if (!entry.maximizable || _lifecycle == WindowLifecycle.maximized) return;
    _lifecycle = WindowLifecycle.maximized;
    _currentRect = workspaceBounds;
    notifyListeners();
  }

  void restore() {
    if (_lifecycle == WindowLifecycle.minimized) {
      _lifecycle = _preMinimizedLifecycle;
      if (_lifecycle == WindowLifecycle.normal) {
        _currentRect = _restoredRect;
      }
    } else if (_lifecycle == WindowLifecycle.maximized) {
      _lifecycle = WindowLifecycle.normal;
      _currentRect = _restoredRect;
    } else {
      return;
    }
    notifyListeners();
  }

  void close() {
    if (!entry.closable || _lifecycle == WindowLifecycle.closed) return;
    _lifecycle = WindowLifecycle.closed;
    notifyListeners();
  }

  void focus() {
    if (_isFocused) return;
    _isFocused = true;
    notifyListeners();
  }

  void unfocus() {
    if (!_isFocused) return;
    _isFocused = false;
    notifyListeners();
  }

  MdiWindowState toWindowState() {
    return MdiWindowState(
      entry: entry,
      lifecycle: _lifecycle,
      isFocused: _isFocused,
      currentRect: _currentRect,
      // thumbnail can be fetched differently if needed
    );
  }
}
