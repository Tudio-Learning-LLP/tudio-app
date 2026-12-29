import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// All timing, amplitude, angle, and geometry constants for
/// [AnimatedHomeHeroCharacter] (`home_resume.svg` viewBox `123x140`).
abstract final class HomeHeroCharConstants {
  static const double viewBoxW = 123.0;
  static const double viewBoxH = 140.0;

  // Breathing loop (3.2 s full cycle).
  static const double breathPeriodSeconds = 3.2;
  static const double breathBodyMaxY = 2.0;
  static const double breathHeadMaxY = 3.0;
  static const double breathHeadMaxAngleRad = 0.8 * math.pi / 180.0;
  static const double breathHeadPhaseLagSeconds = 0.25;

  // Groove loop: 4.2 s active + 6.0 s rest = 10.2 s cycle (~96 bpm = 0.625 s/beat).
  static const double grooveActiveSeconds = 4.2;
  static const double grooveRestSeconds = 6.0;
  static const double grooveCycleSeconds =
      grooveActiveSeconds + grooveRestSeconds;
  static const double grooveFadeSeconds = 0.4;
  static const double beatPeriodSeconds = 60.0 / 96.0;
  static const double grooveHeadMaxY = 4.0;
  static const double grooveHeadMaxAngleRad = 2.5 * math.pi / 180.0;
  static const double grooveBodyMaxY = 1.5;
  static const double grooveHandMaxAngleRad = 3.0 * math.pi / 180.0;
  static const double grooveHandMaxY = 2.0;

  // Star twinkle (2.6 s loop).
  static const double starPeriodSeconds = 2.6;
  static const double starMinOpacity = 0.50;
  static const double starMaxOpacity = 1.00;
  static const double starMinScale = 0.85;
  static const double starMaxScale = 1.12;
  static const double starMaxAngleRad = 12.0 * math.pi / 180.0;

  // Orbit sway (+/- 3 deg over 8 s — chosen over 360 deg rotation so the open
  // arc stays harmoniously framed behind the boy's shoulders).
  static const double orbitSwayPeriodSeconds = 8.0;
  static const double orbitMaxAngleRad = 3.0 * math.pi / 180.0;

  // Blink scheduler (deterministic seed 42 for repeatable tests).
  static const int blinkSeed = 42;
  static const int blinkMinDelayMs = 3000;
  static const int blinkMaxDelayMs = 6000;
  static const int blinkCloseMs = 110;
  static const int doubleBlinkCloseMs = 90;
  static const int doubleBlinkGapMs = 120;
  static const double doubleBlinkProbability = 0.18;

  // One-shot tap reaction (700 ms).
  static const Duration tapReactionDuration = Duration(milliseconds: 700);
  static const double tapHeadAngleRad = -4.0 * math.pi / 180.0;
  static const double tapHeadLiftY = -3.0;
  static const double tapEyesScale = 1.06;

  // Ambient controller duration (60 s seamless-enough reference clock).
  static const Duration loopDuration = Duration(seconds: 60);

  // Pivot alignments normalized to the 123x140 viewBox.
  static const Alignment neckPivot = Alignment(0.06, -0.10);
  static const Alignment starPivot = Alignment(-0.72, -0.38);
  static const Alignment handPivot = Alignment(0.55, 0.05);
}

/// Breathing vertical offset for the torso (`0..2 px`).
double homeHeroBreathBodyY(double elapsedSeconds) {
  final s =
      0.5 -
      0.5 *
          math.cos(
            (elapsedSeconds / HomeHeroCharConstants.breathPeriodSeconds) *
                2 *
                math.pi,
          );
  return HomeHeroCharConstants.breathBodyMaxY * s;
}

/// Breathing offset and rotation for the head group, lagged `0.25 s` behind torso.
({double y, double angleRad}) homeHeroBreathHeadState(double elapsedSeconds) {
  final t = elapsedSeconds - HomeHeroCharConstants.breathHeadPhaseLagSeconds;
  final phase = (t / HomeHeroCharConstants.breathPeriodSeconds) * 2 * math.pi;
  final s = 0.5 - 0.5 * math.cos(phase);
  return (
    y: HomeHeroCharConstants.breathHeadMaxY * s,
    angleRad: HomeHeroCharConstants.breathHeadMaxAngleRad * math.sin(phase),
  );
}

