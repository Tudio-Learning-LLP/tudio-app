import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Cross-fade + subtle upward slide transition for tab-body switching while
/// keeping headers, hero cards, and progress bars completely still.
class AppTabIndicatorMotion extends StatelessWidget {
  const AppTabIndicatorMotion({
    super.key,
    required this.child,
    this.duration = AppMotion.base,
    this.slideOffsetPx = 8.0,
  });

  final Widget child;
  final Duration duration;
  final double slideOffsetPx;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) return child;

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: AppMotion.emphasized,
      switchOutCurve: AppMotion.exit,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (context, inner) => Transform.translate(
              offset: Offset(0, (1.0 - animation.value) * slideOffsetPx),
              child: inner,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
