import 'package:material_ui/material_ui.dart';

/// Expanding paint-level ring pulse from the tap point (`450 ms`, low opacity).
/// Zero layout shift; composes cleanly with any child button via [Listener].
class AppRipplePulse extends StatefulWidget {
  const AppRipplePulse({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.maxOpacity = 0.28,
    this.duration = const Duration(milliseconds: 450),
  });

  final Widget child;
  final Color color;
  final double maxOpacity;
  final Duration duration;

  @override
  State<AppRipplePulse> createState() => _AppRipplePulseState();
}

class _AppRipplePulseState extends State<AppRipplePulse>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Offset _origin = Offset.zero;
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
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || _controller == null) return widget.child;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        _origin = e.localPosition;
        _controller?.forward(from: 0);
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RipplePulsePainter(
                  animation: _controller!,
                  origin: () => _origin,
                  color: widget.color,
                  maxOpacity: widget.maxOpacity,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RipplePulsePainter extends CustomPainter {
  _RipplePulsePainter({
    required this.animation,
    required this.origin,
    required this.color,
    required this.maxOpacity,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Offset Function() origin;
  final Color color;
  final double maxOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final p = animation.value;
    if (p <= 0.0 || p >= 1.0) return;
    final radius = size.longestSide * 0.75 * Curves.easeOutCubic.transform(p);
    final alpha = maxOpacity * (1.0 - p);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = color.withValues(alpha: alpha);
    canvas.drawCircle(origin(), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RipplePulsePainter oldDelegate) => false;
}
