// lib/models/notification_model.dart
// Represents an in-app notification

import 'package:flutter/material.dart';

enum NotificationType { booking, message, review, promo, system }

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? actionId; // item or booking id to navigate to

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionId,
  });

  IconData get typeIcon {
    switch (type) {
      case NotificationType.booking:
        return Icons.inventory_2_outlined;
      case NotificationType.message:
        return Icons.chat_bubble_outline_rounded;
      case NotificationType.review:
        return Icons.star_outline_rounded;
      case NotificationType.promo:
        return Icons.local_offer_outlined;
      case NotificationType.system:
        return Icons.notifications_none_rounded;
    }
  }
}
