import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_guards.dart';
import '../../../../app/router/route_names.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../controllers/personal_setup_controller.dart';

/// MagicPath `Frame04AcademicSetup` / Stitch `04 · Academic Setup` screen
/// for the `newDesign` variant.
class AcademicSetupScreen extends ConsumerWidget {
  const AcademicSetupScreen({super.key});

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.onboardingGender);
    }
  }

  void _onStartLearning(BuildContext context, WidgetRef ref) {
    final currentGuard = ref.read(routeGuardStateProvider);
    ref
        .read(routeGuardStateProvider.notifier)
        .setState(
          RouteGuardState(
            authStatus: currentGuard.authStatus,
            onboardingStatus: OnboardingStatus.completed,
            entitlementStatus: currentGuard.entitlementStatus,
          ),
        );
    context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setupState = ref.watch(personalSetupProvider);
    final controller = ref.read(personalSetupProvider.notifier);
    final selectedSyllabus = setupState.syllabus ?? syllabusKerala;
    final selectedClass = setupState.classLevel ?? 10;

    return Scaffold(
      key: const ValueKey('v2-academic-setup-screen'),
      backgroundColor: const Color(0xFFFFFDF4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Column(
                children: [
                  TudioBackTopBar(
                    title: 'Set up your profile',
                    trailingBadge: 'STEP 2 / 2',
                    onBack: () => _onBack(context),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF245BF5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF245BF5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 19, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 154),
                        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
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
                                  Container(
                                    height: 30,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'YOUR CURRICULUM',
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF101323),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Choose your\nlearning path',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      height: 1.08,
                                      letterSpacing: -1.0,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Personalize your study experience.',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Image.asset(
                              'assets/illustrations/academic_path.png',
                              key: const ValueKey('v2-academic-illustration'),
                              width: 108,
                              height: 108,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 19),
                      const Text(
                        'Syllabus',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _SyllabusOptionCard(
                        title: 'Kerala State Syllabus',
                        subtitle: 'SCERT · English & Malayalam medium',
                        isSelected: selectedSyllabus == syllabusKerala,
                        onTap: () => controller.setSyllabus(syllabusKerala),
                      ),
                      const SizedBox(height: 10),
                      _SyllabusOptionCard(
                        title: 'Tamil Nadu State Board',
                        subtitle: 'Samacheer Kalvi · Tamil & English Medium',
                        isSelected: selectedSyllabus == syllabusTamilNadu,
                        onTap: () => controller.setSyllabus(syllabusTamilNadu),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Select your class',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final level in [8, 9, 10])
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: level == 10 ? 0 : 10,
                                ),
                                child: _ClassTile(
                                  classNumber: level,
                                  isSelected: selectedClass == level,
                                  onTap: () => controller.setClassLevel(level),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 110,
                            child: _ClassTile(
                              classNumber: 11,
                              isSelected: selectedClass == 11,
                              onTap: () => controller.setClassLevel(11),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 110,
                            child: _ClassTile(
                              classNumber: 12,
                              isSelected: selectedClass == 12,
                              onTap: () => controller.setClassLevel(12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: Material(
                  color: const Color(0xFFCDFA46),
                  borderRadius: BorderRadius.circular(27),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(27),
                    onTap: () => _onStartLearning(context, ref),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            'Start learning',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF101323),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Icon(
                              Icons.arrow_forward,
                              size: 20,
                              color: Color(0xFF101323),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SyllabusOptionCard extends StatelessWidget {
  const _SyllabusOptionCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFFE9EEFF) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(23),
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: Color(0xFFDEDFD8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: isSelected ? 80 : 66),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF073DD0)
                        : const Color(0xFFEEEFF9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isSelected ? Icons.check : Icons.menu_book_outlined,
                    size: 18,
                    color: isSelected ? Colors.white : const Color(0xFF101323),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isSelected) ...[
                        const Text(
                          'SELECTED',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF101323),
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: isSelected ? 17 : 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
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
          ),
        ),
      ),
    );
  }
}

class _ClassTile extends StatelessWidget {
  const _ClassTile({
    required this.classNumber,
    required this.isSelected,
    required this.onTap,
  });

  final int classNumber;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFF153DCB) : const Color(0xFFEAF1FF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? const Color(0xFF102450) : const Color(0xFFDFE7F3),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 84,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'CLASS',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF102450),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$classNumber',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -1.0,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF102450),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 9,
                  right: 9,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 12,
                      color: Color(0xFF101323),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
