// lib/services/mock_data_service.dart
// Provides all mock data for the app. Replace with real API calls in production.

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/rental_item_model.dart';
import '../models/booking_model.dart';
import '../models/category_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class MockDataService {
  // ── Current logged-in user ──────────────────────────────────────────────
  static final UserModel currentUser = UserModel(
    id: 'u001',
    name: 'Alex Johnson',
    email: 'alex.johnson@university.edu',
    avatarUrl: 'https://i.pravatar.cc/150?img=12',
    bio: 'CS student @ Stanford. I love sharing resources with my community!',
    location: 'Palo Alto, CA',
    rating: 4.8,
    reviewCount: 24,
    itemsListed: 7,
    totalRentals: 18,
    isVerified: true,
    joinedDate: DateTime(2023, 9, 1),
  );

  // ── Categories ─────────────────────────────────────────────────────────
  static final List<CategoryModel> categories = [
    const CategoryModel(
      id: 'all',
      name: 'All',
      icon: Icons.grid_view_rounded,
      color: AppColors.primary,
      itemCount: 120,
    ),
    const CategoryModel(
      id: 'tools',
      name: 'Tools',
      icon: Icons.build_rounded,
      color: AppColors.catTools,
      itemCount: 34,
    ),
    const CategoryModel(
      id: 'cameras',
      name: 'Cameras',
      icon: Icons.camera_alt_rounded,
      color: AppColors.catCameras,
      itemCount: 21,
    ),
    const CategoryModel(
      id: 'camping',
      name: 'Camping',
      icon: Icons.cabin_rounded,
      color: AppColors.catCamping,
      itemCount: 18,
    ),
    const CategoryModel(
      id: 'sports',
      name: 'Sports',
      icon: Icons.sports_basketball_rounded,
      color: AppColors.catSports,
      itemCount: 29,
    ),
    const CategoryModel(
      id: 'electronics',
      name: 'Electronics',
      icon: Icons.devices_rounded,
      color: AppColors.catElectronics,
      itemCount: 42,
    ),
    const CategoryModel(
      id: 'home',
      name: 'Home',
      icon: Icons.weekend_rounded,
      color: AppColors.catHome,
      itemCount: 15,
    ),
  ];

  // ── Rental Items ────────────────────────────────────────────────────────
  static final List<RentalItemModel> allItems = [
    const RentalItemModel(
      id: 'i001',
      title: 'Sony A7 III Camera',
      description:
          'Professional full-frame mirrorless camera. Perfect for photography projects, events, and creative work. Comes with 28-70mm kit lens and extra battery. I clean and inspect before every rental.',
      categoryId: 'cameras',
      categoryName: 'Cameras',
      pricePerDay: 45.0,
      deposit: 150.0,
      imageUrls: [
        AppAssets.productSquareArtwork,
        AppAssets.productSquareArtwork,
        AppAssets.productSquareArtwork,
      ],
      ownerId: 'u002',
      ownerName: 'Maya Chen',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=5',
      ownerRating: 4.9,
      distanceKm: 0.8,
      location: 'Stanford Campus',
      rating: 4.9,
      reviewCount: 31,
      features: [
        'Full-frame sensor',
        '4K video',
        'Includes lens',
        'Extra battery'
      ],
      isFeatured: true,
    ),
    const RentalItemModel(
      id: 'i002',
      title: 'DeWalt Drill Set',
      description:
          'Complete cordless drill set with 2 batteries, charger, and 50-piece bit kit. Great for home projects and DIY work.',
      categoryId: 'tools',
      categoryName: 'Tools',
      pricePerDay: 18.0,
      deposit: 60.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1504148455328-c376907d081c?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1586864387967-d02ef85d93e8?auto=format&fit=crop&w=900&q=80',
      ],
      ownerId: 'u003',
      ownerName: 'James Park',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=3',
      ownerRating: 4.7,
      distanceKm: 1.2,
      location: 'University Ave',
      rating: 4.7,
      reviewCount: 19,
      features: ['2 batteries', 'Bit kit included', '20V max'],
    ),
    const RentalItemModel(
      id: 'i003',
      title: '4-Person Camping Tent',
      description:
          'REI Co-op Kingdom 4 tent. Waterproof, easy setup, with full coverage rainfly. Perfect for weekend camping trips.',
      categoryId: 'camping',
      categoryName: 'Camping',
      pricePerDay: 25.0,
      deposit: 80.0,
      imageUrls: [
        AppAssets.productSquareArtwork,
        AppAssets.productSquareArtwork,
      ],
      ownerId: 'u004',
      ownerName: 'Sofia Torres',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=9',
      ownerRating: 4.8,
      distanceKm: 2.1,
      location: 'El Camino Real',
      rating: 4.8,
      reviewCount: 14,
      features: ['Sleeps 4', 'Waterproof', 'Easy setup', 'Rainfly included'],
      isFeatured: true,
    ),
    const RentalItemModel(
      id: 'i004',
      title: 'DJI Mini 3 Pro Drone',
      description:
          'Compact and lightweight drone with 4K/60fps camera. Obstacle avoidance sensors. Great for aerial photography and videography.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      pricePerDay: 55.0,
      deposit: 200.0,
      imageUrls: [
        AppAssets.productSquareArtwork,
        AppAssets.productSquareArtwork,
      ],
      ownerId: 'u005',
      ownerName: 'Liam Davis',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=7',
      ownerRating: 5.0,
      distanceKm: 0.5,
      location: 'Campus Drive',
      rating: 5.0,
      reviewCount: 22,
      features: [
        '4K/60fps',
        'Obstacle avoidance',
        'Controller included',
        '3 batteries'
      ],
      isFeatured: true,
    ),
    const RentalItemModel(
      id: 'i005',
      title: 'Mountain Bike (Trek)',
      description:
          'Trek Marlin 7 29" mountain bike. Hydraulic disc brakes, 24-speed, perfect for trails and commuting.',
      categoryId: 'sports',
      categoryName: 'Sports',
      pricePerDay: 22.0,
      deposit: 75.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1541625602330-2277a4c46182?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1511994298241-608e28f14fde?auto=format&fit=crop&w=900&q=80',
      ],
      ownerId: 'u006',
      ownerName: 'Priya Singh',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=47',
      ownerRating: 4.6,
      distanceKm: 1.8,
      location: 'Palm Drive',
      rating: 4.6,
      reviewCount: 11,
      features: [
        '29" wheels',
        '24-speed',
        'Hydraulic brakes',
        'Helmet included'
      ],
    ),
    const RentalItemModel(
      id: 'i006',
      title: 'MacBook Pro 16" (M3)',
      description:
          'Apple MacBook Pro 16" with M3 Pro chip, 36GB RAM, 1TB SSD. Perfect for heavy computing tasks, video editing, and development.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      pricePerDay: 65.0,
      deposit: 300.0,
      imageUrls: [
        AppAssets.productSquareArtwork,
        AppAssets.productSquareArtwork,
      ],
      ownerId: 'u007',
      ownerName: 'Noah Kim',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=8',
      ownerRating: 4.9,
      distanceKm: 0.3,
      location: 'Tresidder Union',
      rating: 4.9,
      reviewCount: 27,
      features: ['M3 Pro chip', '36GB RAM', '1TB SSD', 'Charger included'],
    ),
    const RentalItemModel(
      id: 'i007',
      title: 'Stand-Up Paddleboard',
      description:
          'Inflatable SUP board 10\'6". Includes pump, paddle, leash, and carry bag. Easy to transport and store.',
      categoryId: 'sports',
      categoryName: 'Sports',
      pricePerDay: 30.0,
      deposit: 100.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1521334884684-d80222895322?auto=format&fit=crop&w=900&q=80',
      ],
      ownerId: 'u008',
      ownerName: 'Emma White',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=44',
      ownerRating: 4.8,
      distanceKm: 3.5,
      location: 'Menlo Park',
      rating: 4.7,
      reviewCount: 9,
      features: [
        '10\'6" board',
        'Pump & paddle',
        'Carry bag',
        'Leash included'
      ],
    ),
    const RentalItemModel(
      id: 'i008',
      title: 'Pressure Washer',
      description:
          'Sun Joe SPX3001 2030 PSI Electric Pressure Washer. Ideal for cleaning cars, decks, driveways, and more.',
      categoryId: 'tools',
      categoryName: 'Tools',
      pricePerDay: 28.0,
      deposit: 90.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1616628182509-6d2ff7e94ece?auto=format&fit=crop&w=900&q=80',
      ],
      ownerId: 'u009',
      ownerName: 'Carlos Ruiz',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=52',
      ownerRating: 4.5,
      distanceKm: 2.8,
      location: 'Middlefield Rd',
      rating: 4.5,
      reviewCount: 7,
      features: ['2030 PSI', '25ft hose', '5 nozzle tips', 'Detergent tank'],
    ),
    const RentalItemModel(
      id: 'i009',
      title: 'Camping Sleeping Bag Set',
      description:
          'Set of 2 Marmot Trestles sleeping bags, rated to 15°F. Lightweight and packable. Great for cold weather camping.',
      categoryId: 'camping',
      categoryName: 'Camping',
      pricePerDay: 15.0,
      deposit: 40.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?auto=format&fit=crop&w=900&q=80',
      ],
      ownerId: 'u004',
      ownerName: 'Sofia Torres',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=9',
      ownerRating: 4.8,
      distanceKm: 2.1,
      location: 'El Camino Real',
      rating: 4.6,
      reviewCount: 6,
      features: [
        'Set of 2',
        '15°F rating',
        'Compression bag',
        'Machine washable'
      ],
    ),
    const RentalItemModel(
      id: 'i010',
      title: 'Projector & Screen',
      description:
          'Epson Home Cinema 2250 projector with 100" screen. 2800 lumens, 1080p, Bluetooth audio. Perfect for movie nights and presentations.',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      pricePerDay: 40.0,
      deposit: 120.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1522770179533-24471fcdba45?auto=format&fit=crop&w=900&q=80',
        'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?auto=format&fit=crop&w=900&q=80',
      ],
      ownerId: 'u010',
      ownerName: 'Isabella Moore',
      ownerAvatarUrl: 'https://i.pravatar.cc/150?img=41',
      ownerRating: 4.9,
      distanceKm: 1.1,
      location: 'Cowper St',
      rating: 4.9,
      reviewCount: 18,
      features: ['1080p', '100" screen', 'HDMI & BT', 'Carry case'],
      isFeatured: true,
    ),
  ];

  // ── Bookings ─────────────────────────────────────────────────────────────
  static final List<BookingModel> bookings = [
    BookingModel(
      id: 'b001',
      itemId: 'i001',
      itemTitle: 'Sony A7 III Camera',
      itemImageUrl:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?auto=format&fit=crop&w=600&q=80',
      renterId: 'u001',
      ownerId: 'u002',
      ownerName: 'Maya Chen',
      startDate: DateTime.now().add(const Duration(days: 3)),
      endDate: DateTime.now().add(const Duration(days: 5)),
      pricePerDay: 45.0,
      serviceFee: 10.80,
      deposit: 150.0,
      totalAmount: 250.80,
      status: BookingStatus.upcoming,
      pickupLocation: 'Stanford Campus, Main Quad',
      hasSmartLocker: true,
      lockerCode: 'SH-4721',
    ),
    BookingModel(
      id: 'b002',
      itemId: 'i004',
      itemTitle: 'DJI Mini 3 Pro Drone',
      itemImageUrl:
          'https://images.unsplash.com/photo-1473968512647-3e447244af8f?auto=format&fit=crop&w=600&q=80',
      renterId: 'u001',
      ownerId: 'u005',
      ownerName: 'Liam Davis',
      startDate: DateTime.now().subtract(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 1)),
      pricePerDay: 55.0,
      serviceFee: 13.20,
      deposit: 200.0,
      totalAmount: 323.20,
      status: BookingStatus.active,
      pickupLocation: 'Campus Drive, Lot C',
    ),
    BookingModel(
      id: 'b003',
      itemId: 'i003',
      itemTitle: '4-Person Camping Tent',
      itemImageUrl:
          'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?auto=format&fit=crop&w=600&q=80',
      renterId: 'u001',
      ownerId: 'u004',
      ownerName: 'Sofia Torres',
      startDate: DateTime.now().subtract(const Duration(days: 14)),
      endDate: DateTime.now().subtract(const Duration(days: 11)),
      pricePerDay: 25.0,
      serviceFee: 9.0,
      deposit: 80.0,
      totalAmount: 164.0,
      status: BookingStatus.completed,
    ),
    BookingModel(
      id: 'b004',
      itemId: 'i005',
      itemTitle: 'Mountain Bike (Trek)',
      itemImageUrl:
          'https://images.unsplash.com/photo-1541625602330-2277a4c46182?auto=format&fit=crop&w=600&q=80',
      renterId: 'u001',
      ownerId: 'u006',
      ownerName: 'Priya Singh',
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: DateTime.now().subtract(const Duration(days: 28)),
      pricePerDay: 22.0,
      serviceFee: 5.28,
      deposit: 75.0,
      totalAmount: 124.28,
      status: BookingStatus.completed,
    ),
  ];

  // ── Conversations ────────────────────────────────────────────────────────
  static final List<ConversationModel> conversations = [
    ConversationModel(
      id: 'c001',
      otherUserId: 'u002',
      otherUserName: 'Maya Chen',
      otherUserAvatar: 'https://i.pravatar.cc/150?img=5',
      lastMessage: 'Sure! The camera will be ready for pickup on Friday.',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      relatedItemId: 'i001',
      relatedItemTitle: 'Sony A7 III Camera',
    ),
    ConversationModel(
      id: 'c002',
      otherUserId: 'u005',
      otherUserName: 'Liam Davis',
      otherUserAvatar: 'https://i.pravatar.cc/150?img=7',
      lastMessage: 'The drone is fully charged, batteries included!',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 0,
      relatedItemId: 'i004',
      relatedItemTitle: 'DJI Mini 3 Pro',
    ),
    ConversationModel(
      id: 'c003',
      otherUserId: 'u010',
      otherUserName: 'Isabella Moore',
      otherUserAvatar: 'https://i.pravatar.cc/150?img=41',
      lastMessage: 'Is the projector still available for next weekend?',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 8)),
      unreadCount: 1,
      relatedItemId: 'i010',
      relatedItemTitle: 'Projector & Screen',
    ),
    ConversationModel(
      id: 'c004',
      otherUserId: 'u004',
      otherUserName: 'Sofia Torres',
      otherUserAvatar: 'https://i.pravatar.cc/150?img=9',
      lastMessage: 'Thanks for returning the tent in great condition!',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
      unreadCount: 0,
    ),
  ];

  // ── Messages for a conversation ──────────────────────────────────────────
  static List<MessageModel> getMessages(String conversationId) {
    return [
      MessageModel(
        id: 'm001',
        senderId: 'u001',
        receiverId: 'u002',
        content: 'Hi Maya! Is the Sony A7 III available this Friday?',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: true,
      ),
      MessageModel(
        id: 'm002',
        senderId: 'u002',
        receiverId: 'u001',
        content:
            'Hey Alex! Yes it is available. What time are you thinking for pickup?',
        timestamp:
            DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
        isRead: true,
      ),
      MessageModel(
        id: 'm003',
        senderId: 'u001',
        receiverId: 'u002',
        content:
            'Around 10am works for me. I need it for a photography project.',
        timestamp:
            DateTime.now().subtract(const Duration(hours: 2, minutes: 30)),
        isRead: true,
      ),
      MessageModel(
        id: 'm004',
        senderId: 'u002',
        receiverId: 'u001',
        content:
            'Perfect! I\'ll have everything ready. I\'ll include the 85mm lens too.',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: true,
      ),
      MessageModel(
        id: 'm005',
        senderId: 'u001',
        receiverId: 'u002',
        content: 'That would be amazing, thank you so much!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        isRead: true,
      ),
      MessageModel(
        id: 'm006',
        senderId: 'u002',
        receiverId: 'u001',
        content:
            'Sure! The camera will be ready for pickup on Friday. See you then!',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        isRead: false,
      ),
    ];
  }

  // ── Notifications ────────────────────────────────────────────────────────
  static final List<NotificationItem> notifications = [
    NotificationItem(
      id: 'n001',
      title: 'Booking Confirmed!',
      body: 'Your booking for Sony A7 III Camera is confirmed for Mar 20–22.',
      type: NotificationType.booking,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      isRead: false,
      actionId: 'b001',
    ),
    NotificationItem(
      id: 'n002',
      title: 'New Message from Maya',
      body: 'Sure! The camera will be ready for pickup on Friday.',
      type: NotificationType.message,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      isRead: false,
      actionId: 'c001',
    ),
    NotificationItem(
      id: 'n003',
      title: 'Your item got a review!',
      body: 'Liam Davis gave your GoPro Hero 12 a 5-star review.',
      type: NotificationType.review,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    NotificationItem(
      id: 'n004',
      title: 'Weekend Flash Deal',
      body: 'Get 20% off all camera rentals this weekend! Use code SNAP20.',
      type: NotificationType.promo,
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),
    NotificationItem(
      id: 'n005',
      title: 'Rental Ending Soon',
      body:
          'Your DJI Drone rental ends tomorrow. Make sure to return it on time.',
      type: NotificationType.booking,
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      isRead: true,
      actionId: 'b002',
    ),
    NotificationItem(
      id: 'n006',
      title: 'Smart Locker Ready',
      body: 'Your locker SH-4721 is ready for pickup at Stanford Main Quad.',
      type: NotificationType.system,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    NotificationItem(
      id: 'n007',
      title: 'Payment Received',
      body: 'You received \$164.00 for the Camping Tent rental from Alex.',
      type: NotificationType.booking,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  // ── Helper: get items by category ────────────────────────────────────────
  static List<RentalItemModel> getItemsByCategory(String categoryId) {
    if (categoryId == 'all') return allItems;
    return allItems.where((item) => item.categoryId == categoryId).toList();
  }

  // ── Helper: get nearby items ─────────────────────────────────────────────
  static List<RentalItemModel> getNearbyItems() {
    final sorted = List<RentalItemModel>.from(allItems);
    sorted.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return sorted.take(6).toList();
  }

  // ── Helper: get popular items ────────────────────────────────────────────
  static List<RentalItemModel> getPopularItems() {
    final sorted = List<RentalItemModel>.from(allItems);
    sorted.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    return sorted.take(6).toList();
  }

  // ── Helper: get featured items ───────────────────────────────────────────
  static List<RentalItemModel> getFeaturedItems() {
    return allItems.where((item) => item.isFeatured).toList();
  }

  // ── Helper: search items ─────────────────────────────────────────────────
  static List<RentalItemModel> searchItems(String query) {
    if (query.isEmpty) return allItems;
    final q = query.toLowerCase();
    return allItems.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.categoryName.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();
  }
}
