import 'package:flutter/material.dart';
import '../menubar/menu_bar_delegate.dart';
import '../state/mdi_window_state.dart';
import '../window/window_lifecycle.dart';

class DefaultMenuBar extends StatelessWidget implements MenuBarDelegate {
  const DefaultMenuBar({super.key});

  @override
  Widget buildBar(BuildContext context, List<MdiWindowState> windows, MdiWindowActions actions) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final w in windows)
              _TaskbarChip(
                state: w,
                onTap: () {
                  if (w.isFocused && w.lifecycle == WindowLifecycle.normal) {
                    actions.minimize(w.entry.id);
                  } else if (w.lifecycle == WindowLifecycle.minimized) {
                    actions.restore(w.entry.id);
                  } else {
                    actions.focus(w.entry.id);
                  }
                },
                onClose: () => actions.close(w.entry.id),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // This build method won't be called directly when used as delegate, 
    // but we implement it just to satisfy StatelessWidget constraints cleanly.
    return const SizedBox();
  }
}

class _TaskbarChip extends StatelessWidget {
  final MdiWindowState state;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _TaskbarChip({
    required this.state,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMin = state.lifecycle == WindowLifecycle.minimized;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: state.isFocused ? Colors.blue.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: state.isFocused ? Colors.blue : Colors.black12,
          ),
        ),
        constraints: const BoxConstraints(maxWidth: 150),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.entry.icon != null) ...[
              Icon(
                state.entry.icon,
                size: 14,
                color: isMin ? Colors.grey : Colors.black87,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                state.entry.title,
                style: TextStyle(
                  fontSize: 12,
                  color: isMin ? Colors.grey : Colors.black87,
                  fontWeight: state.isFocused ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onClose,
              child: const Icon(Icons.close, size: 14, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
