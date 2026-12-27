import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/mock_test.dart';

/// MagicPath `Frame12TestResults` / Stitch `12 · Test Results` screen for
/// the `newDesign` variant.
class TestResultsScreen extends StatelessWidget {
  const TestResultsScreen({
    required this.test,
    required this.attempt,
    required this.onReviewAnswers,
    required this.onTryAgain,
    required this.onContinueLearning,
    this.onSummaryTap,
    super.key,
  });

  final MockTest test;
  final MockAttempt attempt;
  final VoidCallback onReviewAnswers;
  final VoidCallback onTryAgain;
  final VoidCallback onContinueLearning;
  final VoidCallback? onSummaryTap;

  @override
  Widget build(BuildContext context) {
    final total = attempt.total > 0 ? attempt.total : test.questions.length;
    final correct = attempt.correctCount.clamp(0, total);
    final incorrect = (total - correct).clamp(0, total);
    final percent = total == 0 ? 0 : ((correct / total) * 100).round();
    final stars = (correct * 5).clamp(5, 50);

    return Scaffold(
      key: const ValueKey('v2-test-results-screen'),
      backgroundColor: const Color(0xFFFFFDF4),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 230,
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: SvgPicture.asset(
                              'assets/illustrations/auth_backdrop.svg',
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 38),
                            child: Image.asset(
                              'assets/illustrations/trophy_results.png',
                              key: const ValueKey('v2-results-trophy-image'),
                              width: 196,
                              height: 172,
                              fit: BoxFit.contain,
                            ),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: onContinueLearning,
                                      child: const Icon(
                                        Icons.check,
                                        size: 20,
                                        color: Color(0xFF101C34),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Mock test results',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF101C34),
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 30,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Text(
                                    'COMPLETE',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0D235F),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        '${test.subjectDisplayName.toUpperCase()} · CHAPTER ${test.chapterNumber}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF073DD0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        '$percent% score!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: -1.3,
                          color: Color(0xFF101323),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        'Awesome work! You earned $stars stars.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4D566A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Divider(height: 1, color: Color(0xFFDEDFD8)),
                    SizedBox(
                      height: 82,
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatCol(
                              value: '$correct',
                              label: 'Correct',
                            ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFDEDFD8),
                          ),
                          Expanded(
                            child: _StatCol(
                              value: '$incorrect',
                              label: 'Incorrect',
                            ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFDEDFD8),
                          ),
                          const Expanded(
                            child: _StatCol(value: '100%', label: 'Completed'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFDEDFD8)),
                    const SizedBox(height: 20),
                    const Text(
                      'Chapter summary',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF101323),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onSummaryTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE6EEFF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.bolt_outlined,
                                size: 20,
                                color: Color(0xFF153DCB),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    test.chapterTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF101C34),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${test.subjectDisplayName} · ${test.syllabusLabel}',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF4D566A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: Color(0xFF153DCB),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0xFFDEDFD8)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            onPressed: onReviewAnswers,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD1DD)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(23),
                              ),
                            ),
                            child: const Text(
                              'Review answers',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF073DD0),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            onPressed: onTryAgain,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD1DD)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(23),
                              ),
                            ),
                            child: const Text(
                              'Try again',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF073DD0),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: Material(
                      color: const Color(0xFFCDFA46),
                      borderRadius: BorderRadius.circular(26),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(26),
                        onTap: onContinueLearning,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Continue learning',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.87,
            color: Color(0xFF073DD0),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4D566A),
          ),
        ),
      ],
    );
  }
}
