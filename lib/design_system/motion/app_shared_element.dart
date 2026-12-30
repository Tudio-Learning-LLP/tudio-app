import 'package:material_ui/material_ui.dart';

/// Shared-element flight hook built on [Hero] that gracefully becomes a plain
/// widget when `MediaQuery.disableAnimations` is true.
class AppSharedElement extends StatelessWidget {
  const AppSharedElement({
    super.key,
    required this.tag,
    required this.child,
  });

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return Hero(
      tag: tag,
      flightShuttleBuilder:
          (
            flightContext,
            animation,
            flightDirection,
            fromHeroContext,
            toHeroContext,
          ) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: toHeroContext.widget,
            );
          },
      child: child,
    );
  }
}
