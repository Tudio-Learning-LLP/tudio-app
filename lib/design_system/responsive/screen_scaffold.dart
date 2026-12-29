import 'package:material_ui/material_ui.dart';

import 'responsive_metrics.dart';

/// Shared safe-area-aware, centered max-width (`<= 430 px`) page scaffold with
/// keyboard-on-drag dismissal and optional docked bottom CTA with fade.
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.backgroundColor,
    required this.body,
    this.bottomDock,
    this.bottomDockHeight = 0,
    this.resizeToAvoidBottomInset = true,
    this.safeAreaTop = true,
    this.safeAreaBottom = true,
    this.showDockFade = true,
    this.scrollDismissKeyboard = true,
  });

  final Color backgroundColor;
  final Widget body;
  final Widget? bottomDock;
  final double bottomDockHeight;
  final bool resizeToAvoidBottomInset;
  final bool safeAreaTop;
  final bool safeAreaBottom;
  final bool showDockFade;
  final bool scrollDismissKeyboard;

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final centeredContent = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ResponsiveMetrics.maxContentWidth,
        ),
        child: SizedBox(width: metrics.contentWidth, child: body),
      ),
    );

    final content = Stack(
      children: [
        SafeArea(
          top: safeAreaTop,
          bottom: safeAreaBottom && bottomDock == null,
          child: centeredContent,
        ),
        if (bottomDock != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showDockFade)
                  IgnorePointer(
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            backgroundColor.withValues(alpha: 0),
                            backgroundColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                ColoredBox(
                  color: backgroundColor,
                  child: SafeArea(
                    top: false,
                    bottom: safeAreaBottom,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: ResponsiveMetrics.maxContentWidth,
                        ),
                        child: bottomDock!,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: scrollDismissKeyboard
          ? NotificationListener<ScrollStartNotification>(
              onNotification: (notification) {
                if (notification.dragDetails != null) {
                  FocusManager.instance.primaryFocus?.unfocus();
                }
                return false;
              },
              child: content,
            )
          : content,
    );
  }
}
