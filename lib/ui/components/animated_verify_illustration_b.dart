import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Timing, amplitude, and color constants for [AnimatedVerifyIllustrationB].
abstract final class VerifyBAnimConstants {
  // SVG geometry from auth_backdrop.svg and verify_signal.svg.
  static const double backdropViewBoxW = 301.0;
  static const double backdropViewBoxH = 433.0;
  static const double backdropScale = 1.45;
  static const double satelliteHeightFactor = 0.82;

  // Colors read directly from auth_backdrop.svg.
  static const Color brandBlue = Color(0xFF073DD0);
  static const Color mutedBlueGrey = Color(0xFF8A9DC9);
  static const Color limeSparkle = Color(0xFFA4BC2D);

  // Staggered entrance (~700 ms base + 250 ms badge pop).
  static const Duration entranceDuration = Duration(milliseconds: 950);
  static const double entranceRisePx = 8.0;
  static const double entranceFadeWindow = 0.42; // ~400 ms fade/rise per layer.
  static const double staggerStep = 0.084; // ~80 ms per layer.

  // Ambient looping clock.
  static const Duration ambientLoopDuration = Duration(seconds: 60);

  // Satellite gentle float (5 s full round-trip, +/- 4 px Y, +/- 1.2 deg).
  static const double floatPeriodSeconds = 5.0;
  static const double floatAmplitudePx = 4.0;
  static const double floatMaxAngleRad = 1.2 * math.pi / 180.0;
  static const double badgePhaseLagSeconds = 0.4;

  // Orbit subtle opacity breathing (preferred over rotating a tilted ellipse
  // dash pattern so perspective alignment stays crisp).
  static const double orbitOpacityPeriodSeconds = 6.0;
  static const double orbitMinOpacity = 0.55;
  static const double orbitMaxOpacity = 0.90;

  // Sparkle twinkle loops.
  static const double blueSparklePeriodSeconds = 2.4;
  static const double limeSparklePeriodSeconds = 3.1;
  static const double sparkleMinOpacity = 0.45;
  static const double sparkleMaxOpacity = 1.00;
  static const double sparkleMinScale = 0.85;
  static const double sparkleMaxScale = 1.10;

  // Shooting stars (4.5 s cycle, 0.9 s active, left offset by 2.0 s).
  static const double streakCycleSeconds = 4.5;
  static const double streakActiveSeconds = 0.9;
  static const double streakLeftOffsetSeconds = 2.0;
  static const double streakRightOffsetSeconds = 0.0;
  static const double streakTravelPx = 28.0;

  // Success celebratory pulse (1.0 -> 1.12 -> 1.0 over 350 ms).
  static const Duration celebrateDuration = Duration(milliseconds: 350);
  static const double celebratePeakScale = 1.12;
}

/// Computes satellite vertical float offset (`[-4, +4]` px, 5 s cycle).
double verifyBSatelliteDriftY(double elapsedSeconds) {
  final phase =
      (elapsedSeconds / VerifyBAnimConstants.floatPeriodSeconds) * 2 * math.pi;
  return VerifyBAnimConstants.floatAmplitudePx * math.sin(phase);
}

/// Computes satellite rotation (`[-1.2°, +1.2°]` in radians, 5 s cycle).
double verifyBSatelliteRotationRad(double elapsedSeconds) {
  final phase =
      (elapsedSeconds / VerifyBAnimConstants.floatPeriodSeconds) * 2 * math.pi;
  return VerifyBAnimConstants.floatMaxAngleRad * math.sin(phase);
}

/// Computes check-badge vertical float offset lagging the satellite by `0.4 s`.
double verifyBCheckBadgeDriftY(double elapsedSeconds) {
  return verifyBSatelliteDriftY(
    elapsedSeconds - VerifyBAnimConstants.badgePhaseLagSeconds,
  );
}

/// Computes orbit opacity breathing (`0.55 <-> 0.90` over `6 s`).
double verifyBOrbitOpacity(double elapsedSeconds) {
  final s =
      0.5 +
      0.5 *
          math.sin(
            (elapsedSeconds / VerifyBAnimConstants.orbitOpacityPeriodSeconds) *
                2 *
                math.pi,
          );
  return VerifyBAnimConstants.orbitMinOpacity +
      (VerifyBAnimConstants.orbitMaxOpacity -
              VerifyBAnimConstants.orbitMinOpacity) *
          s;
}

