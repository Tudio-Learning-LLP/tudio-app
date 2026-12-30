import 'package:material_ui/material_ui.dart';

/// Scroll-linked vertical parallax wrapper (transform-only, zero relayout).
class AppParallax extends StatelessWidget {
  const AppParallax({
    super.key,
    required this.scrollOffset,
    required this.child,
    this.factor = 0.20,
    this.maxOffsetPx = 24.0,
  });

  final double scrollOffset;
  final Widget child;
  final double factor;
  final double maxOffsetPx;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final dy = (scrollOffset * factor).clamp(-maxOffsetPx, maxOffsetPx);
    return Transform.translate(offset: Offset(0, dy), child: child);
  }
}
