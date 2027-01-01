import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/network/api_result.dart';
import '../../../../design_system/tokens/app_colors.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../data/repositories/remote_reference_repository.dart';
import '../../domain/entities/reference_entities.dart';
import '../controllers/personal_setup_controller.dart';

/// MagicPath `Frame03PersonalSetup` / Stitch `03 · Personal Setup` screen
/// for the `newDesign` variant.
class PersonalSetupScreen extends ConsumerStatefulWidget {
  const PersonalSetupScreen({super.key});

  @override
  ConsumerState<PersonalSetupScreen> createState() =>
      _PersonalSetupScreenState();
}

class _PersonalSetupScreenState extends ConsumerState<PersonalSetupScreen> {
  late final TextEditingController _nameController;
  bool _showValidationErrors = false;
  List<ReferenceDistrict> _remoteDistricts = const <ReferenceDistrict>[];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(personalSetupProvider).name,
    );
    if (ref.read(apiModeProvider).isRemote) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDistricts());
    }
  }

  Future<void> _loadDistricts() async {
    final res = await ref.read(referenceRepositoryProvider).fetchDistricts();
    if (!mounted) return;
    if (res is ApiSuccess<List<ReferenceDistrict>> && res.data.isNotEmpty) {
      setState(() => _remoteDistricts = res.data);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.otpVerification);
    }
  }

  void _onContinue() {
    final setupState = ref.read(personalSetupProvider);
    if (!setupState.isValid) {
      setState(() => _showValidationErrors = true);
      return;
    }
    context.go(RoutePaths.onboardingSyllabus);
  }

  Future<void> _pickDistrict(String? current) async {
    final options = _remoteDistricts.isNotEmpty
        ? _remoteDistricts
        : keralaDistricts
              .map(
                (name) => ReferenceDistrict(
                  id: '',
                  code: name.substring(0, 3).toUpperCase(),
                  nameEn: name,
                  nameMl: name,
                ),
              )
              .toList(growable: false);

    final selected = await showModalBottomSheet<ReferenceDistrict>(
      context: context,
      backgroundColor: const Color(0xFFFFFDF4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text(
              'Select District (Kerala)',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF101323),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (_, index) {
                  final district = options[index];
                  final isCurrent = district.nameEn == current;
                  return ListTile(
                    title: Text(
                      district.nameEn,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: isCurrent
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isCurrent
                            ? const Color(0xFF073DD0)
                            : const Color(0xFF101323),
                      ),
                    ),
                    trailing: isCurrent
                        ? const Icon(Icons.check, color: Color(0xFF073DD0))
                        : null,
                    onTap: () => Navigator.of(ctx).pop(district),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      ref
          .read(personalSetupProvider.notifier)
          .setDistrict(
            selected.nameEn,
            districtId: selected.id.isEmpty ? null : selected.id,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(personalSetupProvider);
    final controller = ref.read(personalSetupProvider.notifier);
    final selectedGender = setupState.gender;
    final selectedDistrict = setupState.district;
    final nameError = _showValidationErrors && setupState.name.trim().isEmpty;
    final genderError = _showValidationErrors && selectedGender == null;
    final districtError = _showValidationErrors && selectedDistrict == null;

    return Scaffold(
      key: const ValueKey('v2-personal-setup-screen'),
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
                    trailingBadge: 'STEP 1 / 2',
                    onBack: _onBack,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF073DD0),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDEDFD8),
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
                      const Text(
                        'Let’s get to know you!',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 31,
                          fontWeight: FontWeight.w900,
                          height: 1.22,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Add your details to personalize your lessons.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4D566A),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Full name',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF101B35),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.centerLeft,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFE),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: nameError
                                      ? AppColors.error
                                      : const Color(0xFF245BF5),
                                ),
                              ),
                              child: TextField(
                                key: const ValueKey('v2-setup-name-field'),
                                controller: _nameController,
                                onChanged: controller.setName,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF101323),
                                ),
                                decoration: const InputDecoration(
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  hintText: 'Enter your full name',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF4A5A74),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              nameError ? 'Please enter your full name.' : 'Use the name you’d like to see on your profile.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: nameError
                                    ? AppColors.error
                                    : const Color(0xFF4A5A74),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        child: Divider(height: 1, color: Color(0xFFDEDFD8)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gender',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF101323),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (final entry in const [
                                  (PersonalGender.male, 'Male'),
                                  (PersonalGender.female, 'Female'),
                                  (PersonalGender.other, 'Other'),
                                ])
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: entry.$1 == PersonalGender.other
                                            ? 0
                                            : 8,
                                      ),
                                      child: _GenderChip(
                                        label: entry.$2,
                                        isSelected: selectedGender == entry.$1,
                                        onTap: () =>
                                            controller.setGender(entry.$1),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (genderError) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Please select your gender.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 18,
                        ),
                        child: Divider(height: 1, color: Color(0xFFDEDFD8)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Age',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF101323),
                                  ),
                                ),
                                Container(
                                  width: 82,
                                  height: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEEFF9),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    '${setupState.age} years',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF101323),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 6,
                                activeTrackColor: const Color(0xFF073DD0),
                                inactiveTrackColor: const Color(0xFFB2C8F5),
                                thumbColor: const Color(0xFF073DD0),
                                overlayColor: const Color(0x22073DD0),
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 9,
                                ),
                              ),
                              child: Slider(
                                value: setupState.age.toDouble(),
                                min: 11,
                                max: 20,
                                divisions: 9,
                                onChanged: (v) => controller.setAge(v.round()),
                              ),
                            ),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '11',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4D566A),
                                  ),
                                ),
                                Text(
                                  '20',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4D566A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        child: Divider(height: 1, color: Color(0xFFDEDFD8)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'District (Kerala)',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF101B35),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Material(
                              color: const Color(0xFFF8FAFE),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: BorderSide(
                                  color: districtError
                                      ? AppColors.error
                                      : const Color(0xFFDEDFD8),
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(15),
                                onTap: () => _pickDistrict(selectedDistrict),
                                child: Container(
                                  height: 52,
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    0,
                                    10,
                                    0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        selectedDistrict ??
                                            'Select your district',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                          fontWeight: selectedDistrict != null
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: selectedDistrict != null
                                              ? const Color(0xFF101323)
                                              : const Color(0xFF4A5A74),
                                        ),
                                      ),
                                      Container(
                                        width: 35,
                                        height: 35,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFEEEFF9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.keyboard_arrow_down,
                                          size: 20,
                                          color: Color(0xFF101323),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (districtError) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Please select your district.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ],
                        ),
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
                    key: const ValueKey('v2-setup-continue'),
                    borderRadius: BorderRadius.circular(27),
                    onTap: _onContinue,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            'Continue',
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

class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFF153DCB) : const Color(0xFFEEEFF9),
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: onTap,
        child: SizedBox(
          height: 42,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF101323),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
