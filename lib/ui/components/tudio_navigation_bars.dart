import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../design_system/motion/motion.dart';
import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';
import 'tudio_icon_button.dart';

/// Stitch `navigation-app-bar` (`10211027291994324882`):
/// `40x40` pill back button + `title-md`, optional trailing pill badge.
class TudioAppBar extends StatelessWidget {
  const TudioAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailingBadge,
  });

  final String title;
  final VoidCallback? onBack;
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TudioSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                TudioIconButton(
                  icon: Icons.chevron_left,
                  semanticsLabel: 'Go back',
                  onPressed: onBack,
                ),
                const SizedBox(width: TudioSpacing.md),
              ],
              Text(title, style: TudioTypography.titleMd()),
            ],
          ),
          if (trailingBadge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: const BoxDecoration(
                color: TudioColors.surfacePill,
                borderRadius: TudioRadius.fullAll,
              ),
              child: Text(trailingBadge!, style: TudioTypography.labelMd()),
            ),
        ],
      ),
    );
  }
}

/// Stitch `navigation-home-header` (`10211027291994324882`):
/// `Class 10 | Kerala SCERT` + `40x40` notification circle with primary dot.
class TudioHomeHeader extends StatelessWidget {
  const TudioHomeHeader({
    super.key,
    required this.classLabel,
    required this.syllabusLabel,
    required this.onNotificationsTap,
    this.hasUnread = true,
  });

  final String classLabel;
  final String syllabusLabel;
  final VoidCallback onNotificationsTap;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TudioSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(classLabel, style: TudioTypography.labelLg()),
              const SizedBox(width: TudioSpacing.sm),
              Text(
                '|',
                style: TudioTypography.bodySm().copyWith(
                  color: TudioColors.outline,
                ),
              ),
              const SizedBox(width: TudioSpacing.sm),
              Text(syllabusLabel, style: TudioTypography.bodySm()),
            ],
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              children: [
                IconButton(
                  onPressed: onNotificationsTap,
                  tooltip: 'Notifications',
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    backgroundColor: TudioColors.surfaceCard,
                    side: const BorderSide(color: TudioColors.outlineSubtle),
                    shape: const CircleBorder(),
                  ),
                  icon: const Icon(
                    Icons.notifications_outlined,
                    size: 20,
                    color: TudioColors.onSurface,
                  ),
                ),
                if (hasUnread)
                  Positioned(
                    top: 8,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: TudioColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared top bar for V2 sub-screens with back navigation:
/// `40×40` `#EEEFF9` circular chevron-left button + `15px` bold title +
/// optional trailing pill badge or custom trailing widget.
class TudioBackTopBar extends StatelessWidget {
  const TudioBackTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.trailingBadge,
    this.trailingWidget,
    this.badgeColor = const Color(0xFFEEEFF9),
    this.badgeTextColor = const Color(0xFF101323),
  });

  final String title;
  final VoidCallback onBack;
  final String? trailingBadge;
  final Widget? trailingWidget;
  final Color badgeColor;
  final Color badgeTextColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: Material(
            color: const Color(0xFFEEEFF9),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const Icon(
                Icons.chevron_left_rounded,
                size: 22,
                color: Color(0xFF101323),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF101323),
            ),
          ),
        ),
        if (trailingWidget != null)
          trailingWidget!
        else if (trailingBadge != null)
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              trailingBadge!,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: badgeTextColor,
              ),
            ),
          ),
      ],
    );
  }
}

/// Shared top bar for the 4 `newDesign` shell screens (Home, GK, Learn, Profile):
/// `Class 10 | Kerala SCERT · 2026–27` on the left + `44×44` notification button
/// with unread dot on the right.
class TudioShellTopBar extends StatelessWidget {
  const TudioShellTopBar({
    super.key,
    this.classLabel = 'Class 10',
    this.syllabusLabel = 'Kerala SCERT · 2026–27',
    required this.onNotificationsTap,
    this.hasUnread = true,
  });

  final String classLabel;
  final String syllabusLabel;
  final VoidCallback onNotificationsTap;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            children: [
              Text(
                classLabel,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF11162A),
                ),
              ),
              Container(
                width: 1,
                height: 11,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: const Color(0xFFD1D3DA),
              ),
              Flexible(
                child: Text(
                  syllabusLabel,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4D566A),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 44,
          height: 44,
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: Color(0xFFE4E5E0)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: onNotificationsTap,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    size: 20,
                    color: Color(0xFF11162A),
                  ),
                  if (hasUnread)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD92D45),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TudioBottomNavItem {
  const TudioBottomNavItem({
    required this.icon,
    required this.label,
    required this.branchIndex,
  });

  final IconData icon;
  final String label;
  final int branchIndex;
}

/// Stitch `navigation-bottom-nav` (`10211027291994324882`):
/// `bg-surface-card`, `border-outline-subtle`, `rounded-full`, `p-1.5` (6px),
/// 5 equal columns (`h-12` = 48px) with `bg-primary` (`#163CCB`) active pill
/// and icon + `label-sm` stacked vertically.
class TudioBottomNavBar extends StatelessWidget {
  const TudioBottomNavBar({
    super.key,
    required this.selectedBranchIndex,
    required this.items,
    required this.onSelected,
  });

  final int selectedBranchIndex;
  final List<TudioBottomNavItem> items;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final activeSlotIndex = items.indexWhere(
      (item) => item.branchIndex == selectedBranchIndex,
    );

    return Container(
      key: const ValueKey('shell-v2-nav-bar'),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: TudioColors.surfaceCard,
        borderRadius: TudioRadius.fullAll,
        border: Border.all(color: TudioColors.outlineSubtle),
        boxShadow: [
          BoxShadow(
            color: TudioColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SizedBox(
        height: 48,
        child: AppSwipeableSelection(
          slotCount: items.length,
          selectedIndex: activeSlotIndex < 0 ? 0 : activeSlotIndex,
          onSelected: (slot) {
            if (slot >= 0 && slot < items.length) {
              onSelected(items[slot].branchIndex);
            }
          },
          child: Stack(
            children: [
              if (activeSlotIndex >= 0 && items.length >= 2)
                Positioned.fill(
                  child: AppSlidingPill(
                    slotCount: items.length,
                    selectedIndex: activeSlotIndex,
                    color: TudioColors.primary,
                    stretchFactor: AppMotion.activePillStretch,
                  ),
                ),
              Row(
                children: items
                    .map((item) {
                      final selected = item.branchIndex == selectedBranchIndex;
                      return Expanded(
                        child: InkWell(
                          key: ValueKey('shell-v2-tab-${item.branchIndex}'),
                          onTap: () {
                            if (!selected) {
                              try {
                                HapticFeedback.selectionClick();
                              } catch (_) {
                                // Guard platforms/tests without haptic support.
                              }
                            }
                            onSelected(item.branchIndex);
                          },
                          borderRadius: TudioRadius.fullAll,
                          child: SizedBox(
                            height: 48,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppDockMotion(
                                  selected: selected,
                                  peakScale: 1.18,
                                  child: Icon(
                                    item.icon,
                                    size: 19,
                                    color: selected
                                        ? TudioColors.onPrimary
                                        : TudioColors.onSurfaceMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AnimatedDefaultTextStyle(
                                  duration: AppMotion.fast,
                                  curve: AppMotion.standard,
                                  style: TudioTypography.labelSm().copyWith(
                                    fontSize: 10,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: selected
                                        ? TudioColors.onPrimary
                                        : TudioColors.onSurfaceMuted,
                                  ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
