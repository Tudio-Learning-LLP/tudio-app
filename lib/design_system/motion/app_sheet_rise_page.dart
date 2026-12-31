import 'dart:async' show Timer;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart'
    show TargetPlatform, ValueListenable, defaultTargetPlatform, kDebugMode;
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/scheduler.dart' show FrameTiming, SchedulerBinding;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import 'app_motion.dart';

/// Caches a pre-built destination subtree on pointer-down (keyed by route key)
/// so the tap frame avoids re-constructing the static subtree. Automatically
/// disposes unused entries after [AppMotion.sheetWarmupTtl] (`5 s`).
class SheetRiseWarmupCache {
  SheetRiseWarmupCache._();

  static final SheetRiseWarmupCache instance = SheetRiseWarmupCache._();

  final Map<String, Widget> _entries = <String, Widget>{};
  final Map<String, Timer> _timers = <String, Timer>{};

  bool contains(String key) => _entries.containsKey(key);

  void warmUp({required String key, required Widget Function() builder}) {
    _timers.remove(key)?.cancel();
    _entries.putIfAbsent(key, builder);
    _timers[key] = Timer(AppMotion.sheetWarmupTtl, () {
      _entries.remove(key);
      _timers.remove(key);
    });
  }

  Widget? take(String key) {
    _timers.remove(key)?.cancel();
    return _entries.remove(key);
  }

  void clear() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _entries.clear();
  }
}

/// Shared backdrop progress (`0.0` rest .. `1.0` sheet fully open) used by
/// [SheetRiseBackdrop] so the underlying shell animates with zero rebuilds.
class AppSheetBackdropController {
  AppSheetBackdropController._();

  static final AppSheetBackdropController instance =
      AppSheetBackdropController._();

  final ValueNotifier<double> progress = ValueNotifier<double>(0.0);
  final ValueNotifier<SheetQuality> quality = ValueNotifier<SheetQuality>(
    AppMotion.sheetQuality,
  );

  void setProgress(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if ((progress.value - clamped).abs() > 0.0001) {
      progress.value = clamped;
    }
  }

  void setQuality(SheetQuality next) {
    AppMotion.sheetQuality = next;
    if (quality.value != next) {
      quality.value = next;
    }
  }

  void reset() => setProgress(0.0);
}

/// Wraps the underlying shell/Home page in a [RepaintBoundary] and drives
/// scale (`1.0 -> 0.94`), translateY (`0 -> +10 px`), constant zero corner
/// radius (no per-frame clip mask rebuild), and optional dim overlay
/// (`0 -> 18%` black in [SheetQuality.high]) without rebuilding [child].
class SheetRiseBackdrop extends StatelessWidget {
  const SheetRiseBackdrop({super.key, required this.child, this.controller});

