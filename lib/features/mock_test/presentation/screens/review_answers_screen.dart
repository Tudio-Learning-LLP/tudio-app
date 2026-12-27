import 'package:material_ui/material_ui.dart';

import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../domain/entities/mock_test.dart';

/// MagicPath `Frame13ReviewAnswers` / Stitch `13 · Review Answers` screen for
/// the `newDesign` variant.
class ReviewAnswersScreen extends StatelessWidget {
  const ReviewAnswersScreen({
    required this.test,
    required this.attempt,
    required this.onBackToResults,
    super.key,
  });

  final MockTest test;
  final MockAttempt attempt;
  final VoidCallback onBackToResults;

  @override
  Widget build(BuildContext context) {
    const letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      key: const ValueKey('v2-review-answers-screen'),
      backgroundColor: const Color(0xFFFAF9F4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TudioBackTopBar(
                title: 'Mock test results',
                trailingBadge: 'REVIEW',
                onBack: onBackToResults,
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${test.subjectDisplayName.toUpperCase()} · CHAPTER ${test.chapterNumber}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF073DD0),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Review answers',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                          letterSpacing: -1.3,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (
                        var qIdx = 0;
                        qIdx < test.questions.length;
                        qIdx++
                      ) ...[
                        _QuestionReviewBlock(
                          questionNumber: qIdx + 1,
                          question: test.questions[qIdx],
                          selectedIndex: qIdx < attempt.answers.length
                              ? attempt.answers[qIdx]
                              : null,
                          letters: letters,
                        ),
                        if (qIdx < test.questions.length - 1)
                          const SizedBox(height: 24),
                      ],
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
                    onTap: onBackToResults,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            'Back to results',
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
                              Icons.chevron_left,
                              size: 22,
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

class _QuestionReviewBlock extends StatelessWidget {
  const _QuestionReviewBlock({
    required this.questionNumber,
    required this.question,
    required this.selectedIndex,
    required this.letters,
  });

  final int questionNumber;
  final MockQuestion question;
  final int? selectedIndex;
  final List<String> letters;

  @override
  Widget build(BuildContext context) {
    final correctText = question.options[question.correctIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 22),
          decoration: BoxDecoration(
            color: const Color(0xFFE9EEFF),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 105,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  'QUESTION $questionNumber',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF101323),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                question.text,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                  color: Color(0xFF101323),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++) ...[
          _ReviewOptionRow(
            letter: i < letters.length ? letters[i] : '${i + 1}',
            text: question.options[i],
            isCorrect: i == question.correctIndex,
            isWrongSelected: selectedIndex == i && i != question.correctIndex,
          ),
          const SizedBox(height: 7),
        ],
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F2DF),
            borderRadius: BorderRadius.circular(21),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFF428976),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Correct answer: $correctText',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101323),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                question.explanation,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  color: Color(0xFF4D566A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewOptionRow extends StatelessWidget {
  const _ReviewOptionRow({
    required this.letter,
    required this.text,
    required this.isCorrect,
    required this.isWrongSelected,
  });

  final String letter;
  final String text;
  final bool isCorrect;
  final bool isWrongSelected;

  @override
  Widget build(BuildContext context) {
    final bgColor = isCorrect
        ? const Color(0xFFE8F2DF)
        : isWrongSelected
        ? const Color(0xFFFDE8E8)
        : Colors.white;
    final borderColor = isCorrect
        ? const Color(0xFF70B99A)
        : isWrongSelected
        ? const Color(0xFFE02424)
        : const Color(0xFFDEDFD8);
    final badgeColor = isCorrect
        ? const Color(0xFF11644E)
        : isWrongSelected
        ? const Color(0xFFE02424)
        : const Color(0xFFEEEFF9);

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 31,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: (isCorrect || isWrongSelected)
                    ? Colors.white
                    : const Color(0xFF101323),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: isCorrect ? FontWeight.w700 : FontWeight.w600,
                color: const Color(0xFF101323),
              ),
            ),
          ),
          if (isCorrect)
            const Padding(
              padding: EdgeInsets.only(left: 8, right: 4),
              child: Icon(Icons.check, size: 19, color: Color(0xFF11644E)),
            )
          else if (isWrongSelected)
            const Padding(
              padding: EdgeInsets.only(left: 8, right: 4),
              child: Icon(Icons.close, size: 19, color: Color(0xFFE02424)),
            ),
        ],
      ),
    );
  }
}
