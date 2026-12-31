import 'package:material_ui/material_ui.dart';

/// Configurable global intensity level for Tudio's motion language.
enum AppMotionIntensity { calm, signature, bold }

/// Selectable transition mode for `/subjects/:subjectId`.
enum SubjectTransitionMode { sheetRise, platform }

/// Visual quality tier for the Sheet Rise transition backdrop.
/// - [high]: Home scales, dims (`0 -> 18%`), constant radius `0`.
/// - [balanced]: removes Home dim overlay (auto-selected in debug if a frame
///   build exceeds [AppMotion.sheetDebugAutoDowngradeMs]).
enum SheetQuality { high, balanced }

/// Shared motion tokens for Tudio's post-setup motion system.
///
/// Every animated wrapper in `lib/design_system/motion/` reads its timing,
/// curves, springs, and amplitudes from this single source of truth.
///
/// Static consts preserve the original `calm` baseline values for backwards
/// compatibility; the `active*` getters derive from [intensity] (default:
/// [AppMotionIntensity.signature]).
abstract final class AppMotion {
  /// Active motion intensity (debug overlay can toggle this live).
  static AppMotionIntensity intensity = AppMotionIntensity.signature;

  // Durations
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 480);
  static const Duration hero = Duration(milliseconds: 700);
  static const Duration textRollDuration = Duration(milliseconds: 220);
  static const Duration shineDuration = hero;
  static const Duration shakeDuration = Duration(milliseconds: 300);

  // Base (calm) stagger timing
  static const Duration staggerStep = Duration(milliseconds: 45);
  static const Duration maxTotalStagger = Duration(milliseconds: 400);
  static const int maxAnimatedListItems = 8;

  // Curves
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Cubic(0.22, 1, 0.36, 1);
  static const Curve exit = Curves.easeInCubic;

  // Springs
  static const SpringDescription springSnappy = SpringDescription(
    mass: 1,
    stiffness: 520,
    damping: 34,
  );
  static const SpringDescription springSoft = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 26,
  );
  static const SpringDescription springBouncyLite = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 22,
  );
  static const SpringDescription springSignatureEntrance = SpringDescription(
    mass: 1,
    stiffness: 340,
    damping: 25,
  );
  static const SpringDescription springBoldEntrance = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 21,
  );

  // Base (calm) transform & opacity amplitudes
  static const double pressScale = 0.97;
  static const double pressOpacity = 0.92;
  static const double riseOffset = 12.0;
  static const double popPeakScale = 1.08;
  static const double shakeOffsetPx = 6.0;

  // Base (calm) page transitions
  static const double routeSlideOffsetPx = 24.0;
  static const double routeParallaxOffsetPx = -14.0;
  static const double routeScaleBegin = 0.94;
  static const Duration tabCrossFadeDuration = fast;

  // Dock feedback
  static const Duration dockBounceDuration = Duration(milliseconds: 240);
  static const double dockBouncePeakScale = 1.12;

  // Sheet Rise subject transition (`/subjects/:subjectId`)
  static SubjectTransitionMode subjectTransition =
      SubjectTransitionMode.sheetRise;
  static SheetQuality sheetQuality = SheetQuality.high;
  static const Duration sheetOpenDuration = Duration(milliseconds: 380);
  static const Duration sheetCloseDuration = Duration(milliseconds: 300);
  static const Duration sheetReducedDuration = Duration(milliseconds: 120);
  static const Curve sheetCurve = Cubic(0.16, 1.0, 0.3, 1.0);
  static const double sheetTopRadius = 28.0;
  static const double sheetRadiusMorphStart = 0.70;
  static const double sheetBackdropScaleEnd = 0.94;
  static const double sheetBackdropTranslateYEnd = 10.0;
  static const double sheetBackdropTopRadiusEnd = 0.0;
  static const double sheetBackdropDimOpacity = 0.18;
  static const double sheetGrabHandleWidth = 36.0;
  static const double sheetGrabHandleHeight = 4.0;
  static const double sheetGrabHandleOpacity = 0.35;
  static const double sheetGrabHandleStart = 0.60;
  static const double sheetGrabHandleTopOffset = 3.0;
  static const double sheetDragTopZoneHeight = 80.0;
  static const double sheetDismissThreshold = 0.22;
  static const double sheetDismissVelocity = 700.0;
  // Critically damped (zeta = damping / (2 * sqrt(mass * stiffness)) = 1.0).
  static const SpringDescription sheetDismissSpring = SpringDescription(
    mass: 1.0,
    stiffness: 400.0,
    damping: 40.0,
  );
  static const double sheetStaggerStart = 0.60;
  static const int sheetStaggerStepMs = 35;
  static const double sheetStaggerRisePx = 10.0;
  static const int sheetMaxStaggerRows = 6;
  static const double sheetProgressStart = 0.90;
  static const int sheetDebugFrameBudgetMs = 8;
  static const int sheetDebugAutoDowngradeMs = 12;
  static const Duration sheetWarmupTtl = Duration(seconds: 5);
  static const int sheetHeroCacheWidth = 354;
  static const int sheetIconCacheWidth = 120;

  // Intensity-derived getters (`calm` reproduces exact baseline tokens).
  static double get activeRiseOffset => switch (intensity) {
    AppMotionIntensity.calm => riseOffset,
    AppMotionIntensity.signature => 28.0,
    AppMotionIntensity.bold => 36.0,
  };

  static double get activeEntryScale => switch (intensity) {
    AppMotionIntensity.calm => 1.0,
    AppMotionIntensity.signature => 0.94,
    AppMotionIntensity.bold => 0.90,
  };

  static Duration get activeStaggerStep => switch (intensity) {
    AppMotionIntensity.calm => staggerStep,
    AppMotionIntensity.signature => const Duration(milliseconds: 70),
    AppMotionIntensity.bold => const Duration(milliseconds: 85),
  };

  static Duration get activeMaxTotalStagger => switch (intensity) {
    AppMotionIntensity.calm => maxTotalStagger,
    AppMotionIntensity.signature => const Duration(milliseconds: 560),
    AppMotionIntensity.bold => const Duration(milliseconds: 680),
  };

  static double get activePressScale => switch (intensity) {
    AppMotionIntensity.calm => pressScale,
    AppMotionIntensity.signature => 0.94,
    AppMotionIntensity.bold => 0.91,
  };

  static double get activeTabSlidePx => switch (intensity) {
    AppMotionIntensity.calm => 16.0,
    AppMotionIntensity.signature => 28.0,
    AppMotionIntensity.bold => 36.0,
  };

  static double get activeRouteSlidePx => switch (intensity) {
    AppMotionIntensity.calm => routeSlideOffsetPx,
    AppMotionIntensity.signature => 36.0,
    AppMotionIntensity.bold => 44.0,
  };

  static double get activeRouteScaleBegin => switch (intensity) {
    AppMotionIntensity.calm => routeScaleBegin,
    AppMotionIntensity.signature => 0.92,
    AppMotionIntensity.bold => 0.89,
  };

  static double get activePillStretch => switch (intensity) {
    AppMotionIntensity.calm => 0.10,
    AppMotionIntensity.signature => 0.18,
    AppMotionIntensity.bold => 0.24,
  };

  static SpringDescription get activeEntranceSpring => switch (intensity) {
    AppMotionIntensity.calm => springSnappy,
    AppMotionIntensity.signature => springSignatureEntrance,
    AppMotionIntensity.bold => springBoldEntrance,
  };

  static SpringDescription get activePressSpring => switch (intensity) {
    AppMotionIntensity.calm => springSnappy,
    AppMotionIntensity.signature => springSnappy,
    AppMotionIntensity.bold => springBouncyLite,
  };

  /// Computes the clamped stagger delay for list item at [index] using [step]
  /// and [maxTotal] (defaulting to the baseline `calm` tokens).
  static Duration staggerDelayFor(
    int index, {
    Duration step = staggerStep,
    Duration maxTotal = maxTotalStagger,
  }) {
    if (index <= 0) return Duration.zero;
    final rawMs = index * step.inMilliseconds;
    final clampedMs = rawMs.clamp(0, maxTotal.inMilliseconds);
    return Duration(milliseconds: clampedMs);
  }
}
