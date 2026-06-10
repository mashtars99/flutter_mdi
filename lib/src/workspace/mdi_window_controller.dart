import 'package:flutter/widgets.dart';
import '../window/window_entry.dart';
import '../window/window_lifecycle.dart';
import '../state/window_model.dart';
import '../menubar/menu_bar_delegate.dart';

class WindowHandle {
  final String id;
  final MdiWindowController _controller;

  WindowHandle(this.id, this._controller);

  void minimize() => _controller.minimize(id);
  void maximize() => _controller.maximize(id);
  void restore() => _controller.restore(id);
  void close() => _controller.close(id);
  void focus() => _controller.focus(id);
}

class MdiWindowController extends ChangeNotifier implements MdiWindowActions {
  final List<WindowModel> _windows = [];
  Rect _workspaceBounds = Rect.zero;

  List<WindowEntry> get openWindows => _windows.map((w) => w.entry).toList();
  List<WindowModel> get windowModels => List.unmodifiable(_windows);

  void setWorkspaceBounds(Rect bounds) {
    if (_workspaceBounds == bounds) return;
    _workspaceBounds = bounds;
    // Potentially adjust windows that are maximized
    for (final w in _windows) {
      if (w.lifecycle == WindowLifecycle.maximized) {
        w.updateRect(bounds);
      }
    }
  }

  bool isOpen(String id) {
    return _windows.any((w) => w.entry.id == id);
  }

  WindowHandle open(WindowEntry entry) {
    if (isOpen(entry.id)) {
      focus(entry.id);
      return WindowHandle(entry.id, this);
    }

    final initialRect = _computeInitialRect(entry);
    final model = WindowModel(entry: entry, initialRect: initialRect);
    
    // unfocus others
    for (final w in _windows) {
      w.unfocus();
    }
    
    _windows.add(model);
    
    model.addListener(notifyListeners);
    notifyListeners();

    return WindowHandle(entry.id, this);
  }

  Rect _computeInitialRect(WindowEntry entry) {
    double x = 0, y = 0;
    
    if (entry.initialPosition.isCenter) {
      x = (_workspaceBounds.width - entry.initialSize.width) / 2;
      y = (_workspaceBounds.height - entry.initialSize.height) / 2;
    } else if (entry.initialPosition.isCascade) {
      final offset = _windows.length * 30.0;
      x = 30.0 + offset;
      y = 30.0 + offset;
      // loop back if it exceeds workspace
      if (x + entry.initialSize.width > _workspaceBounds.width) x = 30.0;
      if (y + entry.initialSize.height > _workspaceBounds.height) y = 30.0;
    } else if (entry.initialPosition.offset != null) {
      x = entry.initialPosition.offset!.dx;
      y = entry.initialPosition.offset!.dy;
    }

    return Rect.fromLTWH(x, y, entry.initialSize.width, entry.initialSize.height);
  }

  @override
  void focus(String id) {
    final index = _windows.indexWhere((w) => w.entry.id == id);
    if (index == -1) return;

    final model = _windows[index];
    if (model.lifecycle == WindowLifecycle.minimized) {
      model.restore();
    }

    for (final w in _windows) {
      if (w.entry.id == id) {
        w.focus();
      } else {
        w.unfocus();
      }
    }

    // Move focused to end (top of Z-order)
    _windows.removeAt(index);
    _windows.add(model);

    notifyListeners();
  }

  @override
  void minimize(String id) {
    _getModel(id)?.minimize();
  }

  @override
  void maximize(String id) {
    final model = _getModel(id);
    if (model != null) {
      model.maximize(_workspaceBounds);
      focus(id);
    }
  }

  @override
  void restore(String id) {
    final model = _getModel(id);
    if (model != null) {
      model.restore();
      focus(id);
    }
  }

  @override
  void close(String id) {
    final model = _getModel(id);
    if (model != null) {
      model.close();
      model.removeListener(notifyListeners);
      _windows.remove(model);
      
      // focus the next topmost window if any
      if (_windows.isNotEmpty) {
        _windows.last.focus();
      }
      
      notifyListeners();
    }
  }

  WindowModel? _getModel(String id) {
    try {
      return _windows.firstWhere((w) => w.entry.id == id);
    } catch (_) {
      return null;
    }
  }
}
