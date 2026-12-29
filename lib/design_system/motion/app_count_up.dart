import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Animates an integer display value (e.g. percentages) from `0` (or previous
/// value) to [value] over [AppMotion.slow].
///
/// Reserves the final formatted text's exact width via an invisible sizer in a
/// [Stack] so layout width never jitters, and exposes **only the final string**
/// to [Semantics].
class AppCountUp extends StatefulWidget {
  const AppCountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = AppMotion.slow,
    this.curve = AppMotion.standard,
  });

  final int value;
  final String Function(int current) format;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;

  @override
  State<AppCountUp> createState() => _AppCountUpState();
}

class _AppCountUpState extends State<AppCountUp>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  int _fromValue = 0;
  bool _initialized = false;
  bool _reduceMotion = false;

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
  void didUpdateWidget(covariant AppCountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _fromValue = oldWidget.value;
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
    final finalText = widget.format(widget.value);
    if (_reduceMotion || _controller == null) {
      return Text(finalText, style: widget.style);
    }

    return Semantics(
      label: finalText,
      excludeSemantics: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Reserve the exact final rendered width to prevent horizontal jitter.
          Opacity(opacity: 0, child: Text(finalText, style: widget.style)),
          AnimatedBuilder(
            animation: _controller!,
            builder: (context, _) {
              final t = widget.curve.transform(_controller!.value);
              final current = (_fromValue + (widget.value - _fromValue) * t)
                  .round();
              return Text(widget.format(current), style: widget.style);
            },
          ),
        ],
      ),
    );
  }
}
