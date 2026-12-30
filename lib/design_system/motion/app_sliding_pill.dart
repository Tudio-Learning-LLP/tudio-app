import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';
import 'app_spring_builder.dart';

/// Shared pill indicator that glides smoothly between [slotCount] equal slots
/// with a subtle stretch-and-settle (`~10%` wider mid-flight) driven by
/// [AppMotion.springSnappy].
///
/// Designed to sit **behind** existing tab/segment labels without changing
/// their appearance at rest.
class AppSlidingPill extends StatelessWidget {
  const AppSlidingPill({
    super.key,
    required this.slotCount,
    required this.selectedIndex,
    required this.color,
    this.borderRadius = 999,
    this.stretchFactor = 0.10,
    this.padding = EdgeInsets.zero,
  });

  final int slotCount;
  final int selectedIndex;
  final Color color;
  final double borderRadius;
  final double stretchFactor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    assert(slotCount >= 2, 'AppSlidingPill requires at least 2 slots');
    final clampedIndex = selectedIndex.clamp(0, slotCount - 1).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final innerWidth = math.max(
          0.0,
          constraints.maxWidth - padding.horizontal,
        );
        final innerHeight = math.max(
          0.0,
          constraints.maxHeight - padding.vertical,
        );
        final slotWidth = innerWidth / slotCount;

        return Padding(
          padding: padding,
          child: AppSpringBuilder(
            target: clampedIndex,
            builder: (context, value, _) {
              final distFromRest = (clampedIndex - value).abs().clamp(0.0, 1.0);
              final stretch = math.sin(distFromRest * math.pi) * stretchFactor;
              final width = slotWidth * (1.0 + stretch);
              final centerX = (value + 0.5) * slotWidth;
              final left = (centerX - width / 2.0)
                  .clamp(0.0, math.max(0.0, innerWidth - width))
                  .toDouble();

              return Stack(
                children: [
                  Positioned(
                    left: left,
                    top: 0,
                    width: width,
                    height: innerHeight,
                    child: DecoratedBox(
                      key: const ValueKey('app-sliding-pill'),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(borderRadius),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
