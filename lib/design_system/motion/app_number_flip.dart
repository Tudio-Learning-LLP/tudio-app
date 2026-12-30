import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Odometer-style digit roll for percents, scores, and counters.
///
/// Each digit rolls vertically on change while the final layout matches plain
/// [Text]. Exposes **only the final string** to [Semantics].
class AppNumberFlip extends StatelessWidget {
  const AppNumberFlip({
    super.key,
    required this.value,
    this.suffix = '',
    this.prefix = '',
    this.style,
    this.duration = const Duration(milliseconds: 280),
  });

  final int value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final fullText = '$prefix$value$suffix';
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(fullText, style: style);
    }

    final digits = value.abs().toString().split('');
    final isNeg = value < 0;

    return Semantics(
      label: fullText,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (prefix.isNotEmpty) Text(prefix, style: style),
          if (isNeg) Text('-', style: style),
          for (var i = 0; i < digits.length; i++)
            _FlipDigit(
              key: ValueKey('digit-pos-${digits.length - i}'),
              digit: digits[i],
              style: style,
              duration: duration,
            ),
          if (suffix.isNotEmpty) Text(suffix, style: style),
        ],
      ),
    );
  }
}

class _FlipDigit extends StatelessWidget {
  const _FlipDigit({
    super.key,
    required this.digit,
    required this.style,
    required this.duration,
  });

  final String digit;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.emphasized,
        switchOutCurve: AppMotion.exit,
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey<String>(digit);
          return FadeTransition(
            opacity: animation,
            child: AnimatedBuilder(
              animation: animation,
              child: child,
              builder: (context, inner) {
                final dy = isIncoming
                    ? (1.0 - animation.value) * 14.0
                    : -(1.0 - animation.value) * 14.0;
                return Transform.translate(
                  offset: Offset(0, dy),
                  child: inner,
                );
              },
            ),
          );
        },
        child: Text(digit, key: ValueKey<String>(digit), style: style),
      ),
    );
  }
}
