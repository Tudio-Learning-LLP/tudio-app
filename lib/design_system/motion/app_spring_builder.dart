import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Animates a double toward [target] using a physics [SpringSimulation].
///
/// Retargeting mid-flight preserves the current velocity so rapid taps feel
/// fluid and never snap. Under reduced motion, snaps immediately with no
/// running controller.
class AppSpringBuilder extends StatefulWidget {
  const AppSpringBuilder({
    super.key,
    required this.target,
    required this.builder,
    this.spring = AppMotion.springSnappy,
    this.initialValue,
    this.child,
  });

  final double target;
  final SpringDescription spring;
  final double? initialValue;
  final Widget Function(BuildContext context, double value, Widget? child)
  builder;
  final Widget? child;

  @override
  State<AppSpringBuilder> createState() => _AppSpringBuilderState();
}

class _AppSpringBuilderState extends State<AppSpringBuilder>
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
        _controller ??= AnimationController.unbounded(
          vsync: this,
          value: widget.initialValue ?? widget.target,
        );
        if (_controller!.value != widget.target) {
          _driveTo(widget.target);
        }
      }
    }
  }

  @override
  void didUpdateWidget(covariant AppSpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reduceMotion && oldWidget.target != widget.target) {
      _driveTo(widget.target);
    }
  }

  void _driveTo(double nextTarget) {
    final c = _controller;
    if (c == null) return;
    final simulation = SpringSimulation(
      widget.spring,
      c.value,
      nextTarget,
      c.velocity,
    );
    c.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || _controller == null) {
      return widget.builder(context, widget.target, widget.child);
    }

    return AnimatedBuilder(
      animation: _controller!,
      child: widget.child,
      builder: (context, child) =>
          widget.builder(context, _controller!.value, child),
    );
  }
}
