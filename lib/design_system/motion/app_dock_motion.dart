import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Tiny selection bounce wrapper (`1.0 -> 1.12 -> 1.0` over `240 ms`) for
/// bottom dock tab icons without modifying the dock component itself.
class AppDockMotion extends StatefulWidget {
  const AppDockMotion({
    super.key,
    required this.selected,
    required this.child,
    this.duration = AppMotion.dockBounceDuration,
    this.peakScale = AppMotion.dockBouncePeakScale,
  });

  final bool selected;
  final Widget child;
  final Duration duration;
  final double peakScale;

  @override
  State<AppDockMotion> createState() => _AppDockMotionState();
}

class _AppDockMotionState extends State<AppDockMotion>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _reduceMotion = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (!_initialized || reduce != _reduceMotion) {
      _reduceMotion = reduce;
      _initialized = true;
      if (_reduceMotion) {
        _controller?.dispose();
        _controller = null;
      } else {
        _controller ??= AnimationController(
          vsync: this,
          duration: widget.duration,
        );
      }
    }
  }

  @override
  void didUpdateWidget(covariant AppDockMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reduceMotion && !oldWidget.selected && widget.selected) {
      _controller?.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || _controller == null) return widget.child;

    return AnimatedBuilder(
      animation: _controller!,
      child: widget.child,
      builder: (context, child) {
        final v = _controller!.value;
        final scale = v == 0.0
            ? 1.0
            : 1.0 + (widget.peakScale - 1.0) * math.sin(v * math.pi);
        return Transform.scale(scale: scale, child: child);
      },
    );
  }
}
