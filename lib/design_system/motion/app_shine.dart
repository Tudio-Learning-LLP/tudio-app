import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// One-time diagonal highlight sweep across a button or card (`700 ms`).
///
/// Plays once on first appearance only; never loops. Skipped under reduced
/// motion.
class AppShine extends StatefulWidget {
  const AppShine({
    super.key,
    required this.child,
    this.borderRadius = 999,
    this.duration = AppMotion.shineDuration,
    this.intensity = 0.28,
  });

  final Widget child;
  final double borderRadius;
  final Duration duration;
  final double intensity;

  @override
  State<AppShine> createState() => _AppShineState();
}

class _AppShineState extends State<AppShine>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _started = false;
  bool _skip = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _skip = true;
      return;
    }
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_skip || _controller == null) return widget.child;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller!,
                builder: (context, _) {
                  final p = AppMotion.emphasized.transform(_controller!.value);
                  if (p <= 0.0 || p >= 1.0) return const SizedBox.shrink();
                  final alignX = -1.6 + p * 3.2;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(alignX - 0.5, -1.0),
                        end: Alignment(alignX + 0.5, 1.0),
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: widget.intensity),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
