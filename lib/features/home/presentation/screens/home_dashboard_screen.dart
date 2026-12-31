import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../design_system/motion/motion.dart';
import '../../../../ui/components/tudio_primary_button.dart';
import '../../../subjects/data/subject_catalog.dart';
import '../../../subjects/presentation/screens/subject_detail_screen.dart';
import '../controllers/home_controller.dart';
import '../widgets/animated_home_hero_character.dart';

/// MagicPath `Home.tsx` / Stitch `05 · Home` dashboard for `newDesign`.
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      context.push(RoutePaths.globalSearch);
    } else {
      context.push(
        '${RoutePaths.searchResults}?q=${Uri.encodeQueryComponent(trimmed)}',
      );
    }
  }

  void _warmUpSubject(
    BuildContext context,
    String slug, {
    String? fallbackIconAsset,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final subject = findSubjectBySlug(slug);
    warmUpSubjectSheet(
      context,
      cacheKey: '$slug:0',
      slug: slug,
      fallbackIconAsset: fallbackIconAsset,
      builder: subject == null
          ? null
          : () => SubjectDetailScreen(
              subject: subject,
              onMockTestsTap: () => router.push(
                '/subjects/${subject.slug}/chapters/1/mock-test',
              ),
              onRevisionMockTestsTap: () => router.push(
                '/subjects/${subject.slug}/chapters/1/mock-test',
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(homeControllerProvider);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      key: const ValueKey('v2-home-screen'),
      backgroundColor: const Color(0xFFFAF9F4),
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          child: summaryAsync.when(
            loading: () => const Center(
              key: ValueKey('v2-home-loading'),
              child: CircularProgressIndicator(),
            ),
            error: (_, _) => Center(
              key: const ValueKey('v2-home-error'),
              child: TudioPrimaryButton(
                label: 'Retry',
                onPressed: () =>
                    ref.read(homeControllerProvider.notifier).refresh(),
              ),
            ),
            data: (summary) => ListView(
              key: const ValueKey('v2-home-data'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(22, 8, 22, 108 + keyboardInset),
              children: [
                const AppStaggerWords(
                  text: 'Study dashboard',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.18,
                    letterSpacing: -1.5,
                    color: Color(0xFF11162A),
                  ),
                ),
                const SizedBox(height: 4),
                const AppReveal(
                  index: 1,
                  child: Text(
                    'Pick up a lesson or explore a subject.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: Color(0xFF4D566A),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppReveal(
                  index: 2,
                  child: _SearchBox(
                    controller: _searchController,
                    onSubmitted: _onSearch,
                  ),
                ),
                const SizedBox(height: 16),
                AppReveal(
                  index: 3,
                  child: AppPressable(
                    child: _ContinueLearningHero(
                      onResume: () =>
                          context.push('/subjects/physics/chapters/2/play'),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Explore subjects',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: Color(0xFF11162A),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => context.go(RoutePaths.learn),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'View all',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF153DCB),
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward,
                              size: 14,
                              color: Color(0xFF153DCB),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppTilt(
                        maxDegrees: 3.0,
                        child: AppPressable(
                          child: _SubjectGridCard(
                            title: 'Mathematics',
                            subtitle: 'Algebra & Geometry',
                            icon: Icons.calculate_outlined,
                            badgeColor: const Color(0xFFE8EEFF),
                            iconColor: const Color(0xFF203DB7),
                            onPointerDown: () => _warmUpSubject(
                              context,
                              'mathematics',
                              fallbackIconAsset:
                                  'assets/images/subjects/subject_math.png',
                            ),
                            onTap: () => context.push('/subjects/mathematics'),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppTilt(
                        maxDegrees: 3.0,
                        child: AppPressable(
                          child: _SubjectGridCard(
                            title: 'Physics',
                            subtitle: 'Waves & Optics',
                            icon: Icons.science_outlined,
                            badgeColor: const Color(0xFFF0EBFF),
                            iconColor: const Color(0xFF543A9C),
                            onPointerDown: () =>
                                _warmUpSubject(context, 'physics'),
                            onTap: () => context.push('/subjects/physics'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppTilt(
                        maxDegrees: 3.0,
                        child: AppPressable(
                          child: _SubjectGridCard(
                            title: 'Chemistry',
                            subtitle: 'Periodic Table & Mole',
                            icon: Icons.biotech_outlined,
                            badgeColor: const Color(0xFFFFF0D9),
                            iconColor: const Color(0xFF814815),
                            onPointerDown: () => _warmUpSubject(
                              context,
                              'chemistry',
                              fallbackIconAsset: 'assets/images/subjects/subject_chemistry.png',
                            ),
                            onTap: () => context.push('/subjects/chemistry'),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppTilt(
                        maxDegrees: 3.0,
                        child: AppPressable(
                          child: _SubjectGridCard(
                            title: 'Biology',
                            subtitle: 'Genetics & Cells',
                            icon: Icons.eco_outlined,
                            badgeColor: const Color(0xFFE2F3E9),
                            iconColor: const Color(0xFF186148),
                            onPointerDown: () => _warmUpSubject(
                              context,
                              'biology',
                              fallbackIconAsset:
                                  'assets/images/subjects/subject_biology.png',
                            ),
                            onTap: () => context.push('/subjects/biology'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppReveal(
                  index: 6,
                  child: AppPressable(
                    child: _DailyGkBanner(
                      onTap: () => context.push(RoutePaths.gkDetail),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE4E5E0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: Color(0xFF153DCB)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF11162A),
              ),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                hintText: 'Search subjects, chapters or lessons',
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4D566A),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueLearningHero extends StatelessWidget {
  const _ContinueLearningHero({required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 185),
      padding: const EdgeInsets.fromLTRB(17, 16, 12, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF153DCB),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CONTINUE LEARNING',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.05,
                    color: Color(0xFFDBE4FF),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Magnetic Effect\nof Current',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    letterSpacing: -0.48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Physics · Meera Teacher · Voice 1',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE5EBFF),
                  ),
                ),
                const SizedBox(height: 14),
                AppMagnetic(
                  maxDriftPx: 4.0,
                  child: AppRipplePulse(
                    color: const Color(0xFF11162A),
                    maxOpacity: 0.18,
                    child: AppShine(
                      borderRadius: 15,
                      child: Material(
                        color: const Color(0xFFD1FA55),
                        borderRadius: BorderRadius.circular(15),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: onResume,
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 19,
                                  height: 19,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF11162A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow,
                                    size: 13,
                                    color: Color(0xFFD1FA55),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                const Text(
                                  'Resume lesson',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF11162A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const AnimatedHomeHeroCharacter(
            key: ValueKey('v2-home-illustration'),
          ),
        ],
      ),
    );
  }
}

class _SubjectGridCard extends StatelessWidget {
  const _SubjectGridCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badgeColor,
    required this.iconColor,
    required this.onTap,
    this.onPointerDown,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color badgeColor;
  final Color iconColor;
  final VoidCallback onTap;
  final VoidCallback? onPointerDown;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: onPointerDown != null ? (_) => onPointerDown!() : null,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE4E5E0)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 31,
                  height: 31,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF11162A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4D566A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyGkBanner extends StatelessWidget {
  const _DailyGkBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEF3E2),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFDFEBC6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  size: 20,
                  color: Color(0xFF304821),
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily GK challenge',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF11162A),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'A little knowledge every day',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4D566A),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                size: 18,
                color: Color(0xFF304821),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
