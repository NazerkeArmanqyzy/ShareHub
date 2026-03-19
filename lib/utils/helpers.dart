// lib/utils/helpers.dart
// Utility functions used across the app

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppHelpers {
  /// Format currency to display format
  static String formatPrice(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }

  /// Format date to readable string
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format short date
  static String formatShortDate(DateTime date) {
    return DateFormat('MMM dd').format(date);
  }

  /// Calculate number of days between two dates
  static int daysBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays;
  }

  /// Calculate total rental price
  static double calculateTotal(double dailyPrice, int days, double deposit) {
    final rental = dailyPrice * days;
    final serviceFee = rental * 0.12;
    return rental + serviceFee + deposit;
  }

  /// Format distance
  static String formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).toInt()}m away';
    }
    return '${km.toStringAsFixed(1)}km away';
  }

  /// Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static bool isAssetImage(String path) {
    final normalized = path.trim().toLowerCase();
    return !(normalized.startsWith('http://') ||
        normalized.startsWith('https://'));
  }

  static ImageProvider<Object> imageProvider(String path) {
    if (isAssetImage(path)) {
      return AssetImage(path);
    }
    return NetworkImage(path);
  }

  static Widget itemImage(
    String path, {
    required double width,
    required double height,
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    Widget? errorWidget,
  }) {
    if (isAssetImage(path)) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
      );
    }
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, __, ___) => errorWidget ?? const SizedBox.shrink(),
    );
  }
}
