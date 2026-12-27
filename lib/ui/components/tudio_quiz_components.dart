import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

enum TudioAnswerOptionState { idle, selected, correct }

/// Stitch `quiz-question-card` (`10211027291994324882`).
class TudioQuestionCard extends StatelessWidget {
  const TudioQuestionCard({
    super.key,
    required this.questionIndex,
    required this.totalQuestions,
    required this.subjectLabel,
    required this.typeLabel,
    required this.questionText,
  });

  final int questionIndex;
  final int totalQuestions;
  final String subjectLabel;
  final String typeLabel;
  final String questionText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TudioSpacing.lg),
      decoration: BoxDecoration(
        color: TudioColors.surfaceCard,
        borderRadius: TudioRadius.xlAll,
        border: Border.all(color: TudioColors.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${questionIndex + 1} OF $totalQuestions',
                style: TudioTypography.labelMd().copyWith(
                  color: TudioColors.primary,
                ),
              ),
              Text(subjectLabel, style: TudioTypography.bodySm()),
            ],
          ),
          const SizedBox(height: TudioSpacing.sm),
          Row(
            children: List.generate(totalQuestions, (index) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index == totalQuestions - 1 ? 0 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: index <= questionIndex
                        ? TudioColors.primary
                        : TudioColors.outlineSubtle,
                    borderRadius: TudioRadius.fullAll,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: TudioSpacing.lg),
          Text(typeLabel.toUpperCase(), style: TudioTypography.labelSm()),
          const SizedBox(height: TudioSpacing.sm),
          Text(questionText, style: TudioTypography.titleLg()),
        ],
      ),
    );
  }
}

/// Stitch `quiz-answer-option`, `quiz-answer-option-selected`,
/// `quiz-answer-option-correct` (`10211027291994324882`).
class TudioAnswerOption extends StatelessWidget {
  const TudioAnswerOption({
    super.key,
    required this.letter,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String label;
  final TudioAnswerOptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (state) {
      TudioAnswerOptionState.idle => TudioColors.surfaceCard,
      TudioAnswerOptionState.selected => TudioColors.surfaceBlueSoft,
      TudioAnswerOptionState.correct => TudioColors.surfaceGreenSoft,
    };
    final borderColor = switch (state) {
      TudioAnswerOptionState.idle => TudioColors.outlineSubtle,
      TudioAnswerOptionState.selected => TudioColors.primary,
      TudioAnswerOptionState.correct => TudioColors.success,
    };
    final badgeBg = switch (state) {
      TudioAnswerOptionState.idle => TudioColors.surfacePill,
      TudioAnswerOptionState.selected => TudioColors.primary,
      TudioAnswerOptionState.correct => TudioColors.success,
    };
    final badgeFg = switch (state) {
      TudioAnswerOptionState.idle => TudioColors.onSurfacePill,
      TudioAnswerOptionState.selected => TudioColors.onPrimary,
      TudioAnswerOptionState.correct => TudioColors.onSuccess,
    };

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: TudioRadius.lgAll,
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  letter,
                  style: TudioTypography.labelMd().copyWith(color: badgeFg),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: TudioTypography.titleMd())),
              if (state == TudioAnswerOptionState.selected)
                const Icon(Icons.check, color: TudioColors.primary, size: 19),
              if (state == TudioAnswerOptionState.correct)
                const Icon(
                  Icons.check_circle,
                  color: TudioColors.success,
                  size: 19,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
