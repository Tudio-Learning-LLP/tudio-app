import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/motion/motion.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../authentication/presentation/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';

/// MagicPath `Frame15Profile` / Stitch `15 · Profile` screen for `newDesign`.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final isRemote = ref.read(apiModeProvider).isRemote;
      final hasProfile = ref.read(profileControllerProvider).profile != null;
      if (isRemote && !hasProfile) {
        ref.read(profileControllerProvider.notifier).loadMe();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final isRemote = ref.watch(apiModeProvider).isRemote;
    final profile = profileState.profile;
    final rawName = (profile?.name ?? '').trim();
    final fullName = rawName.isEmpty ? 'Ananya Krishnan' : rawName;
    final nameParts = fullName.split(RegExp(r'\s+'));
    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    final classLevel = profile?.classLevel ?? 10;

    return Scaffold(
      key: const ValueKey('v2-profile-screen'),
      backgroundColor: const Color(0xFFFFFDF4),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 108),
          children: [
            SizedBox(
              height: 196,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Image.asset(
                        'assets/illustrations/profile_backdrop.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Image.asset(
                      'assets/illustrations/profile_avatar.png',
                      height: 145,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.person_rounded,
                        size: 84,
                        color: Color(0xFF073DD0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'CLASS $classLevel · KERALA SCERT',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF073DD0),
              ),
            ),
            const SizedBox(height: 2),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: lastName.isEmpty ? firstName : '$firstName ',
                    style: const TextStyle(color: Color(0xFF101323)),
                  ),
                  if (lastName.isNotEmpty)
                    TextSpan(
                      text: lastName,
                      style: const TextStyle(color: Color(0xFF073DD0)),
                    ),
                ],
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 35,
                fontWeight: FontWeight.w900,
                height: 1.2,
                letterSpacing: -1.3,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Academic year 2026–27',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4D566A),
              ),
            ),
            if (isRemote && profileState.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                profileState.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.errorInk,
                ),
              ),
            ],
            const SizedBox(height: 18),
            const Divider(height: 1, thickness: 1, color: Color(0xFFDEDFD8)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EEFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 20,
                          color: Color(0xFF203DB7),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kerala State Syllabus · SSLC',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                color: Color(0xFF101323),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Class $classLevel',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4D566A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFDEDFD8),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Course validity',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF101B35),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Access ends 31 March 2027',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4A5A74),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 72,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5F5B2),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF102450),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppPressable(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Progress summary ready to share.'),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCDFA46),
                          foregroundColor: const Color(0xFF101323),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text(
                          'Share Progress',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Preferences',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF101323),
              ),
            ),
            const SizedBox(height: 4),
            _PreferenceRow(
              icon: Icons.history_rounded,
              iconBg: const Color(0xFFE8EEFF),
              iconColor: const Color(0xFF203DB7),
              label: 'Revision history',
              onTap: () => context.push(RoutePaths.revisionDashboard),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFDEDFD8)),
            _PreferenceRow(
              icon: Icons.download_rounded,
              iconBg: const Color(0xFFE2F3E9),
              iconColor: const Color(0xFF186148),
              label: 'Downloaded lessons',
              onTap: () => context.push(RoutePaths.downloads),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFDEDFD8)),
            _PreferenceRow(
              icon: Icons.language_rounded,
              iconBg: const Color(0xFFF0EBFF),
              iconColor: const Color(0xFF543A9C),
              label: 'Language preferences (ML / EN)',
              onTap: () => context.push(RoutePaths.languageSettings),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFDEDFD8)),
            _PreferenceRow(
              icon: Icons.logout_rounded,
              iconBg: const Color(0xFFFFF0D9),
              iconColor: const Color(0xFF814815),
              label: 'Log out',
              onTap: () => ref.read(authControllerProvider.notifier).logout(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            const SizedBox(width: 8),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF101323),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: Color(0xFF101323),
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}
