import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/motion/motion.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../../data/subject_catalog.dart';

/// MagicPath `Frame07PhysicsChapters` / Stitch `07 · Physics Chapters` &
/// `08 · Physics Revision` screen for the `newDesign` variant.
class SubjectDetailScreen extends StatefulWidget {
  const SubjectDetailScreen({
    required this.subject,
    this.initialTabIndex = 0,
    this.onMockTestsTap,
    this.onRevisionMockTestsTap,
    super.key,
  });

  final SubjectDetailData subject;
  final int initialTabIndex;
  final VoidCallback? onMockTestsTap;
  final VoidCallback? onRevisionMockTestsTap;

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late int _tabIndex = widget.initialTabIndex.clamp(0, 1);

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/learn');
    }
  }

  String _subjectTitle() {
    if (widget.subject.slug == 'malayalam') return 'മലയാളം';
    final s = widget.subject.slug;
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  void _openChapter(int chapterNumber) {
    context.push('/subjects/${widget.subject.slug}/chapters/$chapterNumber');
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final progress = (subject.percent / 100).clamp(0.0, 1.0);
    final resumeChapter = subject.chapters.firstWhere(
      (c) => c.status == ChapterStatus.inProgress,
      orElse: () => subject.chapters.first,
    );
    final suppressEntrance =
        SheetRiseScope.maybeOf(context)?.suppressDefaultEntrance ?? false;

    return Scaffold(
      key: const ValueKey('v2-subject-detail-screen'),
      backgroundColor: const Color(0xFFFAF9F4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TudioBackTopBar(
                title: 'Subjects',
                trailingBadge: 'CLASS 10 · SCERT',
                onBack: _onBack,
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                suppress: suppressEntrance,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 166),
                        padding: const EdgeInsets.fromLTRB(15, 14, 10, 14),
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
                                    height: 26,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'SUBJECT OVERVIEW',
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
                                  const SizedBox(height: 14),
                                  Text(
                                    _subjectTitle(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: subject.isMalayalamScript
                                          ? 'NotoSansMalayalam'
                                          : 'Inter',
                                      fontSize: 40,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1,
                                      letterSpacing: subject.isMalayalamScript
                                          ? 0
                                          : -1.35,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${subject.chapters.length} chapters · Kerala SCERT',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Image.asset(
                              subject.slug == 'physics'
                                  ? 'assets/illustrations/physics_magnet.png'
                                  : subject.iconAsset,
                              key: const ValueKey(
                                'v2-subject-hero-illustration',
                              ),
                              width: 118,
                              height: 118,
                              cacheWidth: AppMotion.sheetHeroCacheWidth,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.science_outlined,
                                size: 64,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 70,
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(19),
                          border: Border.all(color: const Color(0xFFDEDFD8)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Overall progress',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF101323),
                                  ),
                                ),
                                SheetRiseProgressGate(
                                  builder: (context, ready) => AppNumberFlip(
                                    value: ready ? subject.percent : 0,
                                    suffix: '%',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF073DD0),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2.5),
                              child: SizedBox(
                                height: 5,
                                width: double.infinity,
                                child: ColoredBox(
                                  color: const Color(0xFFBBCFF6),
                                  child: SheetRiseProgressGate(
                                    builder: (context, ready) =>
                                        AppProgressFill(
                                          progress: ready ? progress : 0.0,
                                          child: const SizedBox.expand(
                                            child: ColoredBox(
                                              color: Color(0xFF073DD0),
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _SegmentedTabBar(
                        tabIndex: _tabIndex,
                        onChanged: (i) => setState(() => _tabIndex = i),
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (currentChild, previousChildren) =>
                            Stack(
                              alignment: Alignment.topCenter,
                              children: [...previousChildren, ?currentChild],
                            ),
                        transitionBuilder: (child, animation) {
                          final isIncoming =
                              child.key == ValueKey<int>(_tabIndex);
                          final slideSign = _tabIndex == 1 ? 1.0 : -1.0;
                          final beginX = isIncoming
                              ? 0.12 * slideSign
                              : -0.12 * slideSign;
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(beginX, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: _tabIndex == 0
                            ? Column(
                                key: const ValueKey<int>(0),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Chapters',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.93,
                                      color: Color(0xFF101323),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  for (
                                    var i = 0;
                                    i < subject.chapters.length;
                                    i++
                                  ) ...[
                                    if (i < AppMotion.sheetMaxStaggerRows)
                                      SheetRiseStaggerItem(
                                        index: i,
                                        child: _ChapterCard(
                                          chapter: subject.chapters[i],
                                          onTap: () => _openChapter(
                                            subject.chapters[i].number,
                                          ),
                                        ),
                                      )
                                    else
                                      _ChapterCard(
                                        chapter: subject.chapters[i],
                                        onTap: () => _openChapter(
                                          subject.chapters[i].number,
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                  ],
                                  const SizedBox(height: 4),
                                  _MockTestsBannerCard(
                                    onTap: widget.onMockTestsTap,
                                  ),
                                ],
                              )
                            : Column(
                                key: const ValueKey<int>(1),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Revision',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 29,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.97,
                                      color: Color(0xFF101323),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _RevisionRowCard(
                                    title: 'Quick Revision',
                                    subtitle:
                                        '1 complete ${_subjectTitle()} revision video',
                                    bgColor: Colors.white,
                                    icon: Icons.smart_display_outlined,
                                    iconBg: const Color(0xFFE8EEFF),
                                    iconColor: const Color(0xFF203DB7),
                                    onTap: () =>
                                        _openChapter(resumeChapter.number),
                                  ),
                                  const SizedBox(height: 6),
                                  _RevisionRowCard(
                                    title: 'Study Notes',
                                    subtitle:
                                        'Complete ${_subjectTitle()} notes',
                                    bgColor: Colors.white,
                                    icon: Icons.description_outlined,
                                    iconBg: const Color(0xFFFFF0D9),
                                    iconColor: const Color(0xFF814815),
                                    onTap: () => context.push(
                                      '/subjects/${subject.slug}/notes',
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _RevisionRowCard(
                                    title: 'Mock Tests',
                                    subtitle: '11 full-subject tests',
                                    bgColor: const Color(0xFFEEE7FA),
                                    icon: Icons.assignment_turned_in_outlined,
                                    iconBg: Colors.white,
                                    iconColor: const Color(0xFF543A9C),
                                    onTap: widget.onRevisionMockTestsTap,
                                  ),
                                  const SizedBox(height: 6),
                                  _RevisionRowCard(
                                    title: 'Important Questions',
                                    subtitle:
                                        'Exam-focused ${_subjectTitle()} questions',
                                    bgColor: Colors.white,
                                    icon: Icons.help_outline_rounded,
                                    iconBg: const Color(0xFFE2F3E9),
                                    iconColor: const Color(0xFF186148),
                                    onTap: widget.onRevisionMockTestsTap,
                                  ),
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
                    borderRadius: BorderRadius.circular(27),
                    onTap: () => _openChapter(resumeChapter.number),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            _tabIndex == 0
                                ? 'Continue chapter'
                                : 'Start Revision',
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

class _SegmentedTabBar extends StatelessWidget {
  const _SegmentedTabBar({required this.tabIndex, required this.onChanged});

  final int tabIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE7EFFC),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFCFDEF8)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: tabIndex == 0
                ? Alignment.centerLeft
                : Alignment.centerRight,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.49,
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF245BF5), Color(0xFF15358F)],
                  ),
                  borderRadius: BorderRadius.circular(19),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _TabPill(
                  label: 'Chapters',
                  icon: Icons.menu_book_outlined,
                  selected: tabIndex == 0,
                  onTap: () => onChanged(0),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TabPill(
                  label: 'Revision',
                  icon: Icons.refresh_rounded,
                  selected: tabIndex == 1,
                  onTap: () => onChanged(1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: SizedBox(
          height: 38,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : const Color(0xFF101323),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : const Color(0xFF101323),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.chapter, required this.onTap});

  final SubjectChapter chapter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final numLabel = chapter.number.toString().padLeft(2, '0');
    final (
      statusLabel,
      icon,
      iconBg,
      iconColor,
      pillBg,
      pillText,
    ) = switch (chapter.status) {
      ChapterStatus.completed => (
        'Completed',
        Icons.check_rounded,
        const Color(0xFFE2F3E9),
        const Color(0xFF186148),
        const Color(0xFFE8F2DF),
        'Done',
      ),
      ChapterStatus.inProgress => (
        'In progress',
        Icons.graphic_eq,
        const Color(0xFFE8EEFF),
        const Color(0xFF203DB7),
        const Color(0xFFE9EEFF),
        'Resume',
      ),
      ChapterStatus.notStarted => (
        'Not started',
        Icons.bolt_outlined,
        const Color(0xFFF0EBFF),
        const Color(0xFF543A9C),
        null,
        null,
      ),
    };

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFFDEDFD8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.title,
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
                        '$numLabel · $statusLabel · ${chapter.audioVoices} audio voices',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4D566A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (pillBg != null && pillText != null)
                  Container(
                    width: 78,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      pillText,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF101323),
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Color(0xFF101323),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MockTestsBannerCard extends StatelessWidget {
  const _MockTestsBannerCard({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEE7FA),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFFDEDFD8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    size: 20,
                    color: Color(0xFF543A9C),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chapter mock tests',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF101323),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '5 SCERT practice tests available',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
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
                  color: Color(0xFF101323),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RevisionRowCard extends StatelessWidget {
  const _RevisionRowCard({
    required this.title,
    required this.subtitle,
    required this.bgColor,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Color bgColor;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFFDEDFD8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF101323),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4D566A),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: Color(0xFF101323),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
