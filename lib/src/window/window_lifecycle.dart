/// The lifecycle state of an MDI window.
enum WindowLifecycle {
  /// Window is open and visible on the workspace.
  normal,
  /// Window is minimized to the taskbar.
  minimized,
  /// Window takes up the entire workspace bounds.
  maximized,
  /// Window has been closed and removed.
  closed,
}
