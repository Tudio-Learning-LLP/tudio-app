import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';
import 'app_spring_builder.dart';

/// Smoothly flowing segmented progress bar fill that animates continuously
/// from the previous end position to the new end using [AppMotion.springSoft].
class AppLiquidFill extends StatelessWidget {
  const AppLiquidFill({
    super.key,
    required this.progress,
    required this.fillColor,
    required this.trackColor,
    this.height = 4.0,
    this.borderRadius = 2.0,
  });

  final double progress;
  final Color fillColor;
  final Color trackColor;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ColoredBox(
          color: trackColor,
          child: AppSpringBuilder(
            target: target,
            initialValue: target,
            spring: AppMotion.springSoft,
            builder: (context, value, _) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value.clamp(0.0, 1.0),
                heightFactor: 1.0,
                child: ColoredBox(color: fillColor),
              );
            },
          ),
        ),
      ),
    );
  }
}
