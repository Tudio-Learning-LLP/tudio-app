import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../design_system/motion/motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../subjects/data/subject_catalog.dart';

const Color _kCanvas = Color(0xFFFAF9F4);
const Color _kSurface = Colors.white;
const Color _kBorder = Color(0xFFE4E5E0);
const Color _kPrimary = Color(0xFF153DCB);
const Color _kTextPrimary = Color(0xFF11162A);
const Color _kTextSecondary = Color(0xFF4D566A);
const Color _kIconChipBg = Color(0xFFE8EEFF);

/// Live search screen over real subjects and chapters from
/// [kSubjectDetailCatalog]. Handles both `/search` and `/search/results`.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  late String _query = widget.initialQuery;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final normalized = _query.trim().toLowerCase();

    final matchingSubjects = kSubjectDetailCatalog
        .where((subject) {
          if (normalized.isEmpty) return true;
          final title = subject.exploreItem.localizedTitle(l10n).toLowerCase();
          final subtitle = subject.exploreItem
              .localizedSubtitle(l10n)
              .toLowerCase();
          return title.contains(normalized) ||
              subtitle.contains(normalized) ||
              subject.slug.contains(normalized);
        })
        .toList(growable: false);

    final matchingChapters = normalized.isEmpty
        ? const <({SubjectDetailData subject, SubjectChapter chapter})>[]
        : [
            for (final subject in kSubjectDetailCatalog)
              for (final chapter in subject.chapters)
                if (chapter.title.toLowerCase().contains(normalized))
                  (subject: subject, chapter: chapter),
          ];

    final hasResults =
        matchingSubjects.isNotEmpty || matchingChapters.isNotEmpty;

    return Scaffold(
      key: const ValueKey('v2-search-screen'),
      backgroundColor: _kCanvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
              child: TudioBackTopBar(title: 'Search', onBack: _onBack),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _kSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _kBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 20,
                      color: _kPrimary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('v2-search-input'),
                        controller: _controller,
                        autofocus: widget.initialQuery.isEmpty,
                        textInputAction: TextInputAction.search,
                        onChanged: (value) => setState(() => _query = value),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _kTextPrimary,
                        ),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          hintText: l10n.homeSearchHint,
                          hintStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _kTextSecondary,
                          ),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: _kTextSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: !hasResults
                  ? Center(
                      key: const ValueKey('v2-search-empty'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'No subjects or chapters found for "$_query".',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: _kTextSecondary,
                          ),
                        ),
                      ),
                    )
                  : ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                      children: [
                        if (matchingSubjects.isNotEmpty) ...[
                          Text(
                            normalized.isEmpty ? 'Subjects' : 'Matching subjects',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _kTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < matchingSubjects.length; i++)
                            AppReveal(
                              index: i,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: AppPressable(
                                  child: _SearchResultTile(
                                    icon: Icons.menu_book_rounded,
                                    title: matchingSubjects[i].exploreItem
                                        .localizedTitle(l10n),
                                    subtitle: matchingSubjects[i].exploreItem
                                        .localizedSubtitle(l10n),
                                    isMalayalam:
                                        matchingSubjects[i].isMalayalamScript,
                                    onTap: () => context.push(
                                      '/subjects/${matchingSubjects[i].slug}',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                        if (matchingChapters.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Matching chapters',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _kTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < matchingChapters.length; i++)
                            AppReveal(
                              index: i,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: AppPressable(
                                  child: _SearchResultTile(
                                    icon: Icons.headphones_rounded,
                                    title: matchingChapters[i].chapter.title,
                                    subtitle:
                                        '${matchingChapters[i].subject.exploreItem.localizedTitle(l10n)} · Chapter ${matchingChapters[i].chapter.number}',
                                    isMalayalam: matchingChapters[i]
                                        .subject
                                        .isMalayalamScript,
                                    onTap: () => context.push(
                                      '/subjects/${matchingChapters[i].subject.slug}/chapters/${matchingChapters[i].chapter.number}',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isMalayalam,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isMalayalam;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fontFamily = isMalayalam ? 'NotoSansMalayalam' : 'Inter';
    return Material(
      color: _kSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: _kBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _kIconChipBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: _kPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: _kTextSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
