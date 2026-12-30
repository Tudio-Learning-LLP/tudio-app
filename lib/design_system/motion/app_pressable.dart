import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Press feedback wrapper that scales down to [AppMotion.pressScale] (`0.97`)
/// with a subtle opacity dip without altering child size, hit area, or ripple.
///
/// Uses [Listener] so the child's own `onTap` / `InkWell` fires untouched.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.enableHaptics = true,
    this.scale = AppMotion.pressScale,
    this.pressedOpacity = AppMotion.pressOpacity,
  });

  final Widget child;
  final bool enableHaptics;
  final double scale;
  final double pressedOpacity;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  void _triggerHaptic() {
    if (!widget.enableHaptics) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {
      // Guard platforms/tests without haptic hardware support.
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) return widget.child;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _setPressed(true);
        _triggerHaptic();
      },
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        child: AnimatedOpacity(
          opacity: _pressed ? widget.pressedOpacity : 1.0,
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          child: widget.child,
        ),
      ),
    );
  }
}