  final Widget child;
  final AppSheetBackdropController? controller;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller ?? AppSheetBackdropController.instance;
    final notifier = ctrl.progress;
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: notifier,
            child: RepaintBoundary(child: child),
            builder: (context, staticChild) {
              final p = notifier.value;
              final scale = lerpDouble(
                1.0,
                AppMotion.sheetBackdropScaleEnd,
                p,
              )!;
              final dy = lerpDouble(
                0.0,
                AppMotion.sheetBackdropTranslateYEnd,
                p,
              )!;
              return Transform.translate(
                offset: Offset(0, dy),
                child: Transform.scale(scale: scale, child: staticChild),
              );
            },
          ),
          ValueListenableBuilder<SheetQuality>(
            valueListenable: ctrl.quality,
            child: const ColoredBox(color: Colors.black),
            builder: (context, q, dimBox) {
              if (q == SheetQuality.balanced) {
                return const SizedBox.shrink();
              }
              return IgnorePointer(
                child: FadeTransition(
                  opacity: _ScaledListenableAnimation(
                    notifier,
                    AppMotion.sheetBackdropDimOpacity,
                  ),
                  child: dimBox,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ScaledListenableAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _ScaledListenableAnimation(this._source, this._factor);

  final ValueListenable<double> _source;
  final double _factor;
  late final Animation<double> _parent = _ValueListenableAnimation(_source);

  @override
  Animation<double> get parent => _parent;

  @override
  double get value => _source.value.clamp(0.0, 1.0) * _factor;
}

class _ValueListenableAnimation extends Animation<double> {
  _ValueListenableAnimation(this._source);

  final ValueListenable<double> _source;

  @override
  void addListener(VoidCallback listener) => _source.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _source.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) {}

  @override
  void removeStatusListener(AnimationStatusListener listener) {}

  @override
  AnimationStatus get status => AnimationStatus.forward;

  @override
  double get value => _source.value;
}

/// Exposes the active Sheet Rise route's master animation to descendants
/// without rebuilding them every frame.
class SheetRiseScope extends InheritedWidget {
  const SheetRiseScope({
    super.key,
    required this.animation,
    required this.suppressDefaultEntrance,
    required super.child,
  });

  final Animation<double> animation;
  final bool suppressDefaultEntrance;

  static SheetRiseScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SheetRiseScope>();
  }

  @override
  bool updateShouldNotify(covariant SheetRiseScope oldWidget) {
    return animation != oldWidget.animation ||
        suppressDefaultEntrance != oldWidget.suppressDefaultEntrance;
  }
}

/// Staggers a destination section with transform + fade only starting at
/// `t = 0.6`, stepping `35 ms` apart with a `10 px` rise. When outside a
/// [SheetRiseScope], renders [child] directly with zero overhead.
class SheetRiseStaggerItem extends StatelessWidget {
  const SheetRiseStaggerItem({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = SheetRiseScope.maybeOf(context);
    if (scope == null || !scope.suppressDefaultEntrance) {
      return child;
    }

    final openMs = AppMotion.sheetOpenDuration.inMilliseconds;
    final stepFraction = openMs > 0
        ? AppMotion.sheetStaggerStepMs / openMs
        : 0.08;
    final start = (AppMotion.sheetStaggerStart + index * stepFraction).clamp(
      0.0,
      0.92,
    );
    final end = (start + (1.0 - AppMotion.sheetStaggerStart) * 0.65).clamp(
      start + 0.05,
      1.0,
    );

    final intervalAnim = _IntervalValueAnimation(scope.animation, start, end);
    return FadeTransition(
      opacity: intervalAnim,
      child: AnimatedBuilder(
        animation: intervalAnim,
        child: child,
        builder: (context, inner) {
          final dy = (1.0 - intervalAnim.value) * AppMotion.sheetStaggerRisePx;
          return Transform.translate(offset: Offset(0, dy), child: inner);
        },
      ),
    );
  }
}

class _IntervalValueAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _IntervalValueAnimation(this._parent, this._start, this._end);

  final Animation<double> _parent;
  final double _start;
  final double _end;

  @override
  Animation<double> get parent => _parent;

  @override
  double get value {
    final t = AppMotion.sheetCurve.transform(_parent.value.clamp(0.0, 1.0));
    if (t <= _start) return 0.0;
    if (t >= _end) return 1.0;
    return ((t - _start) / (_end - _start)).clamp(0.0, 1.0);
  }
}

/// Defers progress bar fill / percent count-up until the Sheet Rise route
/// passes [AppMotion.sheetProgressStart] (`t >= 0.90`). Outside a
/// [SheetRiseScope], renders [builder] immediately with `ready = true`.
class SheetRiseProgressGate extends StatefulWidget {
  const SheetRiseProgressGate({super.key, required this.builder});

  final Widget Function(BuildContext context, bool ready) builder;

  @override
  State<SheetRiseProgressGate> createState() => _SheetRiseProgressGateState();
}

class _SheetRiseProgressGateState extends State<SheetRiseProgressGate> {
  Animation<double>? _animation;
  bool _ready = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = SheetRiseScope.maybeOf(context);
    final nextAnim = (scope != null && scope.suppressDefaultEntrance)
        ? scope.animation
        : null;
    if (nextAnim != _animation) {
      _animation?.removeListener(_check);
      _animation = nextAnim;
      if (_animation == null) {
        _ready = true;
      } else {
        _ready = _animation!.value >= AppMotion.sheetProgressStart;
        if (!_ready) {
          _animation!.addListener(_check);
        }
      }
    }
  }

  void _check() {
    final anim = _animation;
    if (anim == null || _ready) return;
    if (anim.value >= AppMotion.sheetProgressStart) {
      anim.removeListener(_check);
      if (mounted) {
        setState(() => _ready = true);
      }
    }
  }

  @override
  void dispose() {
    _animation?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ready);
}