/// Smooth `0..1` envelope for the 96 bpm groove cycle (`4.2 s` active, `6 s` rest).
double homeHeroGrooveEnvelope(double elapsedSeconds) {
  final t = elapsedSeconds % HomeHeroCharConstants.grooveCycleSeconds;
  if (t >= HomeHeroCharConstants.grooveActiveSeconds) return 0.0;
  if (t < HomeHeroCharConstants.grooveFadeSeconds) {
    return Curves.easeInOut.transform(
      t / HomeHeroCharConstants.grooveFadeSeconds,
    );
  }
  const fadeOutStart =
      HomeHeroCharConstants.grooveActiveSeconds -
      HomeHeroCharConstants.grooveFadeSeconds;
  if (t > fadeOutStart) {
    return 1.0 -
        Curves.easeInOut.transform(
          (t - fadeOutStart) / HomeHeroCharConstants.grooveFadeSeconds,
        );
  }
  return 1.0;
}

/// Head nod offset/angle during the active groove phase.
({double y, double angleRad}) homeHeroGrooveHeadState(double elapsedSeconds) {
  final env = homeHeroGrooveEnvelope(elapsedSeconds);
  if (env == 0.0) return (y: 0.0, angleRad: 0.0);
  final beatPhase =
      (elapsedSeconds / HomeHeroCharConstants.beatPeriodSeconds) * 2 * math.pi;
  final pulse = 0.5 - 0.5 * math.cos(beatPhase);
  return (
    y: HomeHeroCharConstants.grooveHeadMaxY * pulse * env,
    angleRad: HomeHeroCharConstants.grooveHeadMaxAngleRad * pulse * env,
  );
}

/// Lime star twinkle state (`opacity 0.5..1.0`, `scale 0.85..1.12`, `0..12°`).
({double opacity, double scale, double angleRad}) homeHeroStarState(
  double elapsedSeconds,
) {
  final phase =
      (elapsedSeconds / HomeHeroCharConstants.starPeriodSeconds) * 2 * math.pi;
  final s = 0.5 + 0.5 * math.sin(phase);
  return (
    opacity:
        HomeHeroCharConstants.starMinOpacity +
        (HomeHeroCharConstants.starMaxOpacity -
                HomeHeroCharConstants.starMinOpacity) *
            s,
    scale:
        HomeHeroCharConstants.starMinScale +
        (HomeHeroCharConstants.starMaxScale -
                HomeHeroCharConstants.starMinScale) *
            s,
    angleRad: HomeHeroCharConstants.starMaxAngleRad * s,
  );
}

/// Subtle orbit arc sway (`±3°` over `8 s`).
double homeHeroOrbitSwayRad(double elapsedSeconds) {
  final phase =
      (elapsedSeconds / HomeHeroCharConstants.orbitSwayPeriodSeconds) *
      2 *
      math.pi;
  return HomeHeroCharConstants.orbitMaxAngleRad * math.sin(phase);
}

/// Animated layered boy illustration inside the Home "Continue learning" card.
///
/// Built from the exact split SVG layers of `home_resume.svg` (`123x140`),
/// guaranteeing a pixel-identical rest pose. Honors `disableAnimations`,
/// `TickerMode`, app lifecycle, and never swallows the parent card's tap.
class AnimatedHomeHeroCharacter extends StatefulWidget {
  const AnimatedHomeHeroCharacter({
    super.key,
    this.width = 115,
    this.height = 135,
    this.showLayerBounds = false,
  });

  final double width;
  final double height;
  final bool showLayerBounds;

  @override
  State<AnimatedHomeHeroCharacter> createState() =>
      AnimatedHomeHeroCharacterState();
}

