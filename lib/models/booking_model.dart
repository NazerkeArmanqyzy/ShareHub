// lib/models/booking_model.dart
// Represents a rental booking/reservation

enum BookingStatus { upcoming, active, completed, cancelled }

class BookingModel {
  final String id;
  final String itemId;
  final String itemTitle;
  final String itemImageUrl;
  final String renterId;
  final String ownerId;
  final String ownerName;
  final DateTime startDate;
  final DateTime endDate;
  final double pricePerDay;
  final double serviceFee;
  final double deposit;
  final double totalAmount;
  final BookingStatus status;
  final String? pickupLocation;
  final bool hasSmartLocker;
  final String? lockerCode;

  const BookingModel({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.itemImageUrl,
    required this.renterId,
    required this.ownerId,
    required this.ownerName,
    required this.startDate,
    required this.endDate,
    required this.pricePerDay,
    this.serviceFee = 0,
    this.deposit = 0,
    required this.totalAmount,
    this.status = BookingStatus.upcoming,
    this.pickupLocation,
    this.hasSmartLocker = false,
    this.lockerCode,
  });

  int get daysCount => endDate.difference(startDate).inDays;

  String get statusLabel {
    switch (status) {
      case BookingStatus.upcoming:
        return 'Upcoming';
      case BookingStatus.active:
        return 'Active';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}
