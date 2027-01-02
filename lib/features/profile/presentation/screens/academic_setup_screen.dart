import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_guards.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../data/repositories/remote_reference_repository.dart';
import '../../domain/entities/reference_entities.dart';
import '../controllers/personal_setup_controller.dart';
import '../controllers/profile_controller.dart';

/// MagicPath `Frame04AcademicSetup` / Stitch `04 · Academic Setup` screen
/// for the `newDesign` variant.
class AcademicSetupScreen extends ConsumerStatefulWidget {
  const AcademicSetupScreen({super.key});

  @override
  ConsumerState<AcademicSetupScreen> createState() =>
      _AcademicSetupScreenState();
}

class _AcademicSetupScreenState extends ConsumerState<AcademicSetupScreen> {
  List<ReferenceSyllabus> _remoteSyllabi = const <ReferenceSyllabus>[];
  List<ReferenceClassLevel> _remoteClasses = const <ReferenceClassLevel>[];
  bool _loadingReference = false;
  String? _referenceError;

  @override
  void initState() {
    super.initState();
    if (ref.read(apiModeProvider).isRemote) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadReferenceData());
    }
  }

  Future<void> _loadReferenceData() async {
    setState(() {
      _loadingReference = true;
      _referenceError = null;
    });
    final repo = ref.read(referenceRepositoryProvider);
    final syllabiRes = await repo.fetchSyllabi();
    final classesRes = await repo.fetchClasses();
    if (!mounted) return;

    String? error;
    final syllabi = syllabiRes.when(
      success: (list) => list,
      failure: (err) {
        error = err.userMessage;
        return const <ReferenceSyllabus>[];
      },
    );
    final classes = classesRes.when(
      success: (list) =>
          list.where((c) => c.isLaunched).toList(growable: false),
      failure: (err) {
        error ??= err.userMessage;
        return const <ReferenceClassLevel>[];
      },
    );

    final setupController = ref.read(personalSetupProvider.notifier);
    final currentSetup = ref.read(personalSetupProvider);
    if (syllabi.isNotEmpty && currentSetup.syllabusId == null) {
      final first = syllabi.first;
      setupController.setSyllabus(first.code, syllabusId: first.id);
    }
    if (classes.isNotEmpty && currentSetup.classLevelId == null) {
      final preferred = classes.firstWhere(
        (c) => c.grade == (currentSetup.classLevel ?? 10),
        orElse: () => classes.first,
      );
      setupController.setClassLevel(
        preferred.grade,
        classLevelId: preferred.id,
      );
    }

    setState(() {
      _remoteSyllabi = syllabi;
      _remoteClasses = classes;
      _loadingReference = false;
      _referenceError = error;
    });
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.otpVerification);
    }
  }

  Future<void> _onStartLearning() async {
    final config = ref.read(appConfigProvider);
    final setupState = ref.read(personalSetupProvider);

    if (config.apiMode.isRemote) {
      final resolvedClassLevelId =
          setupState.classLevelId ??
          _remoteClasses
              .where((c) => c.grade == (setupState.classLevel ?? 10))
              .map((c) => c.id)
              .firstOrNull;
      if (resolvedClassLevelId == null || resolvedClassLevelId.isEmpty) {
        setState(
          () => _referenceError = 'Unable to load classes. Please try again.',
        );
        return;
      }

      final ok = await ref
          .read(profileControllerProvider.notifier)
          .submitOnboarding(
            setup: setupState,
            classLevelId: resolvedClassLevelId,
          );
      if (ok && mounted) {
        context.go(RoutePaths.home);
      }
      return;
    }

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
  Widget build(BuildContext context) {
    final setupState = ref.watch(personalSetupProvider);
    final profileState = ref.watch(profileControllerProvider);
    final isRemote = ref.watch(apiModeProvider).isRemote;
    final controller = ref.read(personalSetupProvider.notifier);
    final selectedSyllabus = setupState.syllabus ?? syllabusKerala;
    final selectedClass = setupState.classLevel ?? 10;
    final isSubmitting = profileState.isLoading;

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
                    onBack: _onBack,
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
                      if (isRemote && _remoteSyllabi.isNotEmpty)
                        for (final s in _remoteSyllabi) ...[
                          _SyllabusOptionCard(
                            title: s.nameEn,
                            subtitle: s.nameMl,
                            isSelected:
                                setupState.syllabusId == s.id ||
                                selectedSyllabus == s.code,
                            onTap: () => controller.setSyllabus(
                              s.code,
                              syllabusId: s.id,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ]
                      else ...[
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
                          onTap: () =>
                              controller.setSyllabus(syllabusTamilNadu),
                        ),
                      ],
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
                      if (isRemote && _loadingReference)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (isRemote && _remoteClasses.isNotEmpty)
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final cls in _remoteClasses)
                              SizedBox(
                                width: 110,
                                child: _ClassTile(
                                  classNumber: cls.grade,
                                  isSelected:
                                      setupState.classLevelId == cls.id ||
                                      selectedClass == cls.grade,
                                  onTap: () => controller.setClassLevel(
                                    cls.grade,
                                    classLevelId: cls.id,
                                  ),
                                ),
                              ),
                          ],
                        )
                      else ...[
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
                                    onTap: () =>
                                        controller.setClassLevel(level),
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
                      if (_referenceError != null ||
                          profileState.errorMessage != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          profileState.errorMessage ?? _referenceError!,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.errorInk,
                          ),
                        ),
                      ],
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
                    onTap: isSubmitting ? null : _onStartLearning,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            isSubmitting ? 'Saving...' : 'Start learning',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF101323),
                            ),
                          ),
                          const Align(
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
