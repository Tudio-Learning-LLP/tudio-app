import 'package:material_ui/material_ui.dart';

/// Smooth slide-and-fade entrance for the inner scrollable content of the V2
/// setup screens while the shared header and bottom CTA stay anchored.
class TudioSetupContentEntrance extends StatefulWidget {
  const TudioSetupContentEntrance({
    super.key,
    required this.child,
    this.suppress = false,
  });

  final Widget child;
  final bool suppress;

  @override
  State<TudioSetupContentEntrance> createState() =>
      _V2SetupContentEntranceState();
}

class _V2SetupContentEntranceState extends State<TudioSetupContentEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _fade;
  Animation<Offset>? _slide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.suppress || MediaQuery.disableAnimationsOf(context)) {
      _controller?.dispose();
      _controller = null;
      _fade = null;
      _slide = null;
      return;
    }
    if (_controller == null) {
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
      );
      final curved = CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutCubic,
      );
      _fade = curved;
      _slide = Tween<Offset>(
        begin: const Offset(0.14, 0),
        end: Offset.zero,
      ).animate(curved);
      _controller = controller;
      controller.forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = _fade;
    final slide = _slide;
    if (fade == null || slide == null) {
      return widget.child;
    }
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: widget.child),
    );
  }
}
