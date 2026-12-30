import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

/// Horizontal drag wrapper for segmented controls and bottom docks.
///
/// Tracks the finger horizontally and snaps to the nearest of [slotCount] equal
/// slots on release (firing [onSelected] once per slot change with guarded
/// selection haptic).
class AppSwipeableSelection extends StatefulWidget {
  const AppSwipeableSelection({
    super.key,
    required this.slotCount,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
    this.enableHaptics = true,
  });

  final int slotCount;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget child;
  final bool enableHaptics;

  @override
  State<AppSwipeableSelection> createState() => _AppSwipeableSelectionState();
}

class _AppSwipeableSelectionState extends State<AppSwipeableSelection> {
  int _slotForDx(double dx, double width) {
    if (width <= 0 || widget.slotCount <= 1) return 0;
    final raw = (dx / width) * widget.slotCount;
    return raw.floor().clamp(0, widget.slotCount - 1);
  }

  void _selectIfChanged(int next) {
    if (next == widget.selectedIndex) return;
    if (widget.enableHaptics) {
      try {
        HapticFeedback.selectionClick();
      } catch (_) {
        // Guard platforms/tests without haptic hardware support.
      }
    }
    widget.onSelected(next);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: (details) {
            final slot = _slotForDx(
              details.localPosition.dx,
              constraints.maxWidth,
            );
            _selectIfChanged(slot);
          },
          onHorizontalDragEnd: (_) {
            // Selection already snapped live during drag.
          },
          child: widget.child,
        );
      },
    );
  }
}
