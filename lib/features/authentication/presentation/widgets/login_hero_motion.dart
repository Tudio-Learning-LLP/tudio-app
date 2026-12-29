import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Immutable specification for a comet (shooting star) in SVG viewBox units.
class CometSpec {
  const CometSpec({
    required this.id,
    required this.restDot,
    required this.restTailEnd,
    required this.dotRadius,
    required this.baseOpacity,
    required this.windowStartSeconds,
    required this.windowEndSeconds,
    this.hasRestDot = true,
  });

  final String id;
  final Offset restDot;
  final Offset restTailEnd;
  final double dotRadius;
  final double baseOpacity;
  final double windowStartSeconds;
  final double windowEndSeconds;
  final bool hasRestDot;

  double get length {
    final dx = restDot.dx - restTailEnd.dx;
    final dy = restDot.dy - restTailEnd.dy;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Unit direction vector from the tail end toward the head (lower-left).
  Offset get direction {
    final len = length;
    if (len == 0) return Offset.zero;
    return Offset(
      (restDot.dx - restTailEnd.dx) / len,
      (restDot.dy - restTailEnd.dy) / len,
    );
  }
}

/// Immutable specification for a twinkling & floating sparkle.
class SparkleSpec {
  const SparkleSpec({
    required this.center,
    required this.radius,
    required this.baseOpacity,
    required this.color,
    required this.twinklePeriodSeconds,
    required this.twinklePhase,
    required this.floatPhaseX,
    required this.floatPhaseY,
    this.isFractionOfBox = false,
  });

  final Offset center;
  final double radius;
  final double baseOpacity;
  final Color color;
  final double twinklePeriodSeconds;
  final double twinklePhase;
  final double floatPhaseX;
  final double floatPhaseY;

  /// When true, [center] is normalized `(0..1, 0..1)` of the illustration box
  /// rather than `auth_backdrop.svg` viewBox coordinates.
  final bool isFractionOfBox;
}

/// All timing, geometry, amplitude, and color constants for the animated
/// login hero illustration (`auth_backdrop.svg` viewBox `301x433`).
///
/// Every period divides [loopDurationSeconds] (`60 s`) so the loop is seamless.
abstract final class LoginHeroMotion {
  static const double viewBoxWidth = 301.0;
  static const double viewBoxHeight = 433.0;
  static const double backdropScale = 1.45;
  static const double boyHeightFactor = 0.82;

  static const double loopDurationSeconds = 60.0;
  static const double entryFadeSeconds = 0.6;

  // Colors read directly from auth_backdrop.svg.
  static const Color brandBlue = Color(0xFF073DD0);
  static const Color limeSparkleColor = Color(0xFFA4BC2D);
  static const Color orbitStrokeColor = Color(0xFF8A9DC9);
  static const double orbitStrokeWidth = 0.8;

  // Float amplitudes in SVG viewBox units.
  static const double floatAmpX = 1.5;
  static const double floatAmpY = 2.2;
  static const double floatPeriodX = 10.0;
  static const double floatPeriodY = 7.5;

  // Orbit dot.
  static const double orbitPeriodSeconds = 15.0;
  static const double orbitDotRadius = 2.0;
  static const int orbitTailSegments = 6;
  static const double orbitTailMaxAlpha = 0.5;
  // DERIVED: fraction of the full ellipse occupied by each tail segment.
  static const double orbitTailStepFraction = 0.014;

  // Comet cycle (6 s divides 60 s).
  static const double cometCycleSeconds = 6.0;
  static const List<CometSpec> comets = [
    CometSpec(
      id: 'A',
      restDot: Offset(-34, 155),
      restTailEnd: Offset(5, 135),
      dotRadius: 1.8,
      baseOpacity: 1.0,
      windowStartSeconds: 0.4,
      windowEndSeconds: 1.6,
      hasRestDot: false,
    ),
    CometSpec(
      id: 'C',
      restDot: Offset(183, 182),
      restTailEnd: Offset(209, 167),
      dotRadius: 1.5,
      // DERIVED: fainter than primary comet B per spec.
      baseOpacity: 0.65,
      windowStartSeconds: 2.2,
      windowEndSeconds: 3.4,
    ),
    CometSpec(
      id: 'B',
      restDot: Offset(208, 146),
      restTailEnd: Offset(251, 121),
      dotRadius: 2.0,
      // DERIVED: slightly fainter than comet A per spec.
      baseOpacity: 0.85,
      windowStartSeconds: 3.8,
      windowEndSeconds: 5.0,
    ),
  ];

