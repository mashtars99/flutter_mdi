import 'package:flutter/material.dart';
import 'mdi_window_controller.dart';
import '../theme/mdi_theme_data.dart';
import '../theme/mdi_theme.dart';
import '../menubar/mdi_menu_bar_config.dart';
import '../menubar/menu_bar_position.dart';
import '../menubar/mdi_menu_bar.dart';
import '../state/window_model.dart';
import '../window/mdi_window.dart';
import '../window/window_lifecycle.dart';

class MdiWorkspace extends StatefulWidget {
  final MdiWindowController controller;
  final MdiThemeData theme;
  final MdiMenuBarConfig menuBar;
  final Color? background;
  final void Function(String id)? onWindowClosed;
  final void Function(String id)? onWindowFocused;

  const MdiWorkspace({
    super.key,
    required this.controller,
    this.theme = const MdiThemeData(),
    this.menuBar = const MdiMenuBarConfig(),
    this.background = const Color(0xFFE0E0E0),
    this.onWindowClosed,
    this.onWindowFocused,
  });

  @override
  State<MdiWorkspace> createState() => _MdiWorkspaceState();
}

class _MdiWorkspaceState extends State<MdiWorkspace> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdate);
  }

  @override
  void didUpdateWidget(covariant MdiWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerUpdate);
      widget.controller.addListener(_onControllerUpdate);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    super.dispose();
  }

  void _onControllerUpdate() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MdiTheme(
      data: widget.theme,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            color: widget.background,
            child: _buildLayout(constraints),
          );
        },
      ),
    );
  }

  Widget _buildLayout(BoxConstraints constraints) {
    Widget workspaceArea = LayoutBuilder(
      builder: (context, workspaceConstraints) {
        // Update bounds asynchronously to avoid build phase issues
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.controller.setWorkspaceBounds(
            Rect.fromLTWH(0, 0, workspaceConstraints.maxWidth, workspaceConstraints.maxHeight)
          );
        });

        return Stack(
          children: widget.controller.windowModels.map((model) {
            return _buildWindowNode(model, workspaceConstraints);
          }).toList(),
        );
      },
    );

    Widget menuBarArea = _buildMenuBar();

    if (widget.menuBar.position == MenuBarPosition.bottom) {
      return Column(children: [Expanded(child: workspaceArea), menuBarArea]);
    } else if (widget.menuBar.position == MenuBarPosition.top) {
      return Column(children: [menuBarArea, Expanded(child: workspaceArea)]);
    } else if (widget.menuBar.position == MenuBarPosition.left) {
      return Row(children: [menuBarArea, Expanded(child: workspaceArea)]);
    } else {
      return Row(children: [Expanded(child: workspaceArea), menuBarArea]);
    }
  }

  Widget _buildWindowNode(WindowModel model, BoxConstraints constraints) {
    final isMinimized = model.lifecycle == WindowLifecycle.minimized;

    return AnimatedPositioned(
      key: ValueKey(model.entry.id),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      left: isMinimized ? constraints.maxWidth / 2 : model.currentRect.left,
      top: isMinimized ? constraints.maxHeight : model.currentRect.top,
      width: model.currentRect.width,
      height: model.currentRect.height,
      child: Offstage(
        offstage: isMinimized,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 200),
          scale: isMinimized ? 0.0 : 1.0,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isMinimized ? 0.0 : 1.0,
            child: MdiWindowFrame(
              model: model,
              workspaceBounds: Rect.fromLTWH(0, 0, constraints.maxWidth, constraints.maxHeight),
              onFocus: () {
                widget.controller.focus(model.entry.id);
                widget.onWindowFocused?.call(model.entry.id);
              },
              onClose: () {
                widget.controller.close(model.entry.id);
                widget.onWindowClosed?.call(model.entry.id);
              },
              onMinimize: () => widget.controller.minimize(model.entry.id),
              onMaximize: () => widget.controller.maximize(model.entry.id),
              onRestore: () => widget.controller.restore(model.entry.id),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuBar() {
    final sortedModels = widget.controller.windowModels.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final windows = sortedModels.map((m) => m.toWindowState()).toList();
    if (windows.isEmpty && !widget.menuBar.showWhenEmpty) {
      return const SizedBox.shrink();
    }

    final builder = widget.menuBar.builder ?? const DefaultMenuBar();
    return SizedBox(
      height: (widget.menuBar.position == MenuBarPosition.top || widget.menuBar.position == MenuBarPosition.bottom) ? widget.menuBar.height : null,
      width: (widget.menuBar.position == MenuBarPosition.left || widget.menuBar.position == MenuBarPosition.right) ? widget.menuBar.height : null,
      child: builder.buildBar(context, windows, widget.controller),
    );
  }
}
