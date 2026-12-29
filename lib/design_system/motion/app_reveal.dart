import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// One-time fade + rise entrance wrapper with optional index-based stagger.
///
/// Plays once per mount (and skips items past [AppMotion.maxAnimatedListItems]).
/// Under `MediaQuery.disableAnimations`, renders at final state immediately
/// with no controller or timer started.
class AppReveal extends StatefulWidget {
  const AppReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = AppMotion.base,
    this.riseOffset = AppMotion.riseOffset,
    this.curve = AppMotion.emphasized,
    this.playOnceCache,
    this.cacheKey,
  });

  final Widget child;
  final int index;
  final Duration duration;
  final double riseOffset;
  final Curve curve;

  /// Optional per-screen set of already-revealed keys so rebuilds or scroll
  /// recycling never replay the entrance animation.
  final Set<Object>? playOnceCache;
  final Object? cacheKey;

  @override
  State<AppReveal> createState() => _AppRevealState();
}

class _AppRevealState extends State<AppReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _animation;
  Timer? _delayTimer;
  bool _hasStarted = false;
  bool _skipAnimation = false;

  bool get _isAlreadyCached =>
      widget.playOnceCache != null &&
      widget.cacheKey != null &&
      widget.playOnceCache!.contains(widget.cacheKey);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final beyondListCap = widget.index >= AppMotion.maxAnimatedListItems;
    if (reduceMotion || beyondListCap || _isAlreadyCached) {
      _skipAnimation = true;
      return;
    }

    final controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _controller = controller;
    _animation = CurvedAnimation(parent: controller, curve: widget.curve);

    if (widget.playOnceCache != null && widget.cacheKey != null) {
      widget.playOnceCache!.add(widget.cacheKey!);
    }

    final delay = AppMotion.staggerDelayFor(widget.index);
    if (delay == Duration.zero) {
      controller.forward();
    } else {
      _delayTimer = Timer(delay, () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_skipAnimation || _animation == null) {
      return widget.child;
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _animation!,
        child: widget.child,
        builder: (context, child) {
          final v = _animation!.value;
          return Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1.0 - v) * widget.riseOffset),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
