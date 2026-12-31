import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/motion/motion.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/components/tudio_navigation_bars.dart';
import '../../ui/tokens/tudio_colors.dart';
import '../../ui/tokens/tudio_spacing.dart';
import 'route_names.dart';

/// Floating pill bottom navigation shell for `newDesign`
/// (Stitch project `10211027291994324882` — "Kerala Study App").
///
/// 3-tab visual order: Home (0), Learn (1), Profile (4).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SheetRiseBackdrop(
      child: Scaffold(
        key: const ValueKey('shell-v2'),
        backgroundColor: TudioColors.surface,
        // Prevent nested shell Scaffold from double-resizing or lifting the
        // bottom nav dock above the keyboard when a search field is focused.
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
                child: TudioShellTopBar(
                  onNotificationsTap: () =>
                      context.push(RoutePaths.notifications),
                ),
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: navigationShell,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.fromLTRB(
            TudioSpacing.pageX,
            TudioSpacing.sm,
            TudioSpacing.pageX,
            bottomInset > 0 ? bottomInset : TudioSpacing.md,
          ),
          child: TudioBottomNavBar(
            selectedBranchIndex: navigationShell.currentIndex,
            onSelected: (branchIndex) {
              navigationShell.goBranch(
                branchIndex,
                initialLocation: branchIndex == navigationShell.currentIndex,
              );
            },
            items: [
              TudioBottomNavItem(
                icon: Icons.home_rounded,
                label: l10n.navHome,
                branchIndex: 0,
              ),
              TudioBottomNavItem(
                icon: Icons.menu_book_rounded,
                label: l10n.navLearn,
                branchIndex: 1,
              ),
              TudioBottomNavItem(
                icon: Icons.person_rounded,
                label: l10n.navProfile,
                branchIndex: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Smooth horizontal `PageView` slider for bottom-navigation shell tabs in
/// both `old` (5 tabs) and `newDesign` (4 tabs) while keeping each branch alive.
class ShellSliderBody extends StatefulWidget {
  const ShellSliderBody({
    super.key,
    required this.currentIndex,
    required this.branchOrder,
    required this.children,
  });

  final int currentIndex;
  final List<int> branchOrder;
  final List<Widget> children;

  @override
  State<ShellSliderBody> createState() => _ShellSliderBodyState();
}

class _ShellSliderBodyState extends State<ShellSliderBody> {
  late PageController _pageController;

  int _pageIndexFor(int branchIndex) {
    final idx = widget.branchOrder.indexOf(branchIndex);
    return idx >= 0 ? idx : 0;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _pageIndexFor(widget.currentIndex),
    );
  }

  @override
  void didUpdateWidget(covariant ShellSliderBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextPage = _pageIndexFor(widget.currentIndex);
    if (oldWidget.branchOrder.length != widget.branchOrder.length) {
      _pageController.dispose();
      _pageController = PageController(initialPage: nextPage);
      return;
    }
    if (oldWidget.currentIndex != widget.currentIndex &&
        _pageController.hasClients) {
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final branchIndex in widget.branchOrder)
          _KeepAliveShellPage(child: widget.children[branchIndex]),
      ],
    );
  }
}

class _KeepAliveShellPage extends StatefulWidget {
  const _KeepAliveShellPage({required this.child});

  final Widget child;

  @override
  State<_KeepAliveShellPage> createState() => _KeepAliveShellPageState();
}

class _KeepAliveShellPageState extends State<_KeepAliveShellPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
