import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/components/app_feedback_states.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../controllers/daily_gk_controller.dart';
import '../widgets/choose_interests_sheet.dart';

/// MagicPath `Frame14DailyGK` / Stitch `14 · Daily GK` screen for
/// the `newDesign` variant.
class DailyGkScreen extends ConsumerStatefulWidget {
  const DailyGkScreen({super.key, this.showBackBar = false});

  final bool showBackBar;

  @override
  ConsumerState<DailyGkScreen> createState() => _DailyGkScreenState();
}

class _DailyGkScreenState extends ConsumerState<DailyGkScreen> {
  Set<String> _selectedInterests = const {'Science', 'Space'};

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dailyGkControllerProvider.notifier).load());
  }

  Future<void> _openInterestsSheet() async {
    final result = await showChooseInterestsSheet(
      context,
      initialSelected: _selectedInterests,
    );
    if (result != null && mounted) {
      setState(() => _selectedInterests = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final flags = ref.watch(featureFlagsProvider);
    final gkState = ref.watch(dailyGkControllerProvider);
    final controller = ref.read(dailyGkControllerProvider.notifier);

    return Scaffold(
      key: const ValueKey('v2-daily-gk-screen'),
      backgroundColor: const Color(0xFFFAF9F4),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.showBackBar)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
                child: TudioBackTopBar(
                  title: 'Daily GK',
                  onBack: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(RoutePaths.home);
                    }
                  },
                  trailingWidget: Material(
                    color: const Color(0xFFE8EFFF),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: _openInterestsSheet,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 15,
                              color: Color(0xFF073DD0),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Interests',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF073DD0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
                child: TudioShellTopBar(
                  onNotificationsTap: () =>
                      context.push(RoutePaths.notifications),
                ),
              ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    22,
                    12,
                    22,
                    widget.showBackBar ? 32 : 108,
                  ),
                  children: [
                    if (!widget.showBackBar) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Daily GK',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF101323),
                            ),
                          ),
                          Material(
                            color: const Color(0xFFE8EFFF),
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: _openInterestsSheet,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.tune_rounded,
                                      size: 15,
                                      color: Color(0xFF073DD0),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Interests',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF073DD0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    Container(
                      constraints: const BoxConstraints(minHeight: 112),
                      padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF153DCB),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Today’s GK',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    height: 1.18,
                                    letterSpacing: -1.0,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'One new thing to learn today.',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Image.asset(
                            'assets/illustrations/daily_gk_globe.png',
                            key: const ValueKey('v2-daily-gk-hero-image'),
                            width: 96,
                            height: 96,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (!flags.dailyGk)
                      AppEmptyState(message: l10n.gkUnavailableMessage)
                    else if (gkState.isLoading)
                      const Column(
                        children: [
                          AppLoadingSkeleton(height: 230),
                          SizedBox(height: 14),
                          AppLoadingSkeleton(height: 100),
                        ],
                      )
                    else if (gkState.errorMessage != null &&
                        gkState.items.isEmpty)
                      AppErrorState(
                        message: gkState.errorMessage!,
                        onRetry: controller.load,
                      )
                    else if (gkState.items.isEmpty)
                      AppEmptyState(message: l10n.gkEmptyMessage)
                    else ...[
                      _EditorialCard(
                        readMinutes: gkState.items.first.readMinutes,
                        title: gkState.items.first.title,
                        summary: gkState.items.first.summary,
                        imageAsset: gkState.items.first.imageAsset,
                        onTap: () => context.push(RoutePaths.gkDetail),
                      ),
                      if (gkState.items.first.takeaway.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF5FE),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'KEY TAKEAWAY',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF073DD0),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                gkState.items.first.takeaway,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  height: 1.35,
                                  color: Color(0xFF101323),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialCard extends StatelessWidget {
  const _EditorialCard({
    required this.readMinutes,
    required this.title,
    required this.summary,
    required this.imageAsset,
    required this.onTap,
  });

  final int readMinutes;
  final String title;
  final String summary;
  final String? imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(21),
        side: const BorderSide(color: Color(0xFFDFE7F3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 220,
              width: double.infinity,
              color: const Color(0xFFDDDDDD),
              child: imageAsset != null
                  ? Image.asset(
                      imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(
                          Icons.landscape_outlined,
                          size: 48,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    )
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 18, 19, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$readMinutes MIN READ',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF245BF5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: Color(0xFF101B35),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    summary,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: Color(0xFF101B35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
