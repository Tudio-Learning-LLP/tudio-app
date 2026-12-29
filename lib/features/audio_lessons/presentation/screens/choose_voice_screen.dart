import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/motion/motion.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../../curriculum/domain/entities/catalog_entities.dart';
import '../controllers/choose_voice_controller.dart';

/// MagicPath `Frame09ChooseAVoice` / Stitch `09 · Choose a Voice` screen for
/// the `newDesign` variant.
class ChooseVoiceScreen extends ConsumerWidget {
  const ChooseVoiceScreen({
    super.key,
    this.subjectTitle = 'Physics',
    this.chapterNumber = 2,
    this.chapterTitle,
    this.onPreview,
    this.onContinue,
  });

  final String subjectTitle;
  final int chapterNumber;
  final String? chapterTitle;
  final ValueChanged<TeacherVoice>? onPreview;
  final void Function(TeacherVoice voice, String languageCode)? onContinue;

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/subjects/physics');
    }
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _styleLabel(TeacherVoiceStyle style) {
    return switch (style) {
      TeacherVoiceStyle.clearAndCalm => 'Clear & calm',
      TeacherVoiceStyle.storyLed => 'Story-led',
      TeacherVoiceStyle.examFocus => 'Exam focus',
      TeacherVoiceStyle.deepConcepts => 'Deep concepts',
      TeacherVoiceStyle.quickRecap => 'Quick recap',
    };
  }

  Color _toneColor(TeacherVoiceTone tone) {
    return switch (tone) {
      TeacherVoiceTone.lime => const Color(0xFFE8F5A9),
      TeacherVoiceTone.peach => const Color(0xFFFFE4D3),
      TeacherVoiceTone.violet => const Color(0xFFEAE2FF),
      TeacherVoiceTone.green => const Color(0xFFD8F4E7),
      TeacherVoiceTone.blue => const Color(0xFFDCEAFF),
    };
  }

  void _openPlayer(
    BuildContext context,
    ChooseVoiceState state,
    TeacherVoice voice, {
    bool isPreview = false,
  }) {
    if (isPreview && onPreview != null) {
      onPreview!(voice);
      return;
    }
    if (!isPreview && onContinue != null) {
      onContinue!(voice, state.languageCode);
      return;
    }
    final voiceNum = state.voices.indexOf(voice) + 1;
    final langName = state.languageCode == 'en' ? 'English' : 'Malayalam';
    context.push(
      '/subjects/physics/chapters/$chapterNumber/play'
      '?teacher=${Uri.encodeComponent(voice.displayName)}'
      '&voice=$voiceNum'
      '&lang=$langName'
      '&duration=${voice.durationSeconds}',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chooseVoiceProvider);
    final notifier = ref.read(chooseVoiceProvider.notifier);
    final selected = state.selectedVoice;

    return Scaffold(
      key: const ValueKey('v2-choose-voice-screen'),
      backgroundColor: const Color(0xFFFFFDF4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TudioBackTopBar(
                title: subjectTitle,
                trailingBadge: 'CHAPTER $chapterNumber',
                badgeTextColor: const Color(0xFF073DD0),
                onBack: () => _onBack(context),
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: Column(
                    children: [
                      Text(
                        (chapterTitle ?? 'Magnetic Effect of Current')
                            .toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF073DD0),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppReveal(
                        riseOffset: 8,
                        child: Container(
                          width: 68,
                          height: 68,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCDFA46),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Image.asset(
                            'assets/illustrations/voice_headphones.png',
                            key: const ValueKey('v2-voice-hero-icon'),
                            width: 42,
                            height: 42,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Choose your\nlearning voice',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          letterSpacing: -1.1,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Select a teacher and language for this chapter.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF46546B),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECEFFA),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Stack(
                          children: [
                            AnimatedAlign(
                              alignment: state.languageCode == 'ml'
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: FractionallySizedBox(
                                widthFactor: 0.495,
                                child: Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF073DD0),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: _LanguageTab(
                                    label: 'Malayalam',
                                    selected: state.languageCode == 'ml',
                                    onTap: () => notifier.setLanguage('ml'),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: _LanguageTab(
                                    label: 'English',
                                    selected: state.languageCode == 'en',
                                    onTap: () => notifier.setLanguage('en'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final slideSign = state.languageCode == 'en'
                              ? 1.0
                              : -1.0;
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(0.08 * slideSign, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Column(
                          key: ValueKey<String>(state.languageCode),
                          children: [
                            for (final voice in state.voices) ...[
                              _VoiceRowCard(
                                voice: voice,
                                durationLabel: _formatDuration(
                                  voice.durationSeconds,
                                ),
                                styleLabel: _styleLabel(voice.style),
                                badgeColor: _toneColor(voice.tone),
                                isSelected: voice.id == selected.id,
                                onTap: () => notifier.selectVoice(voice.id),
                                onPlayTap: () {
                                  notifier.selectVoice(voice.id);
                                  _openPlayer(context, state, voice);
                                },
                              ),
                              const SizedBox(height: 7),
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
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: Material(
                  color: const Color(0xFFCDFA46),
                  borderRadius: BorderRadius.circular(27),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(27),
                    onTap: () => _openPlayer(context, state, selected),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            'Continue with ${selected.shortName}',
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

class _LanguageTab extends StatelessWidget {
  const _LanguageTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF073DD0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VoiceRowCard extends StatelessWidget {
  const _VoiceRowCard({
    required this.voice,
    required this.durationLabel,
    required this.styleLabel,
    required this.badgeColor,
    required this.isSelected,
    required this.onTap,
    required this.onPlayTap,
  });

  final TeacherVoice voice;
  final String durationLabel;
  final String styleLabel;
  final Color badgeColor;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;

  Color _iconColor(TeacherVoiceTone tone) {
    return switch (tone) {
      TeacherVoiceTone.lime => const Color(0xFF304821),
      TeacherVoiceTone.peach => const Color(0xFF814815),
      TeacherVoiceTone.violet => const Color(0xFF543A9C),
      TeacherVoiceTone.green => const Color(0xFF186148),
      TeacherVoiceTone.blue => const Color(0xFF203DB7),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFFE9EEFF) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isSelected
            ? BorderSide.none
            : const BorderSide(color: Color(0xFFDEDFD8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 66,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isSelected
                        ? Icons.headphones_rounded
                        : Icons.headphones_outlined,
                    size: 20,
                    color: _iconColor(voice.tone),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voice.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$durationLabel · $styleLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF46546B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: isSelected
                      ? const Color(0xFF073DD0)
                      : const Color(0xFFECEFFA),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onPlayTap,
                    child: SizedBox(
                      width: 76,
                      height: 36,
                      child: Center(
                        child: Text(
                          '▶ Play',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF073DD0),
                          ),
                        ),
                      ),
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
