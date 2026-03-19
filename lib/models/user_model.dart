// lib/models/user_model.dart
// Represents an app user (renter or item owner)

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? bio;
  final String? location;
  final double rating;
  final int reviewCount;
  final int itemsListed;
  final int totalRentals;
  final bool isVerified;
  final DateTime joinedDate;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.bio,
    this.location,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.itemsListed = 0,
    this.totalRentals = 0,
    this.isVerified = false,
    required this.joinedDate,
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    String? bio,
    String? location,
    bool? isVerified,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      rating: rating,
      reviewCount: reviewCount,
      itemsListed: itemsListed,
      totalRentals: totalRentals,
      isVerified: isVerified ?? this.isVerified,
      joinedDate: joinedDate,
    );
  }
}
