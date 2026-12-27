import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/ui/components/tudio_action_card.dart';
import 'package:tudio_app/ui/components/tudio_audio_controls.dart';
import 'package:tudio_app/ui/components/tudio_audio_waveform.dart';
import 'package:tudio_app/ui/components/tudio_chip.dart';
import 'package:tudio_app/ui/components/tudio_elevated_card.dart';
import 'package:tudio_app/ui/components/tudio_icon_button.dart';
import 'package:tudio_app/ui/components/tudio_interactive_card.dart';
import 'package:tudio_app/ui/components/tudio_list_items.dart';
import 'package:tudio_app/ui/components/tudio_modals.dart';
import 'package:tudio_app/ui/components/tudio_navigation_bars.dart';
import 'package:tudio_app/ui/components/tudio_primary_button.dart';
import 'package:tudio_app/ui/components/tudio_quiz_components.dart';
import 'package:tudio_app/ui/components/tudio_search_field.dart';
import 'package:tudio_app/ui/components/tudio_text_field.dart';
import 'package:tudio_app/ui/components/tudio_voice_option.dart';
import 'package:tudio_app/ui/theme/tudio_theme.dart';
import 'package:tudio_app/ui/tokens/tudio_colors.dart';

void main() {
  testWidgets('Stitch V2 components render cleanly without overflow', (
    tester,
  ) async {
    final textController = TextEditingController();
    final searchController = TextEditingController();
    addTearDown(textController.dispose);
    addTearDown(searchController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: TudioTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TudioAppBar(
                  title: 'Mock test',
                  onBack: () {},
                  trailingBadge: '★ 248',
                ),
                TudioHomeHeader(
                  classLabel: 'Class 10',
                  syllabusLabel: 'Kerala SCERT',
                  onNotificationsTap: () {},
                ),
                TudioPrimaryButton(label: 'Continue', onPressed: () {}),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TudioIconButton(
                      icon: Icons.chevron_left,
                      semanticsLabel: 'Back',
                      onPressed: () {},
                    ),
                    const SizedBox(width: 8),
                    TudioIconPillButton(
                      icon: Icons.play_arrow,
                      label: 'Play',
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const TudioElevatedCard(
                  title: 'Overall progress',
                  subtitle: 'Across all chapters',
                  body: '54% completed',
                ),
                const SizedBox(height: 8),
                TudioActionCard(
                  eyebrow: 'CONTINUE LEARNING',
                  title: 'Magnetic Effect of Current',
                  ctaLabel: 'Resume lesson',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                TudioInteractiveCard(
                  title: 'Physics',
                  subtitle: 'Waves & Optics',
                  badgeColor: TudioColors.surfacePurpleSoft,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    TudioFilterChip(
                      label: 'Science & Tech',
                      selected: true,
                      onTap: () {},
                    ),
                    TudioInputChip(label: 'Class 10 · SCERT', onRemove: () {}),
                    const TudioIconChip(icon: Icons.star, label: '248 Points'),
                  ],
                ),
                const SizedBox(height: 8),
                TudioTextField(label: 'Full name', controller: textController),
                const SizedBox(height: 8),
                TudioSearchField(
                  controller: searchController,
                  hintText: 'Search subjects',
                  onSubmitted: (_) {},
                ),
                const SizedBox(height: 8),
                const TudioSingleLineListItem(
                  title: 'Effects of Electric Current',
                ),
                const TudioTwoLineListItem(
                  title: 'Magnetic Effect of Current',
                  subtitle: 'Chapter 2 · 12 min audio',
                ),
                const TudioLeadingIconListItem(
                  icon: Icons.notifications,
                  title: 'New Physics audio chapter is ready',
                ),
                TudioTrailingActionListItem(
                  title: 'Chapter 1',
                  actionIcon: Icons.delete,
                  actionTooltip: 'Remove',
                  onAction: () {},
                ),
                TudioInteractiveListItem(
                  title: 'Academic setup',
                  isActive: true,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                const TudioAudioWaveform(
                  progress: 0.45,
                  elapsedLabel: '05:18',
                  totalLabel: '12:45',
                ),
                TudioAudioControls(
                  speedLabel: '1×',
                  isPlaying: true,
                  onSpeedTap: () {},
                  onPreviousTap: () {},
                  onPlayPauseTap: () {},
                  onNextTap: () {},
                  onDownloadTap: () {},
                ),
                TudioVoiceOption(
                  title: 'Meera Teacher · Voice 1',
                  subtitle: 'Warm & clear · Malayalam',
                  selected: true,
                  onTap: () {},
                ),
                const TudioQuestionCard(
                  questionIndex: 0,
                  totalQuestions: 3,
                  subjectLabel: 'Physics · Class 10',
                  typeLabel: '01 / MULTIPLE CHOICE',
                  questionText: 'Which metal is used as heating element?',
                ),
                TudioAnswerOption(
                  letter: 'B',
                  label: 'Nichrome',
                  state: TudioAnswerOptionState.selected,
                  onTap: () {},
                ),
                TudioDialogCard(
                  title: 'Pick your interests',
                  body: 'Select at least two categories.',
                  cancelLabel: 'Cancel',
                  confirmLabel: 'Save',
                  onCancel: () {},
                  onConfirm: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Magnetic Effect of Current'), findsAtLeastNWidgets(1));
    expect(find.text('Meera Teacher · Voice 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
