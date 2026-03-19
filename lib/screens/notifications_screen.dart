// lib/screens/notifications_screen.dart
// In-app notification center

import 'package:flutter/material.dart';

import '../models/notification_model.dart';
import '../services/app_controller.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppController.instance,
      builder: (context, _) {
        final controller = AppController.instance;
        final notifications = controller.notifications;

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor(context),
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (controller.unreadNotificationCount > 0)
                TextButton(
                  onPressed: controller.markAllNotificationsRead,
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          body: notifications.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications',
                  subtitle:
                      'You are all caught up. Booking updates and messages will appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Text(
                        'Notifications keep you updated about bookings, messages, reviews, and account activity.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.secondaryTextColor(context),
                        ),
                      );
                    }

                    final notification = notifications[index - 1];
                    return _NotificationCard(
                      notification: notification,
                      onTap: () => _openNotification(context, notification),
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _openNotification(
    BuildContext context,
    NotificationItem notification,
  ) async {
    final controller = AppController.instance;
    await controller.markNotificationRead(notification.id);
    if (!context.mounted) return;

    switch (notification.type) {
      case NotificationType.booking:
        Navigator.pushNamed(context, AppConstants.rentals);
        return;
      case NotificationType.message:
        Navigator.pushNamed(context, AppConstants.chat);
        return;
      case NotificationType.review:
      case NotificationType.promo:
      case NotificationType.system:
        if (notification.actionId != null) {
          final item = controller.itemById(notification.actionId!);
          if (item != null) {
            Navigator.pushNamed(
              context,
              AppConstants.itemDetail,
              arguments: item,
            );
            return;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(notification.body)),
        );
    }
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  Color _typeColor(NotificationType type) {
    switch (type) {
      case NotificationType.booking:
        return AppColors.primary;
      case NotificationType.message:
        return AppColors.info;
      case NotificationType.review:
        return AppColors.warning;
      case NotificationType.promo:
        return AppColors.success;
      case NotificationType.system:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(notification.type);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppTheme.surfaceColor(context)
              : AppColors.primary.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: notification.isRead
              ? null
              : Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(notification.typeIcon, color: color, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notification.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: AppTheme.primaryTextColor(context),
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.secondaryTextColor(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _timeAgo(notification.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.hintColor(context),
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

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return AppHelpers.formatShortDate(dt);
  }
}
