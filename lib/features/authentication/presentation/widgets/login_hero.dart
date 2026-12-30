import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'login_hero_motion.dart';

/// Animated hero illustration for the Login screen (`01 · Get Started`).
///
/// Architecture:
/// 1) Static back layer (`login_hero_back.svg`: glow + grid) in a [RepaintBoundary].
/// 2) Dynamic layer (ONE [CustomPaint] driven by `super(repaint: controller)`)
///    in a [RepaintBoundary]. Zero allocations in `paint()`, no `saveLayer`.
/// 3) Static front layer (`get_started.svg`: boy only) in a [RepaintBoundary].
class LoginHero extends StatefulWidget {
  const LoginHero({super.key, this.height = 270, this.freezeAtSeconds});

  final double height;

  /// Optional deterministic timestamp for tests and golden snapshots.
  /// When set, the controller is not started and the exact pose is rendered.
  final double? freezeAtSeconds;

  @override
  State<LoginHero> createState() => _LoginHeroState();
}

class _LoginHeroState extends State<LoginHero>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  DateTime? _firstFrameTime;
  bool _isPausedForLifecycle = false;
  bool _isPausedForKeyboard = false;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: LoginHeroMotion.loopDurationSeconds.round()),
    );
    if (widget.freezeAtSeconds == null) {
      _firstFrameTime = DateTime.now();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    _updateKeyboardPause();
    _syncTickerState();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) return;
    _updateKeyboardPause();
    _syncTickerState();
  }

  void _updateKeyboardPause() {
    final mediaInset = MediaQuery.viewInsetsOf(context).bottom;
    final viewInset = View.of(context).viewInsets.bottom;
    _isPausedForKeyboard = mediaInset > 0 || viewInset > 0;
  }

  @override
  void didUpdateWidget(covariant LoginHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.freezeAtSeconds != widget.freezeAtSeconds) {
      _syncTickerState();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isPausedForLifecycle =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden;
    _syncTickerState();
  }

  void _syncTickerState() {
    final shouldRun =
        widget.freezeAtSeconds == null &&
        !_disableAnimations &&
        !_isPausedForLifecycle &&
        !_isPausedForKeyboard;

    if (shouldRun) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStaticRest = widget.freezeAtSeconds == null && _disableAnimations;

    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Layer 1: Static back (glow + grid).
            Positioned.fill(
              child: RepaintBoundary(
                key: const ValueKey('login-hero-back-boundary'),
                child: Transform.scale(
                  scale: LoginHeroMotion.backdropScale,
                  child: SvgPicture.asset(
                    'assets/illustrations/login_hero_back.svg',
                  ),
                ),
              ),
            ),
            // Layer 2: Dynamic backdrop elements (orbit, comets, sparkles).
            Positioned.fill(
              child: RepaintBoundary(
                key: const ValueKey('login-hero-dynamic-boundary'),
                child: CustomPaint(
                  painter: _LoginHeroBackdropPainter(
                    repaint: widget.freezeAtSeconds == null
                        ? _controller
                        : null,
                    controller: _controller,
                    freezeAtSeconds: widget.freezeAtSeconds,
                    isStaticRest: isStaticRest,
                    firstFrameTime: _firstFrameTime,
                  ),
                ),
              ),
            ),
            // Layer 3: Static front (boy only).
            RepaintBoundary(
              key: const ValueKey('login-hero-front-boundary'),
              child: SvgPicture.asset(
                'assets/illustrations/get_started.svg',
                height: widget.height * LoginHeroMotion.boyHeightFactor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// All Paths, Paints, Shaders, and PathMetrics are created ONCE in this
/// painter's constructor. [paint] performs zero heap allocations.
class _LoginHeroBackdropPainter extends CustomPainter {
  _LoginHeroBackdropPainter({
    required super.repaint,
    required this.controller,
    required this.freezeAtSeconds,
    required this.isStaticRest,
    required this.firstFrameTime,
  }) {
    // Cached orbit ellipse matching auth_backdrop.svg geometry.
    _orbitPath = _buildOrbitPath();
    _orbitMetric = _orbitPath.computeMetrics().first;
    _orbitTotalLength = _orbitMetric.length;
    _dashedOrbitPath = _buildDashedPath(_orbitPath);

    // Cached unit 4-point sparkle star (matches auth_backdrop.svg ratio 2:7).
    _starPath = Path()
      ..moveTo(0, -1)
      ..lineTo(0.2857, -0.2857)
      ..lineTo(1, 0)
      ..lineTo(0.2857, 0.2857)
      ..lineTo(0, 1)
      ..lineTo(-0.2857, 0.2857)
      ..lineTo(-1, 0)
      ..lineTo(-0.2857, -0.2857)
      ..close();

    // Cached comet linear gradient shaders in local coordinates (head at 0,0,
    // tail extending along negative X to -length).
    _cometTailPaints = [
      for (final comet in LoginHeroMotion.comets)
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              LoginHeroMotion.brandBlue,
              LoginHeroMotion.brandBlue.withValues(alpha: 0.03),
            ],
          ).createShader(Rect.fromLTWH(-comet.length, -1, comet.length, 2)),
    ];
  }

  final AnimationController controller;
  final double? freezeAtSeconds;
  final bool isStaticRest;
  final DateTime? firstFrameTime;

  late final Path _orbitPath;
  late final Path _dashedOrbitPath;
  late final PathMetric _orbitMetric;
  late final double _orbitTotalLength;
  late final Path _starPath;
  late final List<Paint> _cometTailPaints;

  // Reused Paints — zero allocations inside paint().
  final Paint _orbitPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = LoginHeroMotion.orbitStrokeWidth
    ..strokeCap = StrokeCap.round
    ..color = LoginHeroMotion.orbitStrokeColor;

  final Paint _dotPaint = Paint()..style = PaintingStyle.fill;
  final Paint _sparklePaint = Paint()..style = PaintingStyle.fill;

  /// Smooth closed ellipse approximating the dashed path from auth_backdrop.svg.
  static Path _buildOrbitPath() {
    const cx = 106.0;
    const cy = 225.0;
    const rx = 123.0;
    const ry = 36.0;
    const tiltRad = -0.24; // ~ -13.7 deg, matches SVG dashed ellipse.
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    final raw = Path()..addOval(rect);
    final matrix = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..rotateZ(tiltRad);
    return raw.transform(matrix.storage);
  }

  static Path _buildDashedPath(Path source) {
    final dashed = Path();
    const dash = 4.6;
    const gap = 4.6;
    for (final metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        dashed.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += dash + gap;
      }
    }
    return dashed;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t =
        freezeAtSeconds ??
        (isStaticRest
            ? 0.0
            : controller.value * LoginHeroMotion.loopDurationSeconds);

    // Entry fade (0..1 over 600ms after first frame; 1.0 when frozen/rest).
    final globalAlpha =
        (freezeAtSeconds != null || isStaticRest || firstFrameTime == null)
        ? 1.0
        : entryFadeAlpha(
            DateTime.now().difference(firstFrameTime!).inMicroseconds /
                1000000.0,
          );

    // Match Transform.scale(scale: 1.45, child: BoxFit.contain) of login_hero_back.svg.
    final containScale = math.min(
      size.width / LoginHeroMotion.viewBoxWidth,
      size.height / LoginHeroMotion.viewBoxHeight,
    );
    final totalScale = containScale * LoginHeroMotion.backdropScale;
    final drawW = LoginHeroMotion.viewBoxWidth * totalScale;
    final drawH = LoginHeroMotion.viewBoxHeight * totalScale;
    final originX = (size.width - drawW) / 2.0;
    final originY = (size.height - drawH) / 2.0;

    canvas.save();
    canvas.translate(originX, originY);
    canvas.scale(totalScale);

    // 1. Static dashed orbit path (cached).
    _orbitPaint.color = LoginHeroMotion.orbitStrokeColor.withValues(
      alpha: globalAlpha,
    );
    canvas.drawPath(_dashedOrbitPath, _orbitPaint);

    // 2. Orbit dot + 6-segment fading tail (hidden in static rest state).
    if (!isStaticRest) {
      final baseDist = orbitDistanceAt(t, _orbitTotalLength);
      for (var i = LoginHeroMotion.orbitTailSegments; i >= 1; i--) {
        var tailDist =
            baseDist -
            i * LoginHeroMotion.orbitTailStepFraction * _orbitTotalLength;
        while (tailDist < 0) {
          tailDist += _orbitTotalLength;
        }
        final tangent = _orbitMetric.getTangentForOffset(tailDist);
        if (tangent == null) continue;
        final frac = 1.0 - i / (LoginHeroMotion.orbitTailSegments + 1);
        _dotPaint.color = LoginHeroMotion.brandBlue.withValues(
          alpha: LoginHeroMotion.orbitTailMaxAlpha * frac * globalAlpha,
        );
        canvas.drawCircle(
          tangent.position,
          LoginHeroMotion.orbitDotRadius * (0.55 + 0.35 * frac),
          _dotPaint,
        );
      }
      final headTangent = _orbitMetric.getTangentForOffset(baseDist);
      if (headTangent != null) {
        _dotPaint.color = LoginHeroMotion.brandBlue.withValues(
          alpha: globalAlpha,
        );
        canvas.drawCircle(
          headTangent.position,
          LoginHeroMotion.orbitDotRadius,
          _dotPaint,
        );
      }
    }

    // 3. Comets (rest pose when static rest; one at a time when animating).
    for (var i = 0; i < LoginHeroMotion.comets.length; i++) {
      final comet = LoginHeroMotion.comets[i];
      if (isStaticRest) {
        _drawComet(
          canvas,
          comet,
          i,
          comet.restDot,
          comet.baseOpacity * globalAlpha,
          drawDot: comet.hasRestDot,
        );
      } else {
        final pose = cometPose(comet, t);
        if (!pose.isActive) continue;
        _drawComet(
          canvas,
          comet,
          i,
          pose.head,
          pose.alpha * globalAlpha,
          drawDot: true,
        );
      }
    }

    // 4. Twinkling & floating sparkles (existing 2 + 5 DERIVED tiny dots).
    for (final sparkle in LoginHeroMotion.sparkles) {
      final center = sparkle.isFractionOfBox
          ? Offset(
              (sparkle.center.dx * size.width - originX) / totalScale,
              (sparkle.center.dy * size.height - originY) / totalScale,
            )
          : sparkle.center;

      if (isStaticRest) {
        if (sparkle.isFractionOfBox) continue;
        _sparklePaint.color = sparkle.color.withValues(
          alpha: sparkle.baseOpacity * globalAlpha,
        );
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.scale(sparkle.radius);
        canvas.drawPath(_starPath, _sparklePaint);
        canvas.restore();
      } else {
        final tw = twinkleState(
          t,
          sparkle.twinklePeriodSeconds,
          sparkle.twinklePhase,
        );
        final drift = floatOffset(
          t,
          phaseX: sparkle.floatPhaseX,
          phaseY: sparkle.floatPhaseY,
        );
        _sparklePaint.color = sparkle.color.withValues(
          alpha: (sparkle.baseOpacity * tw.opacity * globalAlpha).clamp(
            0.0,
            1.0,
          ),
        );
        canvas.save();
        canvas.translate(center.dx + drift.dx, center.dy + drift.dy);
        canvas.scale(sparkle.radius * tw.scale);
        canvas.drawPath(_starPath, _sparklePaint);
        canvas.restore();
      }
    }

    canvas.restore();
  }

  void _drawComet(
    Canvas canvas,
    CometSpec spec,
    int index,
    Offset head,
    double alpha, {
    required bool drawDot,
  }) {
    final dir = spec.direction;
    final angle = math.atan2(dir.dy, dir.dx);
    final tailPaint = _cometTailPaints[index]
      ..color = LoginHeroMotion.brandBlue.withValues(alpha: alpha);

    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(angle);
    canvas.drawLine(Offset(-spec.length, 0), Offset.zero, tailPaint);
    canvas.restore();

    if (drawDot) {
      _dotPaint.color = LoginHeroMotion.brandBlue.withValues(alpha: alpha);
      canvas.drawCircle(head, spec.dotRadius, _dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LoginHeroBackdropPainter oldDelegate) {
    return oldDelegate.freezeAtSeconds != freezeAtSeconds ||
        oldDelegate.isStaticRest != isStaticRest;
  }
}