/// Computes independent sparkle twinkle opacity (`0.45..1.0`) and scale (`0.85..1.1`).
({double opacity, double scale}) verifyBSparkleState(
  double elapsedSeconds,
  double periodSeconds,
  double phaseOffset,
) {
  final s =
      0.5 +
      0.5 *
          math.sin(
            ((elapsedSeconds / periodSeconds) + phaseOffset) * 2 * math.pi,
          );
  return (
    opacity:
        VerifyBAnimConstants.sparkleMinOpacity +
        (VerifyBAnimConstants.sparkleMaxOpacity -
                VerifyBAnimConstants.sparkleMinOpacity) *
            s,
    scale:
        VerifyBAnimConstants.sparkleMinScale +
        (VerifyBAnimConstants.sparkleMaxScale -
                VerifyBAnimConstants.sparkleMinScale) *
            s,
  );
}

/// Computes shooting-star progress (`0..1`) and opacity (`0` during idle).
({double progress, double opacity, bool isActive}) verifyBShootingStarState(
  double elapsedSeconds, {
  required double offsetSeconds,
}) {
  final t =
      (elapsedSeconds + offsetSeconds) %
      VerifyBAnimConstants.streakCycleSeconds;
  if (t < 0 || t > VerifyBAnimConstants.streakActiveSeconds) {
    return (progress: 0.0, opacity: 0.0, isActive: false);
  }
  final p = (t / VerifyBAnimConstants.streakActiveSeconds).clamp(0.0, 1.0);
  double opacity;
  if (p < 0.20) {
    opacity = Curves.easeOut.transform(p / 0.20);
  } else if (p < 0.70) {
    opacity = 1.0;
  } else {
    opacity = 1.0 - Curves.easeIn.transform((p - 0.70) / 0.30);
  }
  return (progress: p, opacity: opacity.clamp(0.0, 1.0), isActive: opacity > 0);
}

/// Computes celebratory pulse scale (`1.0 -> 1.12 -> 1.0`).
double verifyBCelebrateScale(double progress) {
  final p = progress.clamp(0.0, 1.0);
  final bump = math.sin(p * math.pi);
  return 1.0 + (VerifyBAnimConstants.celebratePeakScale - 1.0) * bump;
}

/// Subtle ambient animated illustration for the variant B OTP screen.
class AnimatedVerifyIllustrationB extends StatefulWidget {
  const AnimatedVerifyIllustrationB({
    super.key,
    this.height = 225,
    this.celebrate = false,
  });

  final double height;
  final bool celebrate;

  @override
  State<AnimatedVerifyIllustrationB> createState() =>
      _AnimatedVerifyIllustrationBState();
}