  // Existing SVG sparkles + 5 DERIVED tiny sparkles in empty background corners.
  static const List<SparkleSpec> sparkles = [
    // Blue sparkle from auth_backdrop.svg centered at (17, 223).
    SparkleSpec(
      center: Offset(17, 223),
      radius: 7.0,
      baseOpacity: 0.80,
      color: brandBlue,
      twinklePeriodSeconds: 4.0,
      twinklePhase: 0.0,
      floatPhaseX: 0.0,
      floatPhaseY: 0.2,
    ),
    // Lime sparkle from auth_backdrop.svg centered at (205, 257).
    SparkleSpec(
      center: Offset(205, 257),
      radius: 7.0,
      baseOpacity: 0.78,
      color: limeSparkleColor,
      twinklePeriodSeconds: 5.0,
      twinklePhase: 0.35,
      floatPhaseX: 0.45,
      floatPhaseY: 0.1,
    ),
    // DERIVED tiny stars positioned as fractions of the illustration box
    // outside the boy's silhouette bounding box.
    SparkleSpec(
      center: Offset(0.10, 0.30),
      radius: 3.2,
      baseOpacity: 0.60,
      color: brandBlue,
      twinklePeriodSeconds: 3.0,
      twinklePhase: 0.12,
      floatPhaseX: 0.22,
      floatPhaseY: 0.65,
      isFractionOfBox: true,
    ),
    SparkleSpec(
      center: Offset(0.22, 0.11),
      radius: 2.6,
      baseOpacity: 0.50,
      color: limeSparkleColor,
      twinklePeriodSeconds: 6.0,
      twinklePhase: 0.48,
      floatPhaseX: 0.71,
      floatPhaseY: 0.33,
      isFractionOfBox: true,
    ),
    SparkleSpec(
      center: Offset(0.62, 0.07),
      radius: 2.8,
      baseOpacity: 0.55,
      color: brandBlue,
      twinklePeriodSeconds: 4.0,
      twinklePhase: 0.77,
      floatPhaseX: 0.14,
      floatPhaseY: 0.88,
      isFractionOfBox: true,
    ),
    SparkleSpec(
      center: Offset(0.92, 0.58),
      radius: 3.4,
      baseOpacity: 0.50,
      color: limeSparkleColor,
      twinklePeriodSeconds: 10.0,
      twinklePhase: 0.61,
      floatPhaseX: 0.56,
      floatPhaseY: 0.41,
      isFractionOfBox: true,
    ),
    SparkleSpec(
      center: Offset(0.07, 0.58),
      radius: 2.4,
      baseOpacity: 0.60,
      color: brandBlue,
      twinklePeriodSeconds: 3.0,
      twinklePhase: 0.85,
      floatPhaseX: 0.89,
      floatPhaseY: 0.17,
      isFractionOfBox: true,
    ),
  ];
}

/// Computes twinkling scale (`[0.78, 1.0]`) and opacity multiplier (`[0.55, 1.0]`).
({double scale, double opacity}) twinkleState(
  double tSeconds,
  double periodSeconds,
  double phase,
) {
  final s =
      0.5 + 0.5 * math.sin(2 * math.pi * (tSeconds / periodSeconds + phase));
  return (scale: 0.78 + 0.22 * s, opacity: 0.55 + 0.45 * s);
}

/// Computes gentle floating drift offset in SVG viewBox units.
Offset floatOffset(
  double tSeconds, {
  double periodX = LoginHeroMotion.floatPeriodX,
  double periodY = LoginHeroMotion.floatPeriodY,
  required double phaseX,
  required double phaseY,
  double ampX = LoginHeroMotion.floatAmpX,
  double ampY = LoginHeroMotion.floatAmpY,
}) {
  return Offset(
    ampX * math.sin(2 * math.pi * (tSeconds / periodX + phaseX)),
    ampY * math.sin(2 * math.pi * (tSeconds / periodY + phaseY)),
  );
}

double easeInOutSine(double p) {
  final clamped = p.clamp(0.0, 1.0);
  return -(math.cos(math.pi * clamped) - 1.0) / 2.0;
}

double smoothstep(double edge0, double edge1, double x) {
  final t = ((x - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
  return t * t * (3.0 - 2.0 * t);
}

/// Computes the orbit distance along the closed ellipse path at time [tSeconds].
double orbitDistanceAt(
  double tSeconds,
  double totalLength, {
  double periodSeconds = LoginHeroMotion.orbitPeriodSeconds,
}) {
  if (totalLength <= 0) return 0;
  final fraction = (tSeconds / periodSeconds) % 1.0;
  return fraction * totalLength;
}

/// Computes comet head position and opacity for a given [tSeconds] inside the
/// shared 6-second cycle.
({Offset head, double alpha, bool isActive}) cometPose(
  CometSpec spec,
  double tSeconds,
) {
  final cycleT = tSeconds % LoginHeroMotion.cometCycleSeconds;
  if (cycleT < spec.windowStartSeconds || cycleT > spec.windowEndSeconds) {
    return (head: spec.restDot, alpha: 0.0, isActive: false);
  }
  final duration = spec.windowEndSeconds - spec.windowStartSeconds;
  final p = ((cycleT - spec.windowStartSeconds) / duration).clamp(0.0, 1.0);
  final eased = easeInOutSine(p);
  final d = spec.direction;
  final len = spec.length;
  final start = spec.restDot - d * (1.4 * len);
  final end = spec.restDot + d * (0.6 * len);
  final head = Offset.lerp(start, end, eased)!;
  final envelope = smoothstep(0.0, 0.18, p) * (1.0 - smoothstep(0.55, 1.0, p));
  final alpha = (envelope * spec.baseOpacity).clamp(0.0, 1.0);
  return (head: head, alpha: alpha, isActive: alpha > 0.0);
}

/// Returns IDs of all comets active at [tSeconds].
List<String> activeCometIdsAt(double tSeconds) {
  final ids = <String>[];
  for (final comet in LoginHeroMotion.comets) {
    if (cometPose(comet, tSeconds).isActive) {
      ids.add(comet.id);
    }
  }
  return ids;
}

/// Global entry fade multiplier (`0..1` over `600 ms`).
double entryFadeAlpha(double elapsedSeconds) {
  return (elapsedSeconds / LoginHeroMotion.entryFadeSeconds).clamp(0.0, 1.0);
}
