import 'package:flutter_test/flutter_test.dart';
import 'package:tudio_app/features/authentication/presentation/widgets/login_hero_motion.dart';

void main() {
  group('twinkleState', () {
    test('stays within [0.78..1.0] scale and [0.55..1.0] opacity', () {
      for (final sparkle in LoginHeroMotion.sparkles) {
        for (var ms = 0; ms <= 60000; ms += 100) {
          final t = ms / 1000.0;
          final state = twinkleState(
            t,
            sparkle.twinklePeriodSeconds,
            sparkle.twinklePhase,
          );
          expect(state.scale, inInclusiveRange(0.78, 1.0));
          expect(state.opacity, inInclusiveRange(0.55, 1.0));
        }
      }
    });

    test('loops continuously at t=0 and t=60', () {
      for (final sparkle in LoginHeroMotion.sparkles) {
        final s0 = twinkleState(
          0,
          sparkle.twinklePeriodSeconds,
          sparkle.twinklePhase,
        );
        final s60 = twinkleState(
          60,
          sparkle.twinklePeriodSeconds,
          sparkle.twinklePhase,
        );
        expect(s60.scale, closeTo(s0.scale, 1e-6));
        expect(s60.opacity, closeTo(s0.opacity, 1e-6));
      }
    });
  });

  group('floatOffset', () {
    test('is bounded by amplitudes and loops seamlessly at 60 s', () {
      for (final sparkle in LoginHeroMotion.sparkles) {
        final f0 = floatOffset(
          0,
          phaseX: sparkle.floatPhaseX,
          phaseY: sparkle.floatPhaseY,
        );
        final f60 = floatOffset(
          60,
          phaseX: sparkle.floatPhaseX,
          phaseY: sparkle.floatPhaseY,
        );
        expect(f60.dx, closeTo(f0.dx, 1e-6));
        expect(f60.dy, closeTo(f0.dy, 1e-6));

        for (var ms = 0; ms <= 60000; ms += 250) {
          final off = floatOffset(
            ms / 1000.0,
            phaseX: sparkle.floatPhaseX,
            phaseY: sparkle.floatPhaseY,
          );
          expect(
            off.dx.abs(),
            lessThanOrEqualTo(LoginHeroMotion.floatAmpX + 1e-9),
          );
          expect(
            off.dy.abs(),
            lessThanOrEqualTo(LoginHeroMotion.floatAmpY + 1e-9),
          );
        }
      }
    });
  });

  group('orbitDistanceAt', () {
    test('loops at t=0 and t=60 and moves at constant speed', () {
      const length = 600.0;
      expect(orbitDistanceAt(0, length), closeTo(0, 1e-6));
      expect(orbitDistanceAt(60, length), closeTo(0, 1e-6));

      final d1 = orbitDistanceAt(1, length) - orbitDistanceAt(0, length);
      final d2 = orbitDistanceAt(5, length) - orbitDistanceAt(4, length);
      expect(d1, closeTo(length / LoginHeroMotion.orbitPeriodSeconds, 1e-6));
      expect(d2, closeTo(d1, 1e-6));
    });
  });

  group('cometPose', () {
    test('envelope is 0 at p=0 and p=1 and never exceeds 1', () {
      for (final comet in LoginHeroMotion.comets) {
        final p0 = cometPose(comet, comet.windowStartSeconds);
        final p1 = cometPose(comet, comet.windowEndSeconds);
        expect(p0.alpha, closeTo(0, 1e-6));
        expect(p1.alpha, closeTo(0, 1e-6));

        for (var step = 0; step <= 100; step++) {
          final t =
              comet.windowStartSeconds +
              (comet.windowEndSeconds - comet.windowStartSeconds) *
                  (step / 100.0);
          final pose = cometPose(comet, t);
          expect(pose.alpha, inInclusiveRange(0.0, 1.0));
        }
      }
    });

    test(
      'at most one comet is active at any time across a full 60 s sweep',
      () {
        for (var ms = 0; ms <= 60000; ms += 50) {
          final active = activeCometIdsAt(ms / 1000.0);
          expect(
            active.length,
            lessThanOrEqualTo(1),
            reason: 'Multiple comets active at t=${ms / 1000.0}s: $active',
          );
        }
      },
    );
  });
}
