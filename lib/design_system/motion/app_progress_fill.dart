import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Paint/clip progress fill wrapper that smoothly animates a bar's fill from
/// `0` to [progress] (and re-animates smoothly when [progress] changes) with
/// **identical final geometry** and zero relayout.
class AppProgressFill extends StatefulWidget {
  const AppProgressFill({
    super.key,
    required this.progress,
    required this.child,
    this.duration = AppMotion.slow,
    this.curve = AppMotion.standard,
  });

  final double progress;
  final Widget child;
  final Duration duration;
  final Curve curve;

  @override
  State<AppProgressFill> createState() => _AppProgressFillState();
}

class _AppProgressFillState extends State<AppProgressFill>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  double _from = 0.0;
  bool _initialized = false;
  bool _reduceMotion = false;

  double get _clampedTarget => widget.progress.clamp(0.0, 1.0);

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
        )..forward();
      }
    }
  }

  @override
  void didUpdateWidget(covariant AppProgressFill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _from = oldWidget.progress.clamp(0.0, 1.0);
      if (!_reduceMotion) {
        _controller?.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || _controller == null) {
      return ClipRect(
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: _clampedTarget,
          heightFactor: 1.0,
          child: widget.child,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller!,
      child: widget.child,
      builder: (context, child) {
        final t = widget.curve.transform(_controller!.value);
        final current = (_from + (_clampedTarget - _from) * t).clamp(0.0, 1.0);
        return ClipRect(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: current,
            heightFactor: 1.0,
            child: child,
          ),
        );
      },
    );
  }
}
