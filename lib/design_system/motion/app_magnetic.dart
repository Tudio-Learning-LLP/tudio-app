import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Magnetic touch drift wrapper: pulls a button or icon up to [maxDriftPx]
/// (`6 px`) toward the finger while pressed and springs back on release.
class AppMagnetic extends StatefulWidget {
  const AppMagnetic({
    super.key,
    required this.child,
    this.maxDriftPx = 6.0,
  });

  final Widget child;
  final double maxDriftPx;

  @override
  State<AppMagnetic> createState() => _AppMagneticState();
}

class _AppMagneticState extends State<AppMagnetic> {
  Offset _drift = Offset.zero;

  void _update(Offset localPos) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    final dx =
        (((localPos.dx / size.width) * 2.0 - 1.0) * widget.maxDriftPx).clamp(
          -widget.maxDriftPx,
          widget.maxDriftPx,
        );
    final dy =
        (((localPos.dy / size.height) * 2.0 - 1.0) * widget.maxDriftPx).clamp(
          -widget.maxDriftPx,
          widget.maxDriftPx,
        );
    setState(() => _drift = Offset(dx, dy));
  }

  void _reset() {
    if (_drift == Offset.zero) return;
    setState(() => _drift = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _update(e.localPosition),
      onPointerMove: (e) => _update(e.localPosition),
      onPointerUp: (_) => _reset(),
      onPointerCancel: (_) => _reset(),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(begin: Offset.zero, end: _drift),
        duration: AppMotion.fast,
        curve: AppMotion.emphasized,
        builder: (context, offset, child) =>
            Transform.translate(offset: offset, child: child),
        child: widget.child,
      ),
    );
  }
}
