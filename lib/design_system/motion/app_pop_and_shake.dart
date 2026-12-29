import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Confirmation pop wrapper (`1.0 -> 1.08 -> 1.0`) triggered whenever
/// [trigger] changes.
class AppPop extends StatefulWidget {
  const AppPop({
    super.key,
    required this.trigger,
    required this.child,
    this.peakScale = AppMotion.popPeakScale,
    this.duration = const Duration(milliseconds: 280),
  });

  final Object? trigger;
  final Widget child;
  final double peakScale;
  final Duration duration;

  @override
  State<AppPop> createState() => _AppPopState();
}

class _AppPopState extends State<AppPop> with SingleTickerProviderStateMixin {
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
  void didUpdateWidget(covariant AppPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reduceMotion && oldWidget.trigger != widget.trigger) {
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

/// Horizontal damped shake (`6 px`, 3 cycles, `300 ms`) triggered whenever
/// [trigger] changes to a new value (e.g. validation error / wrong answer).
class AppShake extends StatefulWidget {
  const AppShake({
    super.key,
    required this.trigger,
    required this.child,
    this.offsetPx = AppMotion.shakeOffsetPx,
    this.duration = AppMotion.shakeDuration,
  });

  final Object? trigger;
  final Widget child;
  final double offsetPx;
  final Duration duration;

  @override
  State<AppShake> createState() => _AppShakeState();
}

class _AppShakeState extends State<AppShake>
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
  void didUpdateWidget(covariant AppShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reduceMotion && oldWidget.trigger != widget.trigger) {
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
        final dx = v == 0.0
            ? 0.0
            : math.sin(v * math.pi * 6.0) * (1.0 - v) * widget.offsetPx;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}
