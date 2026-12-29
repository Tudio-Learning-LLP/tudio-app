import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Pointer-driven 3D tilt wrapper (max [maxDegrees], perspective `0.0012`) with
/// a subtle moving specular highlight clipped to the card's border radius.
///
/// Uses [Listener] so the child's own `onTap` / ripple fire untouched.
class AppTilt extends StatefulWidget {
  const AppTilt({
    super.key,
    required this.child,
    this.maxDegrees = 6.0,
    this.borderRadius = 16.0,
    this.highlightOpacity = 0.12,
  });

  final Widget child;
  final double maxDegrees;
  final double borderRadius;
  final double highlightOpacity;

  @override
  State<AppTilt> createState() => _AppTiltState();
}

class _AppTiltState extends State<AppTilt> {
  Offset _normalized = Offset.zero;
  bool _active = false;

  void _updatePointer(Offset localPos, Size size) {
    if (size.isEmpty) return;
    final nx = ((localPos.dx / size.width) * 2.0 - 1.0).clamp(-1.0, 1.0);
    final ny = ((localPos.dy / size.height) * 2.0 - 1.0).clamp(-1.0, 1.0);
    setState(() {
      _normalized = Offset(nx, ny);
      _active = true;
    });
  }

  void _reset() {
    if (!_active && _normalized == Offset.zero) return;
    setState(() {
      _normalized = Offset.zero;
      _active = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    final maxRad = widget.maxDegrees * math.pi / 180.0;
    final targetRx = -_normalized.dy * maxRad;
    final targetRy = _normalized.dx * maxRad;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) => _updatePointer(
            e.localPosition,
            context.size ?? Size.zero,
          ),
          onPointerMove: (e) => _updatePointer(
            e.localPosition,
            context.size ?? Size.zero,
          ),
          onPointerUp: (_) => _reset(),
          onPointerCancel: (_) => _reset(),
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(begin: Offset.zero, end: Offset(targetRx, targetRy)),
            duration: AppMotion.fast,
            curve: AppMotion.standard,
            builder: (context, rot, child) {
              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(rot.dx)
                ..rotateY(rot.dy);
              return Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: Stack(
                    fit: StackFit.passthrough,
                    children: [
                      child!,
                      if (_active)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: Alignment(
                                    _normalized.dx,
                                    _normalized.dy,
                                  ),
                                  radius: 0.9,
                                  colors: [
                                    Colors.white.withValues(
                                      alpha: widget.highlightOpacity,
                                    ),
                                    Colors.white.withValues(alpha: 0),
                                  ],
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
            child: widget.child,
          ),
        );
      },
    );
  }
}
