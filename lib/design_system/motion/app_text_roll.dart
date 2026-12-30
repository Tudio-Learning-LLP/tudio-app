import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Replaces text with a short vertical roll (`220 ms`: old slides up & fades,
/// new rises in). Exposes **only the final text** to [Semantics].
class AppTextRoll extends StatelessWidget {
  const AppTextRoll({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines = 1,
    this.duration = AppMotion.textRollDuration,
    this.slidePx = 10.0,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int maxLines;
  final Duration duration;
  final double slidePx;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: duration,
          switchInCurve: AppMotion.emphasized,
          switchOutCurve: AppMotion.exit,
          transitionBuilder: (child, animation) {
            final isIncoming = child.key == ValueKey<String>(text);
            return FadeTransition(
              opacity: animation,
              child: AnimatedBuilder(
                animation: animation,
                child: child,
                builder: (context, inner) {
                  final offsetY = isIncoming
                      ? (1.0 - animation.value) * slidePx
                      : -(1.0 - animation.value) * slidePx;
                  return Transform.translate(
                    offset: Offset(0, offsetY),
                    child: inner,
                  );
                },
              ),
            );
          },
          child: Text(
            text,
            key: ValueKey<String>(text),
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
