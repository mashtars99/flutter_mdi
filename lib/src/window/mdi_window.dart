import 'package:flutter/material.dart';
import '../state/window_model.dart';
import '../geometry/geometry_engine.dart';
import '../geometry/resize_direction.dart';
import '../geometry/resize_handle.dart';
import '../theme/mdi_theme.dart';
import '../theme/mdi_theme_data.dart';
import 'window_lifecycle.dart';
import 'mdi_window_provider.dart';

class MdiWindowFrame extends StatefulWidget {
  final WindowModel model;
  final Rect workspaceBounds;
  final VoidCallback onFocus;
  final VoidCallback onClose;
  final VoidCallback onMinimize;
  final VoidCallback onMaximize;
  final VoidCallback onRestore;

  const MdiWindowFrame({
    super.key,
    required this.model,
    required this.workspaceBounds,
    required this.onFocus,
    required this.onClose,
    required this.onMinimize,
    required this.onMaximize,
    required this.onRestore,
  });

  @override
  State<MdiWindowFrame> createState() => _MdiWindowFrameState();
}

class _MdiWindowFrameState extends State<MdiWindowFrame> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => widget.model.entry.restorable;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final theme = MdiTheme.of(context);
    final isFocused = widget.model.isFocused;

    return FocusScope(
      child: GestureDetector(
        onTapDown: (_) => widget.onFocus(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(theme.borderRadius),
                  border: Border.all(
                    color: isFocused ? theme.borderColorFocused : theme.borderColor,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isFocused ? 0.25 : 0.12),
                      blurRadius: isFocused ? theme.shadowElevation * 3 : theme.shadowElevation * 1.5,
                      spreadRadius: isFocused ? 2 : 0,
                      offset: Offset(0, isFocused ? theme.shadowElevation * 1.5 : theme.shadowElevation * 0.75),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(theme.borderRadius - 1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTitleBar(theme),
                      Expanded(
                        child: RepaintBoundary(
                          child: MdiWindowProvider(
                            model: widget.model,
                            child: widget.model.entry.content,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.model.entry.resizable && widget.model.lifecycle == WindowLifecycle.normal)
              ..._buildResizeHandles(theme),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildResizeHandles(MdiThemeData theme) {
    final double eSize = theme.resizeHandleSize;
    final double cSize = theme.resizeCornerSize;

    Widget buildHandle(ResizeDirection dir, {double? top, double? bottom, double? left, double? right, double? width, double? height}) {
      return Positioned(
        top: top, bottom: bottom, left: left, right: right,
        width: width, height: height,
        child: ResizeHandle(
          direction: dir,
          onPanStart: (_) => widget.onFocus(),
          onPanUpdate: (details) {
            final newRect = GeometryEngine.computeResizedRect(
              current: widget.model.currentRect,
              direction: dir,
              delta: details.delta,
              constraints: widget.model.entry.constraints,
              workspaceBounds: widget.workspaceBounds,
            );
            widget.model.updateRect(newRect);
          },
        ),
      );
    }

    return [
      // Edges
      buildHandle(ResizeDirection.n, top: -eSize/2, left: cSize, right: cSize, height: eSize),
      buildHandle(ResizeDirection.s, bottom: -eSize/2, left: cSize, right: cSize, height: eSize),
      buildHandle(ResizeDirection.e, right: -eSize/2, top: cSize, bottom: cSize, width: eSize),
      buildHandle(ResizeDirection.w, left: -eSize/2, top: cSize, bottom: cSize, width: eSize),
      // Corners
      buildHandle(ResizeDirection.nw, top: -cSize/2, left: -cSize/2, width: cSize, height: cSize),
      buildHandle(ResizeDirection.ne, top: -cSize/2, right: -cSize/2, width: cSize, height: cSize),
      buildHandle(ResizeDirection.sw, bottom: -cSize/2, left: -cSize/2, width: cSize, height: cSize),
      buildHandle(ResizeDirection.se, bottom: -cSize/2, right: -cSize/2, width: cSize, height: cSize),
    ];
  }

  Widget _buildTitleBar(MdiThemeData theme) {
    final entry = widget.model.entry;
    final isMax = widget.model.lifecycle == WindowLifecycle.maximized;
    
    final baseColor = isMax 
        ? const Color(0xFFF3F3F3) 
        : (widget.model.isFocused ? theme.titleBarColorFocused : theme.titleBarColor);
        
    final topColor = isMax 
        ? (Color.lerp(Colors.white, baseColor, 0.5) ?? Colors.white)
        : (Color.lerp(Colors.white, baseColor, 0.85) ?? baseColor);

    final textColor = isMax ? const Color(0xFF333333) : (theme.titleTextStyle.color ?? Colors.white);
    final textStyle = theme.titleTextStyle.copyWith(color: textColor);

    return ResizeHandle(
      direction: ResizeDirection.move,
      onPanStart: (_) => widget.onFocus(),
      onPanUpdate: (details) {
        if (!entry.resizable) return;
        final newRect = GeometryEngine.computeResizedRect(
          current: widget.model.currentRect,
          direction: ResizeDirection.move,
          delta: details.delta,
          constraints: entry.constraints,
          workspaceBounds: widget.workspaceBounds,
        );
        widget.model.updateRect(newRect);
      },
      child: Container(
        height: theme.titleBarHeight,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topColor, baseColor],
          ),
          border: const Border(
            bottom: BorderSide(color: Colors.black12, width: 1),
          ),
        ),
        child: Row(
          children: [
            if (entry.icon != null) ...[
              Icon(entry.icon, size: 16, color: textColor),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                entry.title,
                style: textStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _buildButtons(theme, isMax, textColor),
          ],
        ),
      ),
    );
  }

  Widget _buildButtons(MdiThemeData theme, bool isMax, Color color) {
    final bt = theme.buttonTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.model.entry.minimizable)
          _WindowBtn(icon: Icons.minimize, color: color, onTap: widget.onMinimize),
        SizedBox(width: bt.spacing),
        if (widget.model.entry.maximizable)
          _WindowBtn(icon: isMax ? Icons.filter_none : Icons.crop_square, color: color, onTap: isMax ? widget.onRestore : widget.onMaximize),
        SizedBox(width: bt.spacing),
        if (widget.model.entry.closable)
          _WindowBtn(icon: Icons.close, color: color, onTap: widget.onClose),
      ],
    );
  }
}

class _WindowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _WindowBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Icon(
            icon,
            size: 16,
            color: color,
          ),
        ),
      ),
    );
  }
}
