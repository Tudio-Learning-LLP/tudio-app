import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/motion/motion.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../domain/entities/mock_test.dart';
import '../controllers/mock_test_controller.dart';

/// MagicPath `Frame11MockTest` / Stitch `11 · Mock Test` screen for
/// the `newDesign` variant.
class MockTestScreen extends StatefulWidget {
  const MockTestScreen({
    required this.test,
    required this.onAttemptFinished,
    super.key,
  });

  final MockTest test;
  final ValueChanged<MockAttempt> onAttemptFinished;

  @override
  State<MockTestScreen> createState() => _MockTestScreenState();
}

class _MockTestScreenState extends State<MockTestScreen> {
  late final MockTestController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MockTestController(test: widget.test)
      ..addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/subjects/${widget.test.subjectId}');
    }
  }

  void _onNextOrFinish() {
    if (!_controller.canAdvance) return;
    if (_controller.nextOrFinish()) {
      widget.onAttemptFinished(_controller.buildAttempt());
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _controller.currentQuestion;
    final selectedIndex = _controller.state.selectedOptionIndex;
    final qNum = _controller.currentNumber.toString().padLeft(2, '0');
    const optionLetters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      key: const ValueKey('v2-mock-test-screen'),
      backgroundColor: const Color(0xFFFAF9F4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TudioBackTopBar(
                title: 'Mock test',
                trailingBadge: '★ 248',
                onBack: _onBack,
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 125),
                        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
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
                                  Text(
                                    widget.test.chapterTitle.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const AppStaggerWords(
                                    text: 'Let’s practice!',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1,
                                      letterSpacing: -1.1,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Kerala SCERT · Chapter ${widget.test.chapterNumber}',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Image.asset(
                              'assets/illustrations/mock_test_hero.png',
                              key: const ValueKey(
                                'v2-mock-test-hero-illustration',
                              ),
                              width: 96,
                              height: 96,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(14, 13, 14, 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFDEDFD8)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppTextRoll(
                                  text:
                                      'QUESTION ${_controller.currentNumber} OF ${_controller.totalQuestions}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF073DD0),
                                  ),
                                ),
                                Text(
                                  widget.test.subjectClassLine,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4D566A),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(
                                _controller.totalQuestions,
                                (i) {
                                  final filled =
                                      i <= _controller.state.currentIndex;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right:
                                            i == _controller.totalQuestions - 1
                                            ? 0
                                            : 5,
                                      ),
                                      child: AppLiquidFill(
                                        progress: filled ? 1.0 : 0.0,
                                        fillColor: const Color(0xFF073DD0),
                                        trackColor: const Color(0xFFDEDFD8),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '$qNum  /  MULTIPLE CHOICE',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4D566A),
                              ),
                            ),
                            const SizedBox(height: 8),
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
                        _OptionTile(
                          letter: i < optionLetters.length
                              ? optionLetters[i]
                              : '${i + 1}',
                          text: question.options[i],
                          isSelected: selectedIndex == i,
                          onTap: () => _controller.selectOption(i),
                        ),
                        const SizedBox(height: 11),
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
                  color: _controller.canAdvance
                      ? const Color(0xFFCDFA46)
                      : const Color(0xFFE7EDCF),
                  borderRadius: BorderRadius.circular(27),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(27),
                    onTap: _controller.canAdvance ? _onNextOrFinish : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            _controller.isLastQuestion
                                ? 'Finish test'
                                : 'Next question',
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

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFFE9EEFF) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: isSelected ? const Color(0xFF073DD0) : const Color(0xFFDEDFD8),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 31,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF073DD0)
                        : const Color(0xFFEEEFF9),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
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
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: const Color(0xFF101323),
                    ),
                  ),
                ),
                if (isSelected)
                  const Padding(
                    padding: EdgeInsets.only(left: 8, right: 4),
                    child: Icon(
                      Icons.check,
                      size: 19,
                      color: Color(0xFF073DD0),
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
