import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Shared `go_router` page transition builders respecting reduced motion and
/// preserving the native iOS interactive back-swipe gesture.
abstract final class AppPageTransitions {
  /// Pushed route transition:
  /// - Reduced motion → instant (`NoTransitionPage`).
  /// - iOS → [MaterialPage] (delegates to native iOS interactive swipe-back).
  /// - Android/other → fade + 24 px horizontal slide-in with outgoing parallax.
  static Page<void> pushed({
    required LocalKey key,
    required Widget child,
    Duration duration = AppMotion.base,
  }) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return MaterialPage<void>(key: key, child: child);
    }

    return CustomTransitionPage<void>(
      key: key,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, inner) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return inner;
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.emphasized,
          reverseCurve: AppMotion.exit,
        );
        final outCurved = CurvedAnimation(
          parent: secondaryAnimation,
          curve: AppMotion.standard,
        );
        return AnimatedBuilder(
          animation: Listenable.merge([curved, outCurved]),
          child: inner,
          builder: (context, c) {
            final inX = (1.0 - curved.value) * AppMotion.activeRouteSlidePx;
            final outX = outCurved.value * AppMotion.routeParallaxOffsetPx;
            final scale =
                AppMotion.activeRouteScaleBegin +
                (1.0 - AppMotion.activeRouteScaleBegin) * curved.value;
            return Opacity(
              opacity: curved.value.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(inX + outX, 0),
                child: Transform.scale(scale: scale, child: c),
              ),
            );
          },
        );
      },
    );
  }

  /// Shell tab transition: quick cross-fade (`160 ms`) with **no slide**,
  /// instant under reduced motion.
  static Page<void> shellTab({
    required LocalKey key,
    required Widget child,
    Duration duration = AppMotion.tabCrossFadeDuration,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      child: child,
      transitionsBuilder: (context, animation, _, inner) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return inner;
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.standard,
        );
        return FadeTransition(opacity: curved, child: inner);
      },
    );
  }
}