/// Pre-decodes the Subject Detail hero illustration and subject icon at display
/// size on pointer-down so the Sheet Rise first frame has zero image decode
/// jank.
void precacheSubjectHeroImage(
  BuildContext context,
  String slug, {
  String? fallbackIconAsset,
}) {
  final heroAsset = slug.toLowerCase() == 'physics'
      ? 'assets/illustrations/physics_magnet.png'
      : fallbackIconAsset;
  if (heroAsset != null && heroAsset.isNotEmpty) {
    precacheImage(
      ResizeImage.resizeIfNeeded(
        AppMotion.sheetHeroCacheWidth,
        null,
        AssetImage(heroAsset),
      ),
      context,
      onError: (_, _) {},
    );
  }
  if (fallbackIconAsset != null &&
      fallbackIconAsset.isNotEmpty &&
      fallbackIconAsset != heroAsset) {
    precacheImage(
      ResizeImage.resizeIfNeeded(
        AppMotion.sheetIconCacheWidth,
        null,
        AssetImage(fallbackIconAsset),
      ),
      context,
      onError: (_, _) {},
    );
  }
}

/// Convenience pointer-down warm-up: precaches display-sized images and
/// pre-builds the destination subtree once in [SheetRiseWarmupCache].
void warmUpSubjectSheet(
  BuildContext context, {
  required String cacheKey,
  required String slug,
  String? fallbackIconAsset,
  Widget Function()? builder,
}) {
  precacheSubjectHeroImage(context, slug, fallbackIconAsset: fallbackIconAsset);
  if (builder != null) {
    SheetRiseWarmupCache.instance.warmUp(key: cacheKey, builder: builder);
  }
}

/// Builds the **Sheet Rise** transition page for `/subjects/:subjectId`.
///
/// Controlled by [AppMotion.subjectTransition] (default:
/// [SubjectTransitionMode.sheetRise]):
/// - [SubjectTransitionMode.platform] (or iOS default to preserve the native
///   edge-swipe gesture) returns [MaterialPage].
/// - Reduced motion plays a `120 ms` fade only (no slide, no scale).
/// - Otherwise slides a full-height sheet (`radius 28 -> 0` over last `30%`)
///   up from the bottom while [SheetRiseBackdrop] scales/dims/rounds the page
///   underneath.
Page<void> appSheetRisePage({
  required BuildContext context,
  required LocalKey key,
  required String sourceId,
  required Widget child,
  SubjectTransitionMode? mode,
  bool forceSheetRiseOnIos = false,
  AppSheetBackdropController? backdropController,
  VoidCallback? onAfterFirstFrame,
}) {
  final activeMode = mode ?? AppMotion.subjectTransition;
  if (kDebugMode) {
    debugPrint('[SubjectTransition] $sourceId -> mode=${activeMode.name}');
  }

  if (activeMode == SubjectTransitionMode.platform ||
      (!forceSheetRiseOnIos && defaultTargetPlatform == TargetPlatform.iOS)) {
    return MaterialPage<void>(key: key, child: child);
  }

  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final openDuration = reduceMotion
      ? AppMotion.sheetReducedDuration
      : AppMotion.sheetOpenDuration;
  final closeDuration = reduceMotion
      ? AppMotion.sheetReducedDuration
      : AppMotion.sheetCloseDuration;

  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: openDuration,
    reverseTransitionDuration: closeDuration,
    opaque: false,
    barrierColor: Colors.transparent,
    child: child,
    transitionsBuilder: (ctx, animation, secondaryAnimation, inner) {
      if (MediaQuery.disableAnimationsOf(ctx)) {
        return FadeTransition(opacity: animation, child: inner);
      }

      return _SheetRiseTransitionHost(
        animation: animation,
        backdrop: backdropController ?? AppSheetBackdropController.instance,
        onAfterFirstFrame: onAfterFirstFrame,
        child: inner,
      );
    },
  );
}

