import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../design_system/motion/motion.dart';
import '../../../../ui/components/tudio_navigation_bars.dart';
import '../../../../ui/components/tudio_setup_content_entrance.dart';
import '../controllers/notifications_controller.dart';

/// MagicPath `Frame17Notifications` / Stitch `17 · Notifications` screen for
/// `newDesign`.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final todayItems = items
        .where((i) => i.section == NotificationSection.today)
        .toList(growable: false);
    final earlierItems = items
        .where((i) => i.section == NotificationSection.earlier)
        .toList(growable: false);

    return Scaffold(
      key: const ValueKey('v2-notifications-screen'),
      backgroundColor: const Color(0xFFF8FAFE),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: TudioBackTopBar(
                title: 'Back',
                trailingBadge: 'CLASS 10',
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(RoutePaths.home);
                  }
                },
              ),
            ),
            Expanded(
              child: TudioSetupContentEntrance(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        letterSpacing: -1.84,
                        color: Color(0xFF101B35),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Lesson, practice and app updates.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4A5A74),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Today',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF101B35),
                          ),
                        ),
                        AppPressable(
                          child: Material(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: notifier.markAllAsRead,
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Mark all as read',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF102450),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...todayItems.asMap().entries.map(
                      (entry) => AppReveal(
                        index: entry.key,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppPressable(
                            child: _NotificationV2Card(
                              item: entry.value,
                              onTap: () => notifier.markAsRead(entry.value.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Earlier',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101B35),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...earlierItems.asMap().entries.map(
                      (entry) => AppReveal(
                        index: todayItems.length + entry.key,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppPressable(
                            child: _NotificationV2Card(
                              item: entry.value,
                              onTap: () => notifier.markAsRead(entry.value.id),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationV2Card extends StatelessWidget {
  const _NotificationV2Card({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  IconData _iconFor(NotificationIconKind kind) {
    switch (kind) {
      case NotificationIconKind.book:
        return Icons.menu_book_rounded;
      case NotificationIconKind.document:
        return Icons.description_outlined;
      case NotificationIconKind.check:
        return Icons.check_rounded;
      case NotificationIconKind.globe:
        return Icons.public_rounded;
      case NotificationIconKind.bell:
        return Icons.notifications_none_rounded;
    }
  }

  Color _badgeColorFor(NotificationItem item) {
    switch (item.id) {
      case 'notif-1':
        return const Color(0xFFDCEAFF);
      case 'notif-2':
      case 'notif-6':
        return const Color(0xFFEAF1FF);
      case 'notif-3':
        return const Color(0xFFEAE2FF);
      case 'notif-4':
        return const Color(0xFFD8F4E7);
      case 'notif-5':
        return const Color(0xFFE8F5A9);
      default:
        return item.chipColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.isUnread ? const Color(0xFFEAF1FF) : Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 78),
          padding: const EdgeInsets.fromLTRB(11, 10, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFDFE7F3)),
          ),
          child: Row(
            children: [
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: _badgeColorFor(item),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  _iconFor(item.iconKind),
                  size: 19,
                  color: const Color(0xFF102450),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4A5A74),
                            ),
                          ),
                        ),
                        Text(
                          item.timeLabel,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF4A5A74),
                          ),
                        ),
                        if (item.isUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF245BF5),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101B35),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4A5A74),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