class _AnimatedVerifyIllustrationBState
    extends State<AnimatedVerifyIllustrationB>
    with TickerProviderStateMixin {
  AnimationController? _entranceController;
  AnimationController? _ambientController;
  AnimationController? _celebrateController;
  bool _disableAnimations = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_initialized || reduceMotion != _disableAnimations) {
      _disableAnimations = reduceMotion;
      _initialized = true;
      _configureControllers();
    }
  }

  void _configureControllers() {
    if (_disableAnimations) {
      _disposeControllers();
      return;
    }
    _entranceController ??= AnimationController(
      vsync: this,
      duration: VerifyBAnimConstants.entranceDuration,
    )..forward();
    _ambientController ??= AnimationController(
      vsync: this,
      duration: VerifyBAnimConstants.ambientLoopDuration,
    )..repeat();
    _celebrateController ??= AnimationController(
      vsync: this,
      duration: VerifyBAnimConstants.celebrateDuration,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedVerifyIllustrationB oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_disableAnimations && !oldWidget.celebrate && widget.celebrate) {
      _celebrateController?.forward(from: 0);
    }
  }

  void _disposeControllers() {
    _entranceController?.dispose();
    _entranceController = null;
    _ambientController?.dispose();
    _ambientController = null;
    _celebrateController?.dispose();
    _celebrateController = null;
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  double _layerEntrance(int index) {
    final c = _entranceController;
    if (c == null) return 1.0;
    final start = (index * VerifyBAnimConstants.staggerStep).clamp(0.0, 0.9);
    final end = (start + VerifyBAnimConstants.entranceFadeWindow).clamp(
      start + 0.05,
      1.0,
    );
    return Interval(start, end, curve: Curves.easeOutCubic).transform(c.value);
  }

  @override
  Widget build(BuildContext context) {
    final satelliteHeight =
        widget.height * VerifyBAnimConstants.satelliteHeightFactor;

    Widget buildComposition() {
      final elapsed =
          (_ambientController?.value ?? 0.0) *
          VerifyBAnimConstants.ambientLoopDuration.inSeconds;
      final isStatic = _disableAnimations;

      final bgE = isStatic ? 1.0 : _layerEntrance(0);
      final orbitE = isStatic ? 1.0 : _layerEntrance(1);
      final satE = isStatic ? 1.0 : _layerEntrance(2);
      final sparkleE = isStatic ? 1.0 : _layerEntrance(3);
      final badgeE = isStatic ? 1.0 : _layerEntrance(4);

      final badgePopScale = isStatic
          ? 1.0
          : 0.9 +
                0.1 *
                    const Interval(
                      0.73,
                      1.0,
                      curve: Curves.easeOutCubic,
                    ).transform(_entranceController?.value ?? 1.0);
      final celebrateProgress = _celebrateController?.value ?? 0.0;
      final celebrateScale = isStatic || celebrateProgress == 0.0
          ? 1.0
          : verifyBCelebrateScale(celebrateProgress);

      final satDriftY = isStatic ? 0.0 : verifyBSatelliteDriftY(elapsed);
      final satAngle = isStatic ? 0.0 : verifyBSatelliteRotationRad(elapsed);
      final badgeDriftY = isStatic ? 0.0 : verifyBCheckBadgeDriftY(elapsed);

      return SizedBox(
        width: double.infinity,
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Layer 0: Static grid + glow background.
            Positioned.fill(
              child: Opacity(
                opacity: bgE,
                child: Transform.translate(
                  offset: Offset(
                    0,
                    (1 - bgE) * VerifyBAnimConstants.entranceRisePx,
                  ),
                  child: Transform.scale(
                    scale: VerifyBAnimConstants.backdropScale,
                    child: SvgPicture.asset(
                      'assets/illustrations/login_hero_back.svg',
                    ),
                  ),
                ),
              ),
            ),
            // Layer 1 & 3: Orbit, sparkles, and occasional shooting stars.
            Positioned.fill(
              child: CustomPaint(
                painter: _VerifyBAmbientPainter(
                  elapsedSeconds: elapsed,
                  isStatic: isStatic,
                  orbitOpacityMultiplier: orbitE,
                  sparkleOpacityMultiplier: sparkleE,
                  celebrateBoost: isStatic
                      ? 0.0
                      : math.sin(celebrateProgress * math.pi),
                ),
              ),
            ),
            // Layer 2: Satellite gently drifting & tilting.
            Opacity(
              opacity: satE,
              child: Transform.translate(
                offset: Offset(
                  0,
                  satDriftY + (1 - satE) * VerifyBAnimConstants.entranceRisePx,
                ),
                child: Transform.rotate(
                  angle: satAngle,
                  child: SvgPicture.asset(
                    'assets/illustrations/verify_b_satellite.svg',
                    height: satelliteHeight,
                  ),
                ),
              ),
            ),
            // Layer 4: Check badge with slight phase lag, entrance pop & celebrate pulse.
            Opacity(
              opacity: badgeE,
              child: Transform.translate(
                offset: Offset(
                  0,
                  badgeDriftY +
                      (1 - badgeE) * VerifyBAnimConstants.entranceRisePx,
                ),
                child: Transform.scale(
                  scale: badgePopScale * celebrateScale,
                  child: SvgPicture.asset(
                    'assets/illustrations/verify_b_check_badge.svg',
                    height: satelliteHeight,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final merged = _disableAnimations
        ? null
        : Listenable.merge([
            _entranceController,
            _ambientController,
            _celebrateController,
          ]);

    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: merged == null
              ? buildComposition()
              : AnimatedBuilder(
                  animation: merged,
                  builder: (context, _) => buildComposition(),
                ),
        ),
      ),
    );
  }
}

class _VerifyBAmbientPainter extends CustomPainter {
  _VerifyBAmbientPainter({
    required this.elapsedSeconds,
    required this.isStatic,
    required this.orbitOpacityMultiplier,
    required this.sparkleOpacityMultiplier,
    required this.celebrateBoost,
  });

  final double elapsedSeconds;
  final bool isStatic;
  final double orbitOpacityMultiplier;
  final double sparkleOpacityMultiplier;
  final double celebrateBoost;

  static final Path _dashedOrbit = _createDashedOrbit();
  static final Path _starPath = _createStarPath();

  static Path _createDashedOrbit() {
    const cx = 106.0;
    const cy = 225.0;
    const rx = 123.0;
    const ry = 36.0;
    const tiltRad = -0.24;
    final raw = Path()
      ..addOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
      );
    final matrix = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..rotateZ(tiltRad);
    final ellipse = raw.transform(matrix.storage);
    final dashed = Path();
    for (final metric in ellipse.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        dashed.addPath(
          metric.extractPath(d, math.min(d + 4.6, metric.length)),
          Offset.zero,
        );
        d += 9.2;
      }
    }
    return dashed;
  }

  static Path _createStarPath() {
    return Path()
      ..moveTo(0, -1)
      ..lineTo(0.2857, -0.2857)
      ..lineTo(1, 0)
      ..lineTo(0.2857, 0.2857)
      ..lineTo(0, 1)
      ..lineTo(-0.2857, 0.2857)
      ..lineTo(-1, 0)
      ..lineTo(-0.2857, -0.2857)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final containScale = math.min(
      size.width / VerifyBAnimConstants.backdropViewBoxW,
      size.height / VerifyBAnimConstants.backdropViewBoxH,
    );
    final totalScale = containScale * VerifyBAnimConstants.backdropScale;
    final originX =
        (size.width - VerifyBAnimConstants.backdropViewBoxW * totalScale) / 2.0;
    final originY =
        (size.height - VerifyBAnimConstants.backdropViewBoxH * totalScale) /
        2.0;

    canvas.save();
    canvas.translate(originX, originY);
    canvas.scale(totalScale);

    // 1. Orbit ellipse with subtle opacity breathing.
    final orbitAlpha = isStatic
        ? 1.0
        : verifyBOrbitOpacity(elapsedSeconds) * orbitOpacityMultiplier;
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = VerifyBAnimConstants.mutedBlueGrey.withValues(
        alpha: orbitAlpha,
      );
    canvas.drawPath(_dashedOrbit, orbitPaint);

    // 2. Twinkling sparkles (blue 2.4 s, lime 3.1 s).
    final blueState = isStatic
        ? (opacity: 0.80, scale: 1.0)
        : verifyBSparkleState(
            elapsedSeconds,
            VerifyBAnimConstants.blueSparklePeriodSeconds,
            0.0,
          );
    final limeState = isStatic
        ? (opacity: 0.78, scale: 1.0)
        : verifyBSparkleState(
            elapsedSeconds,
            VerifyBAnimConstants.limeSparklePeriodSeconds,
            0.37,
          );

    _drawSparkle(
      canvas,
      const Offset(17, 223),
      7.0 * blueState.scale,
      VerifyBAnimConstants.brandBlue.withValues(
        alpha: (blueState.opacity * sparkleOpacityMultiplier).clamp(0.0, 1.0),
      ),
    );
    _drawSparkle(
      canvas,
      const Offset(205, 257),
      7.0 * (limeState.scale + 0.12 * celebrateBoost),
      VerifyBAnimConstants.limeSparkle.withValues(
        alpha:
            ((limeState.opacity + 0.25 * celebrateBoost) *
                    sparkleOpacityMultiplier)
                .clamp(0.0, 1.0),
      ),
    );

    // 3. Occasional shooting stars (hidden in static rest / idle).
    if (!isStatic) {
      _drawShootingStar(
        canvas,
        start: const Offset(-34, 155),
        end: const Offset(5, 135),
        color: VerifyBAnimConstants.brandBlue,
        offsetSeconds: VerifyBAnimConstants.streakLeftOffsetSeconds,
      );
      _drawShootingStar(
        canvas,
        start: const Offset(208, 146),
        end: const Offset(251, 121),
        color: VerifyBAnimConstants.mutedBlueGrey,
        offsetSeconds: VerifyBAnimConstants.streakRightOffsetSeconds,
      );
    }

    canvas.restore();
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = color;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius);
    canvas.drawPath(_starPath, paint);
    canvas.restore();
  }

  void _drawShootingStar(
    Canvas canvas, {
    required Offset start,
    required Offset end,
    required Color color,
    required double offsetSeconds,
  }) {
    final state = verifyBShootingStarState(
      elapsedSeconds,
      offsetSeconds: offsetSeconds,
    );
    if (!state.isActive) return;

    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final dir = Offset(dx / len, dy / len);
    final travel = dir * (VerifyBAnimConstants.streakTravelPx * state.progress);
    final head = start + travel;
    final tail = head - dir * math.min(len, 26.0);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: state.opacity),
        ],
      ).createShader(Rect.fromPoints(tail, head));
    canvas.drawLine(tail, head, linePaint);

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: state.opacity);
    canvas.drawCircle(head, 1.8, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _VerifyBAmbientPainter oldDelegate) {
    return oldDelegate.elapsedSeconds != elapsedSeconds ||
        oldDelegate.isStatic != isStatic ||
        oldDelegate.orbitOpacityMultiplier != orbitOpacityMultiplier ||
        oldDelegate.sparkleOpacityMultiplier != sparkleOpacityMultiplier ||
        oldDelegate.celebrateBoost != celebrateBoost;
  }
}
