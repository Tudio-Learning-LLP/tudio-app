import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `list-single` (`10211027291994324882`).
class TudioSingleLineListItem extends StatelessWidget {
  const TudioSingleLineListItem({super.key, required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TudioColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: TudioRadius.mdAll,
        side: BorderSide(color: TudioColors.outlineSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(title, style: TudioTypography.bodyMd()),
        ),
      ),
    );
  }
}

/// Stitch `list-two-line` (`10211027291994324882`).
class TudioTwoLineListItem extends StatelessWidget {
  const TudioTwoLineListItem({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TudioColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: TudioRadius.lgAll,
        side: BorderSide(color: TudioColors.outlineSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TudioTypography.titleMd()),
              const SizedBox(height: 2),
              Text(subtitle, style: TudioTypography.bodySm()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stitch `list-leading-icon` (`10211027291994324882`).
class TudioLeadingIconListItem extends StatelessWidget {
  const TudioLeadingIconListItem({
    super.key,
    required this.icon,
    required this.title,
    this.iconBackground = TudioColors.surfaceBlueSoft,
    this.iconColor = TudioColors.primary,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Color iconBackground;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TudioColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: TudioRadius.lgAll,
        side: BorderSide(color: TudioColors.outlineSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: TudioTypography.bodyMd())),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stitch `list-trailing-action` (`10211027291994324882`).
class TudioTrailingActionListItem extends StatelessWidget {
  const TudioTrailingActionListItem({
    super.key,
    required this.title,
    required this.actionIcon,
    required this.actionTooltip,
    required this.onAction,
  });

  final String title;
  final IconData actionIcon;
  final String actionTooltip;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: TudioColors.surfaceCard,
        borderRadius: TudioRadius.lgAll,
        border: Border.all(color: TudioColors.outlineSubtle),
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: TudioTypography.bodyMd())),
          const SizedBox(width: 12),
          SizedBox(
            width: 36,
            height: 36,
            child: IconButton(
              onPressed: onAction,
              tooltip: actionTooltip,
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                backgroundColor: TudioColors.surfacePill,
                foregroundColor: TudioColors.onSurfacePill,
              ),
              icon: Icon(actionIcon, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch `list-interactive` (`10211027291994324882`).
class TudioInteractiveListItem extends StatelessWidget {
  const TudioInteractiveListItem({
    super.key,
    required this.title,
    required this.onTap,
    this.isActive = false,
  });

  final String title;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? TudioColors.surfaceBlueSoft : TudioColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: TudioRadius.lgAll,
        side: BorderSide(
          color: isActive ? TudioColors.primary : TudioColors.outlineSubtle,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TudioTypography.titleMd().copyWith(
                    color: isActive
                        ? TudioColors.primary
                        : TudioColors.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: isActive
                    ? TudioColors.primary
                    : TudioColors.onSurfaceMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