class AnimatedHomeHeroCharacterState extends State<AnimatedHomeHeroCharacter>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  AnimationController? _loopController;
  AnimationController? _reactionController;
  final ValueNotifier<bool> _eyesClosed = ValueNotifier<bool>(false);
  final math.Random _rng = math.Random(HomeHeroCharConstants.blinkSeed);

  Timer? _blinkTimer;
  Timer? _blinkEndTimer;
  bool _disableAnimations = false;
  bool _pausedForLifecycle = false;
  bool _initialized = false;
  double _manualGrooveBoost = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (!_initialized || reduce != _disableAnimations) {
      _disableAnimations = reduce;
      _initialized = true;
      _syncControllers();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _pausedForLifecycle =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden;
    _syncControllers();
  }

  void _syncControllers() {
    if (_disableAnimations) {
      _cancelBlinkTimers();
      _loopController?.dispose();
      _loopController = null;
      _reactionController?.dispose();
      _reactionController = null;
      _eyesClosed.value = false;
      return;
    }

    _loopController ??= AnimationController(
      vsync: this,
      duration: HomeHeroCharConstants.loopDuration,
    );
    _reactionController ??= AnimationController(
      vsync: this,
      duration: HomeHeroCharConstants.tapReactionDuration,
    );

    if (_pausedForLifecycle) {
      _loopController?.stop();
      _cancelBlinkTimers();
    } else {
      if (!_loopController!.isAnimating) {
        _loopController!.repeat();
      }
      _scheduleNextBlink();
    }
  }

  void _cancelBlinkTimers() {
    _blinkTimer?.cancel();
    _blinkTimer = null;
    _blinkEndTimer?.cancel();
    _blinkEndTimer = null;
  }

  void _scheduleNextBlink() {
    if (_disableAnimations || _pausedForLifecycle || !mounted) return;
    _blinkTimer?.cancel();
    const range =
        HomeHeroCharConstants.blinkMaxDelayMs -
        HomeHeroCharConstants.blinkMinDelayMs;
    final delayMs =
        HomeHeroCharConstants.blinkMinDelayMs + _rng.nextInt(range + 1);
    _blinkTimer = Timer(Duration(milliseconds: delayMs), triggerBlink);
  }

  /// Triggers an immediate blink (also usable from preview controls & tests).
  void triggerBlink({bool forceDouble = false}) {
    if (_disableAnimations || !mounted) return;
    final isDouble =
        forceDouble ||
        _rng.nextDouble() < HomeHeroCharConstants.doubleBlinkProbability;
    _eyesClosed.value = true;
    _blinkEndTimer?.cancel();
    _blinkEndTimer = Timer(
      Duration(
        milliseconds: isDouble
            ? HomeHeroCharConstants.doubleBlinkCloseMs
            : HomeHeroCharConstants.blinkCloseMs,
      ),
      () {
        if (!mounted) return;
        _eyesClosed.value = false;
        if (isDouble) {
          _blinkEndTimer = Timer(
            const Duration(
              milliseconds: HomeHeroCharConstants.doubleBlinkGapMs,
            ),
            () {
              if (!mounted) return;
              _eyesClosed.value = true;
              _blinkEndTimer = Timer(
                const Duration(
                  milliseconds: HomeHeroCharConstants.doubleBlinkCloseMs,
                ),
                () {
                  if (!mounted) return;
                  _eyesClosed.value = false;
                  _scheduleNextBlink();
                },
              );
            },
          );
        } else {
          _scheduleNextBlink();
        }
      },
    );
  }

  /// Triggers a one-shot celebratory tap reaction (700 ms).
  void triggerTapReaction() {
    if (_disableAnimations || !mounted) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {
      // Guard platforms/tests without haptic hardware support.
    }
    _reactionController?.forward(from: 0);
  }

  /// Forces the groove feel briefly (used by preview controls).
  void triggerGrooveNow() {
    if (_disableAnimations || !mounted) return;
    _manualGrooveBoost = 1.0;
    _reactionController?.forward(from: 0).whenComplete(() {
      _manualGrooveBoost = 0.0;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelBlinkTimers();
    _loopController?.dispose();
    _reactionController?.dispose();
    _eyesClosed.dispose();
    super.dispose();
  }

  Widget _wrapDebugBorder(Widget child, Color color) {
    if (!widget.showLayerBounds) return child;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: color, width: 0.7)),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget buildLayers() {
      final elapsed =
          (_loopController?.value ?? 0.0) *
          HomeHeroCharConstants.loopDuration.inSeconds;
      final rx = _reactionController?.value ?? 0.0;
      final reactionBump = rx == 0.0 ? 0.0 : math.sin(rx * math.pi);
      final isStatic = _disableAnimations;

      final bodyY = isStatic
          ? 0.0
          : homeHeroBreathBodyY(elapsed) +
                homeHeroGrooveEnvelope(elapsed) *
                    HomeHeroCharConstants.grooveBodyMaxY *
                    (0.5 -
                        0.5 *
                            math.cos(
                              (elapsed /
                                      HomeHeroCharConstants.beatPeriodSeconds) *
                                  2 *
                                  math.pi,
                            ));
      final headBreath = isStatic
          ? (y: 0.0, angleRad: 0.0)
          : homeHeroBreathHeadState(elapsed);
      final headGroove = isStatic
          ? (y: 0.0, angleRad: 0.0)
          : homeHeroGrooveHeadState(elapsed);
      final totalHeadY =
          headBreath.y +
          headGroove.y +
          HomeHeroCharConstants.tapHeadLiftY * reactionBump;
      final totalHeadAngle =
          headBreath.angleRad +
          headGroove.angleRad +
          HomeHeroCharConstants.tapHeadAngleRad * reactionBump;

      final star = isStatic
          ? (opacity: 1.0, scale: 1.0, angleRad: 0.0)
          : homeHeroStarState(elapsed);
      final orbitAngle = isStatic ? 0.0 : homeHeroOrbitSwayRad(elapsed);
      final handAngle = isStatic
          ? 0.0
          : (homeHeroGrooveEnvelope(elapsed) + _manualGrooveBoost) *
                HomeHeroCharConstants.grooveHandMaxAngleRad *
                math.sin(
                  (elapsed / HomeHeroCharConstants.beatPeriodSeconds) *
                      2 *
                      math.pi,
                );
      final eyesScale = isStatic
          ? 1.0
          : 1.0 + (HomeHeroCharConstants.tapEyesScale - 1.0) * reactionBump;

      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // 1. Orbit ring sway.
            _wrapDebugBorder(
              Transform.rotate(
                angle: orbitAngle,
                child: SvgPicture.asset(
                  'assets/illustrations/home_hero/hero_orbit.svg',
                  width: widget.width,
                  height: widget.height,
                ),
              ),
              Colors.cyanAccent,
            ),
            // 2. Body breathing & groove lag.
            _wrapDebugBorder(
              Transform.translate(
                offset: Offset(0, bodyY),
                child: SvgPicture.asset(
                  'assets/illustrations/home_hero/boy_body.svg',
                  width: widget.width,
                  height: widget.height,
                ),
              ),
              Colors.orangeAccent,
            ),
            // 3. Head + eyes + blink swap.
            _wrapDebugBorder(
              Transform.translate(
                offset: Offset(0, totalHeadY),
                child: Transform.rotate(
                  alignment: HomeHeroCharConstants.neckPivot,
                  angle: totalHeadAngle,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/illustrations/home_hero/boy_head.svg',
                        width: widget.width,
                        height: widget.height,
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: _eyesClosed,
                        builder: (context, closed, _) {
                          if (closed && !isStatic) {
                            return SizedBox(
                              width: widget.width,
                              height: widget.height,
                              child: const CustomPaint(
                                painter: _ClosedEyesPainter(),
                              ),
                            );
                          }
                          return Transform.scale(
                            scale: eyesScale,
                            alignment: const Alignment(-0.24, -0.36),
                            child: SvgPicture.asset(
                              'assets/illustrations/home_hero/boy_eyes_open.svg',
                              width: widget.width,
                              height: widget.height,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Colors.limeAccent,
            ),
            // 4. Right hand tapping headphones on groove beats.
            Transform.translate(
              offset: Offset(0, bodyY),
              child: Transform.rotate(
                alignment: HomeHeroCharConstants.handPivot,
                angle: handAngle,
                child: SvgPicture.asset(
                  'assets/illustrations/home_hero/boy_hand_phones.svg',
                  width: widget.width,
                  height: widget.height,
                ),
              ),
            ),
            // 5. Tablet + left hand.
            Transform.translate(
              offset: Offset(0, bodyY * 0.7),
              child: SvgPicture.asset(
                'assets/illustrations/home_hero/tablet_left_hand.svg',
                width: widget.width,
                height: widget.height,
              ),
            ),
            // 6. Lime sparkle twinkle.
            Opacity(
              opacity: star.opacity,
              child: Transform.rotate(
                alignment: HomeHeroCharConstants.starPivot,
                angle: star.angleRad,
                child: Transform.scale(
                  alignment: HomeHeroCharConstants.starPivot,
                  scale: star.scale + 0.14 * reactionBump,
                  child: SvgPicture.asset(
                    'assets/illustrations/home_hero/hero_star.svg',
                    width: widget.width,
                    height: widget.height,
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
        : Listenable.merge([_loopController, _reactionController]);

    // Listener fires tap reaction WITHOUT swallowing the parent card's onTap.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => triggerTapReaction(),
          child: merged == null
              ? buildLayers()
              : AnimatedBuilder(
                  animation: merged,
                  builder: (context, _) => buildLayers(),
                ),
        ),
      ),
    );
  }
}

/// Draws two tiny closed-eyelid curves matching the brow stroke (`#272039`)
/// in `home_resume.svg` (`viewBox="0 0 123 140"`).
class _ClosedEyesPainter extends CustomPainter {
  const _ClosedEyesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / HomeHeroCharConstants.viewBoxW;
    final sy = size.height / HomeHeroCharConstants.viewBoxH;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * sx
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF272039);

    final leftLid = Path()
      ..moveTo(37.5 * sx, 45.2 * sy)
      ..quadraticBezierTo(40.5 * sx, 47.4 * sy, 43.8 * sx, 44.8 * sy);
    final rightLid = Path()
      ..moveTo(51.5 * sx, 44.4 * sy)
      ..quadraticBezierTo(56.0 * sx, 46.8 * sy, 60.5 * sx, 44.4 * sy);

    canvas.drawPath(leftLid, paint);
    canvas.drawPath(rightLid, paint);
  }

  @override
  bool shouldRepaint(covariant _ClosedEyesPainter oldDelegate) => false;
}
