import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/motion/motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/subject_catalog.dart';
import '../models/subject_item.dart';
import 'subject_detail_screen.dart';

class _SubjectCardStyle {
  const _SubjectCardStyle({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.pillBg,
    required this.subtitleFallback,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color pillBg;
  final String subtitleFallback;
}

const Map<String, _SubjectCardStyle> _kSubjectStyles = {
  'math': _SubjectCardStyle(
    icon: Icons.calculate_outlined,
    iconColor: Color(0xFF203DB7),
    iconBg: Color(0xFFE8EEFF),
    pillBg: Color(0xFFE9EEFF),
    subtitleFallback: 'Algebra & Geometry',
  ),
  'physics': _SubjectCardStyle(
    icon: Icons.blur_circular_rounded,
    iconColor: Color(0xFF543A9C),
    iconBg: Color(0xFFF0EBFF),
    pillBg: Color(0xFFEEE7FA),
    subtitleFallback: 'Waves & Optics',
  ),
  'chemistry': _SubjectCardStyle(
    icon: Icons.science_outlined,
    iconColor: Color(0xFF814815),
    iconBg: Color(0xFFFFF0D9),
    pillBg: Color(0xFFFFF0DF),
    subtitleFallback: 'Periodic Table & Mole',
  ),
  'biology': _SubjectCardStyle(
    icon: Icons.eco_outlined,
    iconColor: Color(0xFF186148),
    iconBg: Color(0xFFE2F3E9),
    pillBg: Color(0xFFE8F2DF),
    subtitleFallback: 'Genetics & Cells',
  ),
  'english': _SubjectCardStyle(
    icon: Icons.menu_book_rounded,
    iconColor: Color(0xFF87490F),
    iconBg: Color(0xFFFFF0DF),
    pillBg: Color(0xFFFFF0DF),
    subtitleFallback: 'Prose, Poetry & Grammar',
  ),
  'malayalam': _SubjectCardStyle(
    icon: Icons.forum_rounded,
    iconColor: Color(0xFF153DCB),
    iconBg: Color(0xFFE9EEFF),
    pillBg: Color(0xFFE9EEFF),
    subtitleFallback: 'Malayalam Literature',
  ),
};

/// MagicPath `Frame06Subjects` / Stitch `06 · Subjects` screen for `newDesign`.
class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final normalized = _query.trim().toLowerCase();
    final filtered = kSubjectsCatalog
        .where((subject) {
          if (normalized.isEmpty) return true;
          final title = subject.localizedTitle(l10n).toLowerCase();
          final style = _kSubjectStyles[subject.id];
          final subtitle =
              (style?.subtitleFallback ?? subject.localizedSubtitle(l10n))
                  .toLowerCase();
          return title.contains(normalized) ||
              subtitle.contains(normalized) ||
              subject.id.toLowerCase().contains(normalized);
        })
        .toList(growable: false);

    return Scaffold(
      key: const ValueKey('v2-subjects-screen'),
      backgroundColor: const Color(0xFFFAF9F4),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 108),
          children: [
            const Text(
              'Explore subjects',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 34,
                fontWeight: FontWeight.w800,
                height: 1.18,
                letterSpacing: -1.5,
                color: Color(0xFF11162A),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Choose a subject to keep learning.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.3,
                color: Color(0xFF4D566A),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFE4E5E0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: Color(0xFF153DCB)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF11162A),
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Filter subjects…',
                        hintStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4D566A),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...filtered.asMap().entries.map((entry) {
              final index = entry.key;
              final subject = entry.value;
              final style =
                  _kSubjectStyles[subject.id] ??
                  const _SubjectCardStyle(
                    icon: Icons.menu_book_rounded,
                    iconColor: Color(0xFF153DCB),
                    iconBg: Color(0xFFE8EEFF),
                    pillBg: Color(0xFFE9EEFF),
                    subtitleFallback: '',
                  );
              final slug = subjectSlugForExploreId(subject.id);
              final subtitle = style.subtitleFallback.isNotEmpty
                  ? style.subtitleFallback
                  : subject.localizedSubtitle(l10n);

              return AppReveal(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AppPressable(
                    child: Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerDown: (_) {
                        final router = GoRouter.maybeOf(context);
                        if (router == null) return;
                        final detail = findSubjectBySlug(slug);
                        warmUpSubjectSheet(
                          context,
                          cacheKey: '$slug:0',
                          slug: slug,
                          fallbackIconAsset: subject.iconAsset,
                          builder: detail == null
                              ? null
                              : () => SubjectDetailScreen(
                                  subject: detail,
                                  onMockTestsTap: () => router.push(
                                    '/subjects/${detail.slug}/chapters/1/mock-test',
                                  ),
                                  onRevisionMockTestsTap: () => router.push(
                                    '/subjects/${detail.slug}/chapters/1/mock-test',
                                  ),
                                ),
                        );
                      },
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => context.push('/subjects/$slug'),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 80),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFE7E5DB),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: style.iconBg,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    style.icon,
                                    size: 26,
                                    color: style.iconColor,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        subject.localizedTitle(l10n),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: subject.isMalayalamScript
                                              ? 'NotoSansMalayalam'
                                              : 'Inter',
                                          fontSize: 15,
                                          fontWeight: subject.isMalayalamScript
                                              ? FontWeight.w500
                                              : FontWeight.w700,
                                          color: const Color(0xFF101323),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF4D566A),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(3),
                                        child: SizedBox(
                                          height: 5,
                                          width: double.infinity,
                                          child: ColoredBox(
                                            color: const Color(0xFFE7EAF4),
                                            child: AppProgressFill(
                                              progress: (subject.percent / 100)
                                                  .clamp(0.0, 1.0),
                                              child: const SizedBox.expand(
                                                child: ColoredBox(
                                                  color: Color(0xFF153DCB),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 62,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: style.pillBg,
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: AppNumberFlip(
                                    value: subject.percent,
                                    suffix: '%',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF101323),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 22,
                                  color: Color(0xFF101323),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
