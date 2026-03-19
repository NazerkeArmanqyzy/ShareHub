// lib/models/rental_item_model.dart
// Represents an item available for rent on the platform

class RentalItemModel {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String categoryName;
  final double pricePerDay;
  final double deposit;
  final List<String> imageUrls;
  final String ownerId;
  final String ownerName;
  final String? ownerAvatarUrl;
  final double ownerRating;
  final double distanceKm;
  final String location;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final List<String> features;
  final bool isFeatured;

  const RentalItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.pricePerDay,
    this.deposit = 0,
    required this.imageUrls,
    required this.ownerId,
    required this.ownerName,
    this.ownerAvatarUrl,
    this.ownerRating = 5.0,
    required this.distanceKm,
    required this.location,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    this.features = const [],
    this.isFeatured = false,
  });

  RentalItemModel copyWith({bool? isAvailable}) {
    return RentalItemModel(
      id: id,
      title: title,
      description: description,
      categoryId: categoryId,
      categoryName: categoryName,
      pricePerDay: pricePerDay,
      deposit: deposit,
      imageUrls: imageUrls,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerAvatarUrl: ownerAvatarUrl,
      ownerRating: ownerRating,
      distanceKm: distanceKm,
      location: location,
      rating: rating,
      reviewCount: reviewCount,
      isAvailable: isAvailable ?? this.isAvailable,
      features: features,
      isFeatured: isFeatured,
    );
  }
}