class _SheetRiseTransitionHost extends StatefulWidget {
  const _SheetRiseTransitionHost({
    required this.animation,
    required this.backdrop,
    required this.child,
    this.onAfterFirstFrame,
  });

  final Animation<double> animation;
  final AppSheetBackdropController backdrop;
  final Widget child;
  final VoidCallback? onAfterFirstFrame;

  @override
  State<_SheetRiseTransitionHost> createState() =>
      _SheetRiseTransitionHostState();
}

class _SheetRiseTransitionHostState extends State<_SheetRiseTransitionHost>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _dragY = ValueNotifier<double>(0.0);
  late final AnimationController _snapController =
      AnimationController.unbounded(vsync: this);
  late final _SheetCurvedAnimation _curved = _SheetCurvedAnimation(
    widget.animation,
  );
  late final _SheetSlideAnimation _slideAnim = _SheetSlideAnimation(_curved);
  late final _GrabHandleOpacityAnimation _handleOpacity =
      _GrabHandleOpacityAnimation(_curved);
  late final Widget _scopedChild;

  double _screenHeight = 0.0;
  double _topPadding = 0.0;
  double _scrollOffset = 0.0;
  bool _isDragging = false;
  bool _isClosingByDrag = false;
  bool _dragStartedInTopZone = false;
  bool _horizontalRejected = false;
  int _lastMoveMicros = 0;
  double _lastVelocity = 0.0;
  bool _timingHookAttached = false;

  @override
  void initState() {
    super.initState();
    _scopedChild = RepaintBoundary(
      child: SheetRiseScope(
        animation: widget.animation,
        suppressDefaultEntrance: true,
        child: widget.child,
      ),
    );
    widget.animation.addListener(_syncBackdrop);
    widget.animation.addStatusListener(_onStatusChanged);
    _dragY.addListener(_syncBackdrop);
    _snapController.addListener(_onSnapTick);

    if (widget.onAfterFirstFrame != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onAfterFirstFrame?.call();
      });
    }

    if (kDebugMode) {
      SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
      _timingHookAttached = true;
    }
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _curved.useMirroredClose = true;
    } else if (status == AnimationStatus.forward) {
      _curved.useMirroredClose = false;
    } else if (status == AnimationStatus.reverse &&
        widget.animation.value < 0.99) {
      // Interrupted mid-open: keep the exact same forward curve so there is
      // zero value jump at the instant of reversal.
      _curved.useMirroredClose = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = MediaQuery.sizeOf(context).height;
    _topPadding = MediaQuery.paddingOf(context).top;
  }

  @override
  void didUpdateWidget(covariant _SheetRiseTransitionHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeListener(_syncBackdrop);
      oldWidget.animation.removeStatusListener(_onStatusChanged);
      widget.animation.addListener(_syncBackdrop);
      widget.animation.addStatusListener(_onStatusChanged);
    }
  }

  @override
  void dispose() {
    if (_timingHookAttached) {
      SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
      _timingHookAttached = false;
    }
    widget.animation.removeListener(_syncBackdrop);
    widget.animation.removeStatusListener(_onStatusChanged);
    _dragY.removeListener(_syncBackdrop);
    _snapController.removeListener(_onSnapTick);
    _snapController.dispose();
    _dragY.dispose();
    final backdrop = widget.backdrop;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (backdrop.progress.value > 0.0) {
        backdrop.reset();
      }
    });
    super.dispose();
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    if (!mounted) return;
    final active =
        (widget.animation.value > 0.0 && widget.animation.value < 1.0) ||
        _isDragging ||
        _isClosingByDrag;
    if (!active) return;
    for (final timing in timings) {
      final buildMs = timing.buildDuration.inMicroseconds / 1000.0;
      if (buildMs > AppMotion.sheetDebugAutoDowngradeMs &&
          widget.backdrop.quality.value == SheetQuality.high) {
        widget.backdrop.setQuality(SheetQuality.balanced);
        debugPrint(
          '[SheetRise] Auto-selected SheetQuality.balanced '
          '(${buildMs.toStringAsFixed(2)}ms build)',
        );
      } else if (buildMs > AppMotion.sheetDebugFrameBudgetMs) {
        debugPrint(
          '[SheetRise] Frame build exceeded ${AppMotion.sheetDebugFrameBudgetMs}ms: '
          '${buildMs.toStringAsFixed(2)}ms',
        );
      }
    }
  }

  void _syncBackdrop() {
    final eased = _curved.value;
    final height = _screenHeight > 0 ? _screenHeight : 1.0;
    final dragFactor = (1.0 - (_dragY.value / height)).clamp(0.0, 1.0);
    widget.backdrop.setProgress(eased * dragFactor);
  }

  void _onSnapTick() {
    final v = _snapController.value;
    _dragY.value = v < 0 ? 0.0 : v;
  }

  void _onPointerDown(PointerDownEvent event) {
    _dragStartedInTopZone =
        event.localPosition.dy <= AppMotion.sheetDragTopZoneHeight;
    _horizontalRejected = false;
    _lastMoveMicros = event.timeStamp.inMicroseconds;
    _lastVelocity = 0.0;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_isClosingByDrag || _horizontalRejected) return;
    if (!_isDragging) {
      final dx = event.delta.dx.abs();
      final dy = event.delta.dy.abs();
      if (dx > dy && dx > 2.0) {
        _horizontalRejected = true;
        return;
      }
      final canStartFromScroll = _scrollOffset <= 0.5 && event.delta.dy > 0;
      final canStartFromTop = _dragStartedInTopZone && event.delta.dy > 0;
      if (!canStartFromScroll && !canStartFromTop) return;
      _snapController.stop();
      _isDragging = true;
      _lastMoveMicros = event.timeStamp.inMicroseconds;
      _lastVelocity = 0.0;
    }

    final dtMicros = event.timeStamp.inMicroseconds - _lastMoveMicros;
    if (dtMicros > 0) {
      _lastVelocity = (event.delta.dy * 1000000.0) / dtMicros;
    }
    _lastMoveMicros = event.timeStamp.inMicroseconds;

    final next = _dragY.value + event.delta.dy;
    _dragY.value = next < 0 ? 0.0 : next;
  }

  void _onPointerEnd() {
    if (!_isDragging || _isClosingByDrag) return;
    _isDragging = false;

    final height = MediaQuery.sizeOf(context).height;
    final dragRatio = height > 0 ? _dragY.value / height : 0.0;
    final shouldClose =
        dragRatio >= AppMotion.sheetDismissThreshold ||
        _lastVelocity >= AppMotion.sheetDismissVelocity;

    if (shouldClose) {
      _isClosingByDrag = true;
      try {
        HapticFeedback.lightImpact();
      } catch (_) {
        // Guard platforms/tests without haptic hardware support.
      }
      final sim = SpringSimulation(
        AppMotion.sheetDismissSpring,
        _dragY.value,
        height,
        _lastVelocity,
      );
      _snapController.animateWith(sim).whenComplete(() {
        if (!mounted) return;
        widget.backdrop.reset();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
      return;
    }

    final sim = SpringSimulation(
      AppMotion.sheetDismissSpring,
      _dragY.value,
      0.0,
      _lastVelocity,
    );
    _snapController.animateWith(sim);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = _screenHeight;
    final topPadding = _topPadding;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        _scrollOffset = n.metrics.pixels;
        return false;
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: (_) => _onPointerEnd(),
        onPointerCancel: (_) => _onPointerEnd(),
        child: SlideTransition(
          position: _slideAnim,
          child: AnimatedBuilder(
            animation: Listenable.merge([_curved, _dragY]),
            child: _scopedChild,
            builder: (context, inner) {
              final t = _curved.value;
              final drag = _dragY.value;
              final morphFraction = t <= AppMotion.sheetRadiusMorphStart
                  ? 0.0
                  : ((t - AppMotion.sheetRadiusMorphStart) /
                            (1.0 - AppMotion.sheetRadiusMorphStart))
                        .clamp(0.0, 1.0);
              final routeRadius =
                  AppMotion.sheetTopRadius * (1.0 - morphFraction);
              final dragRadius = screenHeight > 0
                  ? (drag / (screenHeight * AppMotion.sheetDismissThreshold))
                            .clamp(0.0, 1.0) *
                        AppMotion.sheetTopRadius
                  : 0.0;
              final radius = routeRadius > dragRadius
                  ? routeRadius
                  : dragRadius;

              return Transform.translate(
                offset: Offset(0, drag),
                child: ClipRRect(
                  clipBehavior: Clip.hardEdge,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(radius),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      inner!,
                      Positioned(
                        top: topPadding + AppMotion.sheetGrabHandleTopOffset,
                        left: 0,
                        right: 0,
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: Center(
                              child: FadeTransition(
                                opacity: _handleOpacity,
                                child: DecoratedBox(
                                  key: const ValueKey('sheet-rise-grab-handle'),
                                  decoration: BoxDecoration(
                                    color: AppColors.textQuiet.withValues(
                                      alpha: AppMotion.sheetGrabHandleOpacity,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppMotion.sheetGrabHandleHeight / 2,
                                    ),
                                  ),
                                  child: const SizedBox(
                                    width: AppMotion.sheetGrabHandleWidth,
                                    height: AppMotion.sheetGrabHandleHeight,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Uses [AppMotion.sheetCurve] forward and its mirror when closing from fully
/// open (`t == 1.0`). When interrupted mid-open, keeps the forward curve so
/// the visual position has mathematically zero jump on reversal.
class _SheetCurvedAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _SheetCurvedAnimation(this._parent);

  final Animation<double> _parent;
  bool useMirroredClose = false;

  @override
  Animation<double> get parent => _parent;

  @override
  double get value {
    final raw = _parent.value.clamp(0.0, 1.0);
    final curve =
        (useMirroredClose && _parent.status == AnimationStatus.reverse)
        ? AppMotion.sheetCurve.flipped
        : AppMotion.sheetCurve;
    return curve.transform(raw);
  }
}

class _SheetSlideAnimation extends Animation<Offset>
    with AnimationWithParentMixin<double> {
  _SheetSlideAnimation(this._curved);

  final Animation<double> _curved;

  @override
  Animation<double> get parent => _curved;

  @override
  Offset get value => Offset(0.0, 1.0 - _curved.value);
}

/// Appears at `t > 0.6`, peaks around `t = 0.8`, and fades out completely by
/// `t = 1.0` so no handle overlays the settled destination page.
class _GrabHandleOpacityAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _GrabHandleOpacityAnimation(this._curved);

  final Animation<double> _curved;

  @override
  Animation<double> get parent => _curved;

  @override
  double get value {
    final t = _curved.value;
    if (t <= AppMotion.sheetGrabHandleStart || t >= 1.0) return 0.0;
    const mid = (AppMotion.sheetGrabHandleStart + 1.0) / 2.0;
    if (t <= mid) {
      return ((t - AppMotion.sheetGrabHandleStart) /
              (mid - AppMotion.sheetGrabHandleStart))
          .clamp(0.0, 1.0);
    }
    return ((1.0 - t) / (1.0 - mid)).clamp(0.0, 1.0);
  }
}
