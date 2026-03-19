import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/rental_item_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'mock_data_service.dart';

class AppController extends ChangeNotifier {
  AppController._();

  static final AppController instance = AppController._();

  bool _initialized = false;
  bool _hasSeenOnboarding = false;
  ThemeMode _themeMode = ThemeMode.light;
  UserModel? _sessionUser;
  bool _passwordResetRequested = false;
  bool _passwordResetCompleted = false;
  String? _passwordResetEmail;
  late List<UserModel> _users;
  late List<_AuthAccount> _accounts;
  late List<RentalItemModel> _items;
  late List<BookingModel> _bookings;
  late List<ConversationModel> _conversations;
  late Map<String, List<MessageModel>> _messagesByConversation;
  late List<NotificationItem> _notifications;
  Set<String> _favoriteIds = <String>{};
  List<_EmailLog> _emailLog = <_EmailLog>[];

  bool get initialized => _initialized;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isLoggedIn => _sessionUser != null;
  UserModel? get sessionUser => _sessionUser;
  bool get hasPendingPasswordReset => _passwordResetRequested;
  bool get hasCompletedPasswordReset => _passwordResetCompleted;
  String? get passwordResetEmail => _passwordResetEmail;
  List<RentalItemModel> get items => List.unmodifiable(_items);
  List<BookingModel> get bookings => List.unmodifiable(_bookings);
  List<ConversationModel> get conversations =>
      List.unmodifiable(_conversations);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((notification) => !notification.isRead).length;
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool notificationsEnabled = true;
  bool emailUpdatesEnabled = true;
  bool locationServicesEnabled = true;
  bool smartLockerAlertsEnabled = true;
  String selectedLanguage = 'English';
  String selectedCurrency = 'USD';
  double appRating = 4.8;
  final List<String> paymentMethods = <String>[
    'Visa •••• 4242',
    'Apple Pay',
  ];
  final List<String> addressBook = <String>[
    'Campus Center Pickup',
    'Library South Entrance',
  ];
  final List<String> blockedUsers = <String>[];
  Future<void> init() async {
    if (_initialized) return;
    _seedDefaults();
    try {
      await _restore();
    } catch (_) {
      _seedDefaults();
      await _clearPersistedState();
    }
    if (_users.isEmpty) {
      _seedDefaults();
    }
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null && firebaseUser.emailVerified) {
      _sessionUser = _syncUserWithFirebase(firebaseUser);
    } else {
      _sessionUser = null;
    }
    _initialized = true;
    notifyListeners();
  }

  String get launchRoute {
    if (!_hasSeenOnboarding) return AppConstants.onboarding;
    return AppConstants.authGate;
  }

  List<RentalItemModel> get nearbyItems {
    final sorted = List<RentalItemModel>.from(_items)
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return sorted.take(6).toList();
  }

  List<RentalItemModel> get popularItems {
    final sorted = List<RentalItemModel>.from(_items)
      ..sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    return sorted.take(6).toList();
  }

  List<RentalItemModel> get featuredItems =>
      _items.where((item) => item.isFeatured).toList();

  List<RentalItemModel> get currentUserListings {
    final user = _sessionUser;
    if (user == null) return const [];
    return _items.where((item) => item.ownerId == user.id).toList();
  }

  List<BookingModel> bookingsForStatus(BookingStatus status) {
    final user = _sessionUser;
    if (user == null) return const [];
    return _bookings
        .where((booking) =>
            booking.renterId == user.id && booking.status == status)
        .toList();
  }

  List<BookingModel> get completedBookings {
    final user = _sessionUser;
    if (user == null) return const [];
    return _bookings
        .where((booking) =>
            booking.renterId == user.id &&
            (booking.status == BookingStatus.completed ||
                booking.status == BookingStatus.cancelled))
        .toList();
  }

  List<RentalItemModel> get favoriteItems =>
      _items.where((item) => _favoriteIds.contains(item.id)).toList();

  bool isFavorite(String itemId) => _favoriteIds.contains(itemId);

  void toggleFavorite(String itemId) {
    if (_favoriteIds.contains(itemId)) {
      _favoriteIds.remove(itemId);
    } else {
      _favoriteIds.add(itemId);
    }
    notifyListeners();
    _persist();
  }

  List<RentalItemModel> searchItems(String query) {
    if (query.trim().isEmpty) return items;
    final normalized = query.toLowerCase();
    return _items.where((item) {
      return item.title.toLowerCase().contains(normalized) ||
          item.categoryName.toLowerCase().contains(normalized) ||
          item.description.toLowerCase().contains(normalized) ||
          item.location.toLowerCase().contains(normalized);
    }).toList();
  }

  List<RentalItemModel> itemsByCategory(String categoryId) {
    if (categoryId == 'all') return items;
    return _items.where((item) => item.categoryId == categoryId).toList();
  }

  Map<String, double> recommendedPriceRange(String categoryId) {
    final categoryItems = itemsByCategory(categoryId);
    if (categoryItems.isEmpty) {
      return {'min': 10, 'max': 20};
    }
    final prices = categoryItems.map((item) => item.pricePerDay).toList()
      ..sort();
    return {
      'min': prices.first,
      'max': prices.last,
    };
  }

  String demandLevel(String categoryId) {
    final count = itemsByCategory(categoryId).length;
    if (count >= 4) return 'High';
    if (count >= 2) return 'Medium';
    return 'Low';
  }

  String demandDescription(String categoryId) {
    switch (demandLevel(categoryId)) {
      case 'High':
        return 'Popular category with strong renter activity.';
      case 'Medium':
        return 'Steady interest from nearby renters.';
      case 'Low':
      default:
        return 'Niche demand. Competitive pricing helps bookings.';
    }
  }

  RentalItemModel? itemById(String itemId) {
    for (final item in _items) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  BookingModel? bookingById(String bookingId) {
    for (final booking in _bookings) {
      if (booking.id == bookingId) return booking;
    }
    return null;
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    notifyListeners();
    await _persist();
  }

  Future<void> markPasswordResetRequested(String email) async {
    _passwordResetRequested = true;
    _passwordResetCompleted = false;
    _passwordResetEmail = email.trim().isEmpty ? null : email.trim().toLowerCase();
    notifyListeners();
    await _persist();
  }

  Future<void> markPasswordResetCompleted({String? email}) async {
    _passwordResetRequested = false;
    _passwordResetCompleted = true;
    if (email != null && email.trim().isNotEmpty) {
      _passwordResetEmail = email.trim().toLowerCase();
    }
    notifyListeners();
    await _persist();
  }

  Future<void> clearPasswordResetState() async {
    if (!_passwordResetRequested &&
        !_passwordResetCompleted &&
        _passwordResetEmail == null) {
      return;
    }
    _passwordResetRequested = false;
    _passwordResetCompleted = false;
    _passwordResetEmail = null;
    notifyListeners();
    await _persist();
  }

  Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.reload();
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        return 'Sign-in failed. Please try again.';
      }
      if (!firebaseUser.emailVerified) {
        await firebaseUser.sendEmailVerification();
        await FirebaseAuth.instance.signOut();
        return 'Confirm your email first. We sent a new verification link.';
      }
      _sessionUser = _syncUserWithFirebase(firebaseUser);
      notifyListeners();
      await clearPasswordResetState();
      await _persist();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Invalid email or password.';
        case 'invalid-email':
          return 'Enter a valid email.';
        case 'too-many-requests':
          return 'Too many attempts. Try again later.';
        default:
          return e.message ?? 'Sign-in failed.';
      }
    }
  }

  Future<void> signInWithGoogle() async {
    final existing = _accounts.cast<_AuthAccount?>().firstWhere(
          (entry) => entry != null && entry.provider == 'google',
          orElse: () => null,
        );
    if (existing != null) {
      _sessionUser = _users.firstWhere((user) => user.id == existing.userId);
    } else {
      final googleUser = UserModel(
        id: _nextId('u'),
        name: 'Alex Google',
        email: 'alex.google@university.edu',
        avatarUrl: 'https://i.pravatar.cc/150?img=15',
        bio: 'Signed in with Google',
        location: 'Palo Alto, CA',
        rating: 5,
        reviewCount: 0,
        itemsListed: 0,
        totalRentals: 0,
        isVerified: true,
        joinedDate: DateTime.now(),
      );
      _users.add(googleUser);
      _accounts.add(
        _AuthAccount(
          userId: googleUser.id,
          email: googleUser.email,
          provider: 'google',
        ),
      );
      _sessionUser = googleUser;
      _emailLog.add(
        _EmailLog(
          email: googleUser.email,
          subject: 'Welcome to ShareHub',
          body:
              'Your ShareHub account is ready. Start renting or listing items nearby.',
          timestamp: DateTime.now(),
        ),
      );
    }
    notifyListeners();
    await _persist();
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        return 'Registration failed. Please try again.';
      }
      await firebaseUser.updateDisplayName(name.trim());
      await firebaseUser.sendEmailVerification();

      final localUser = _syncUserWithFirebase(
        firebaseUser,
        displayName: name.trim(),
      );
      _notifications.insert(
        0,
        NotificationItem(
          id: _nextId('n'),
          title: 'Verify your email',
          body:
              'We sent a verification link to $normalizedEmail. Confirm it before signing in.',
          type: NotificationType.system,
          timestamp: DateTime.now(),
        ),
      );
      _emailLog.add(
        _EmailLog(
          email: normalizedEmail,
          subject: 'Verify your ShareHub email',
          body:
              'A verification link has been sent to your inbox. Open it to activate your account.',
          timestamp: DateTime.now(),
        ),
      );
      _sessionUser = null;
      notifyListeners();
      await _persist();
      await FirebaseAuth.instance.signOut();
      _replaceUser(localUser);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Password is too weak.';
        case 'invalid-email':
          return 'Enter a valid email.';
        case 'operation-not-allowed':
          return 'Email/password sign-in is not enabled in Firebase.';
        default:
          return e.message ?? 'Registration failed.';
      }
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: normalizedEmail,
      );
      _emailLog.add(
        _EmailLog(
          email: normalizedEmail,
          subject: 'Reset your ShareHub password',
          body: 'A password reset link has been sent to this email address.',
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
      await markPasswordResetRequested(normalizedEmail);
      await _persist();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found for that email.';
        case 'invalid-email':
          return 'Enter a valid email.';
        default:
          return e.message ?? 'Could not send reset email.';
      }
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _sessionUser = null;
    notifyListeners();
    await _persist();
  }

  Future<void> syncSessionFromAuthUser(User user) async {
    final syncedUser = _syncUserWithFirebase(user);
    final sessionChanged = _sessionUser?.id != syncedUser.id ||
        _sessionUser?.isVerified != syncedUser.isVerified;
    _sessionUser = syncedUser;
    if (sessionChanged) {
      notifyListeners();
    }
    if (user.emailVerified) {
      await clearPasswordResetState();
    }
    await _persist();
  }

  Future<void> clearSession() async {
    if (_sessionUser == null) return;
    _sessionUser = null;
    notifyListeners();
    await _persist();
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required String location,
  }) async {
    final user = _sessionUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: name.trim(),
      bio: bio.trim(),
      location: location.trim(),
    );
    _replaceUser(updated);
    _sessionUser = updated;
    notifyListeners();
    await _persist();
  }

  Future<RentalItemModel> saveListing({
    String? itemId,
    required String title,
    required String description,
    required String categoryId,
    required String categoryName,
    required double pricePerDay,
    required double deposit,
    required String location,
    required bool hasSmartLocker,
    required List<String> imageUrls,
  }) async {
    final user = _sessionUser!;
    final existing = itemId == null ? null : itemById(itemId);
    final item = RentalItemModel(
      id: existing?.id ?? _nextId('i'),
      title: title.trim(),
      description: description.trim(),
      categoryId: categoryId,
      categoryName: categoryName,
      pricePerDay: pricePerDay,
      deposit: deposit,
      imageUrls: imageUrls,
      ownerId: user.id,
      ownerName: user.name,
      ownerAvatarUrl: user.avatarUrl,
      ownerRating: user.rating,
      distanceKm: existing?.distanceKm ?? 0.6,
      location: location.trim(),
      rating: existing?.rating ?? 5,
      reviewCount: existing?.reviewCount ?? 0,
      isAvailable: existing?.isAvailable ?? true,
      features: [
        if (hasSmartLocker) 'Smart locker pickup',
        'Owner verified',
        'Fast response',
      ],
      isFeatured: existing?.isFeatured ?? false,
    );
    if (existing == null) {
      _items.insert(0, item);
    } else {
      final index = _items.indexWhere((entry) => entry.id == item.id);
      _items[index] = item;
    }
    _replaceUser(
      user.copyWith(
        name: user.name,
      ),
    );
    _sessionUser = _users.firstWhere((entry) => entry.id == user.id);
    notifyListeners();
    await _persist();
    return item;
  }

  Future<void> deleteListing(String itemId) async {
    _items.removeWhere((item) => item.id == itemId);
    _favoriteIds.remove(itemId);
    _bookings.removeWhere((booking) => booking.itemId == itemId);
    final removedConversationIds = _conversations
        .where((conversation) => conversation.relatedItemId == itemId)
        .map((conversation) => conversation.id)
        .toList();
    _conversations
        .removeWhere((conversation) => conversation.relatedItemId == itemId);
    for (final conversationId in removedConversationIds) {
      _messagesByConversation.remove(conversationId);
    }
    notifyListeners();
    await _persist();
  }

  Future<BookingModel> createBooking({
    required RentalItemModel item,
    required DateTime startDate,
    required DateTime endDate,
    required bool useSmartLocker,
  }) async {
    final renter = _sessionUser!;
    final days = endDate.difference(startDate).inDays;
    final rentalTotal = item.pricePerDay * days;
    final serviceFee = rentalTotal * AppConstants.serviceFeeRate;
    final booking = BookingModel(
      id: _nextId('b'),
      itemId: item.id,
      itemTitle: item.title,
      itemImageUrl: item.imageUrls.first,
      renterId: renter.id,
      ownerId: item.ownerId,
      ownerName: item.ownerName,
      startDate: startDate,
      endDate: endDate,
      pricePerDay: item.pricePerDay,
      serviceFee: serviceFee,
      deposit: item.deposit,
      totalAmount: rentalTotal + serviceFee + item.deposit,
      status: BookingStatus.upcoming,
      pickupLocation: item.location,
      hasSmartLocker: useSmartLocker,
      lockerCode: useSmartLocker ? 'SH-${DateTime.now().millisecond}21' : null,
    );
    _bookings.insert(0, booking);
    _notifications.insert(
      0,
      NotificationItem(
        id: _nextId('n'),
        title: 'Booking confirmed',
        body:
            'Your booking for ${item.title} is confirmed for ${startDate.month}/${startDate.day} - ${endDate.month}/${endDate.day}.',
        type: NotificationType.booking,
        timestamp: DateTime.now(),
        actionId: booking.id,
      ),
    );
    notifyListeners();
    await _persist();
    return booking;
  }

  Future<void> markAllNotificationsRead() async {
    _notifications = _notifications
        .map(
          (notification) => NotificationItem(
            id: notification.id,
            title: notification.title,
            body: notification.body,
            type: notification.type,
            timestamp: notification.timestamp,
            isRead: true,
            actionId: notification.actionId,
          ),
        )
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> markNotificationRead(String notificationId) async {
    final index =
        _notifications.indexWhere((item) => item.id == notificationId);
    if (index < 0) return;
    final current = _notifications[index];
    _notifications[index] = NotificationItem(
      id: current.id,
      title: current.title,
      body: current.body,
      type: current.type,
      timestamp: current.timestamp,
      isRead: true,
      actionId: current.actionId,
    );
    notifyListeners();
    await _persist();
  }

  ConversationModel openConversationForItem(RentalItemModel item) {
    final currentUser = _sessionUser!;
    final existing = _conversations.cast<ConversationModel?>().firstWhere(
          (conversation) =>
              conversation != null &&
              conversation.otherUserId == item.ownerId &&
              conversation.relatedItemId == item.id,
          orElse: () => null,
        );
    if (existing != null) return existing;
    final conversation = ConversationModel(
      id: _nextId('c'),
      otherUserId: item.ownerId,
      otherUserName: item.ownerName,
      otherUserAvatar: item.ownerAvatarUrl,
      lastMessage: 'Ask a question about ${item.title}',
      lastMessageTime: DateTime.now(),
      unreadCount: 0,
      relatedItemId: item.id,
      relatedItemTitle: item.title,
    );
    _conversations.insert(0, conversation);
    _messagesByConversation[conversation.id] = [
      MessageModel(
        id: _nextId('m'),
        senderId: currentUser.id,
        receiverId: item.ownerId,
        content: 'Hi! Is ${item.title} available on the listed dates?',
        timestamp: DateTime.now(),
      ),
    ];
    notifyListeners();
    _persist();
    return conversation;
  }

  List<MessageModel> messagesForConversation(String conversationId) {
    return List.unmodifiable(
        _messagesByConversation[conversationId] ?? const []);
  }

  Future<void> sendMessage({
    required String conversationId,
    required String receiverId,
    required String content,
  }) async {
    final currentUser = _sessionUser!;
    final message = MessageModel(
      id: _nextId('m'),
      senderId: currentUser.id,
      receiverId: receiverId,
      content: content.trim(),
      timestamp: DateTime.now(),
    );
    final existingMessages =
        _messagesByConversation[conversationId] ?? <MessageModel>[];
    existingMessages.add(message);
    _messagesByConversation[conversationId] = existingMessages;

    final conversationIndex = _conversations
        .indexWhere((conversation) => conversation.id == conversationId);
    if (conversationIndex >= 0) {
      final current = _conversations[conversationIndex];
      _conversations[conversationIndex] = ConversationModel(
        id: current.id,
        otherUserId: current.otherUserId,
        otherUserName: current.otherUserName,
        otherUserAvatar: current.otherUserAvatar,
        lastMessage: message.content,
        lastMessageTime: message.timestamp,
        unreadCount: 0,
        relatedItemId: current.relatedItemId,
        relatedItemTitle: current.relatedItemTitle,
      );
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deleteConversation(String conversationId) async {
    _conversations
        .removeWhere((conversation) => conversation.id == conversationId);
    _messagesByConversation.remove(conversationId);
    notifyListeners();
    await _persist();
  }

  void _seedDefaults() {
    _users = [MockDataService.currentUser];
    _accounts = [
      _AuthAccount(
        userId: MockDataService.currentUser.id,
        email: MockDataService.currentUser.email,
        password: 'password123',
        provider: 'email',
      ),
    ];
    _items = List<RentalItemModel>.from(MockDataService.allItems);
    _bookings = List<BookingModel>.from(MockDataService.bookings);
    _conversations =
        List<ConversationModel>.from(MockDataService.conversations);
    _messagesByConversation = {
      for (final conversation in _conversations)
        conversation.id: List<MessageModel>.from(
          MockDataService.getMessages(conversation.id),
        ),
    };
    _notifications = List<NotificationItem>.from(MockDataService.notifications);
  }

  Future<void> updateThemeMode(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _persist();
  }

  Future<void> updateSettings({
    bool? notifications,
    bool? emailUpdates,
    bool? locationServices,
    bool? smartLockerAlerts,
    String? language,
    String? currency,
    double? rating,
  }) async {
    if (notifications != null) notificationsEnabled = notifications;
    if (emailUpdates != null) emailUpdatesEnabled = emailUpdates;
    if (locationServices != null) locationServicesEnabled = locationServices;
    if (smartLockerAlerts != null) {
      smartLockerAlertsEnabled = smartLockerAlerts;
    }
    if (language != null) selectedLanguage = language;
    if (currency != null) selectedCurrency = currency;
    if (rating != null) appRating = rating;
    notifyListeners();
    await _persist();
  }

  Future<void> addPaymentMethod(String label) async {
    if (label.trim().isEmpty) return;
    paymentMethods.add(label.trim());
    notifyListeners();
    await _persist();
  }

  Future<void> removePaymentMethod(String label) async {
    paymentMethods.remove(label);
    notifyListeners();
    await _persist();
  }

  Future<void> addAddress(String label) async {
    if (label.trim().isEmpty) return;
    addressBook.add(label.trim());
    notifyListeners();
    await _persist();
  }

  Future<void> removeAddress(String label) async {
    addressBook.remove(label);
    notifyListeners();
    await _persist();
  }

  Future<void> blockUser(String name) async {
    if (name.trim().isEmpty || blockedUsers.contains(name.trim())) return;
    blockedUsers.add(name.trim());
    notifyListeners();
    await _persist();
  }

  Future<void> unblockUser(String name) async {
    blockedUsers.remove(name);
    notifyListeners();
    await _persist();
  }

  void _replaceUser(UserModel user) {
    final index = _users.indexWhere((entry) => entry.id == user.id);
    if (index >= 0) {
      _users[index] = user;
    } else {
      _users.add(user);
    }
  }

  UserModel _syncUserWithFirebase(
    User firebaseUser, {
    String? displayName,
  }) {
    final resolvedName = (displayName ?? firebaseUser.displayName ?? '').trim();
    final existing = _users.cast<UserModel?>().firstWhere(
          (entry) => entry != null && entry.email == firebaseUser.email,
          orElse: () => null,
        );
    final user = UserModel(
      id: existing?.id ?? firebaseUser.uid,
      name: resolvedName.isNotEmpty
          ? resolvedName
          : existing?.name ?? 'ShareHub User',
      email: firebaseUser.email?.trim().toLowerCase() ??
          existing?.email ??
          '',
      avatarUrl: firebaseUser.photoURL ?? existing?.avatarUrl,
      bio: existing?.bio ?? 'New to ShareHub',
      location: existing?.location ?? 'Campus',
      rating: existing?.rating ?? 5,
      reviewCount: existing?.reviewCount ?? 0,
      itemsListed: existing?.itemsListed ?? 0,
      totalRentals: existing?.totalRentals ?? 0,
      isVerified: firebaseUser.emailVerified,
      joinedDate: existing?.joinedDate ?? DateTime.now(),
    );
    _replaceUser(user);
    final accountIndex = _accounts.indexWhere(
      (account) =>
          account.provider == 'email' && account.email == user.email,
    );
    final authAccount = _AuthAccount(
      userId: user.id,
      email: user.email,
      provider: 'email',
    );
    if (accountIndex >= 0) {
      _accounts[accountIndex] = authAccount;
    } else {
      _accounts.add(authAccount);
    }
    return user;
  }

  String _nextId(String prefix) {
    return '$prefix${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<File> _storageFile() async {
    return File('${Directory.systemTemp.path}/sharehub_state.json');
  }

  Future<void> _restore() async {
    final file = await _storageFile();
    if (!await file.exists()) return;
    final decoded =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    _hasSeenOnboarding = decoded['hasSeenOnboarding'] as bool? ?? false;
    _themeMode = (decoded['themeMode'] as String?) == ThemeMode.dark.name
        ? ThemeMode.dark
        : ThemeMode.light;
    _passwordResetRequested =
        decoded['passwordResetRequested'] as bool? ?? false;
    _passwordResetCompleted =
        decoded['passwordResetCompleted'] as bool? ?? false;
    _passwordResetEmail = decoded['passwordResetEmail'] as String?;
    notificationsEnabled = decoded['notificationsEnabled'] as bool? ?? true;
    emailUpdatesEnabled = decoded['emailUpdatesEnabled'] as bool? ?? true;
    locationServicesEnabled =
        decoded['locationServicesEnabled'] as bool? ?? true;
    smartLockerAlertsEnabled =
        decoded['smartLockerAlertsEnabled'] as bool? ?? true;
    selectedLanguage = decoded['selectedLanguage'] as String? ?? 'English';
    selectedCurrency = decoded['selectedCurrency'] as String? ?? 'USD';
    appRating = (decoded['appRating'] as num?)?.toDouble() ?? 4.8;
    paymentMethods
      ..clear()
      ..addAll((decoded['paymentMethods'] as List<dynamic>? ??
              const [
                'Visa •••• 4242',
                'Apple Pay',
              ])
          .cast<String>());
    addressBook
      ..clear()
      ..addAll((decoded['addressBook'] as List<dynamic>? ??
              const [
                'Campus Center Pickup',
                'Library South Entrance',
              ])
          .cast<String>());
    blockedUsers
      ..clear()
      ..addAll((decoded['blockedUsers'] as List<dynamic>? ?? const [])
          .cast<String>());
    final sessionUserId = decoded['sessionUserId'] as String?;
    _users = (decoded['users'] as List<dynamic>? ?? const [])
        .map((entry) => _userFromMap(entry as Map<String, dynamic>))
        .toList();
    _accounts = (decoded['accounts'] as List<dynamic>? ?? const [])
        .map((entry) => _AuthAccount.fromMap(entry as Map<String, dynamic>))
        .toList();
    _items = (decoded['items'] as List<dynamic>? ?? const [])
        .map((entry) => _itemFromMap(entry as Map<String, dynamic>))
        .toList();
    _bookings = (decoded['bookings'] as List<dynamic>? ?? const [])
        .map((entry) => _bookingFromMap(entry as Map<String, dynamic>))
        .toList();
    _conversations = (decoded['conversations'] as List<dynamic>? ?? const [])
        .map((entry) => _conversationFromMap(entry as Map<String, dynamic>))
        .toList();
    _messagesByConversation = {
      for (final entry
          in (decoded['messagesByConversation'] as Map<String, dynamic>? ??
                  const {} as Map<String, dynamic>)
              .entries)
        entry.key: (entry.value as List<dynamic>)
            .map((message) => _messageFromMap(message as Map<String, dynamic>))
            .toList(),
    };
    _notifications = (decoded['notifications'] as List<dynamic>? ?? const [])
        .map((entry) => _notificationFromMap(entry as Map<String, dynamic>))
        .toList();
    _favoriteIds = ((decoded['favoriteIds'] as List<dynamic>? ?? const []))
        .cast<String>()
        .toSet();
    _emailLog = (decoded['emailLog'] as List<dynamic>? ?? const [])
        .map((entry) => _EmailLog.fromMap(entry as Map<String, dynamic>))
        .toList();
    if (sessionUserId != null) {
      _sessionUser = _users.cast<UserModel?>().firstWhere(
            (user) => user != null && user.id == sessionUserId,
            orElse: () => null,
          );
    }
  }

  Future<void> _clearPersistedState() async {
    final file = await _storageFile();
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> _persist() async {
    final file = await _storageFile();
    final payload = <String, dynamic>{
      'hasSeenOnboarding': _hasSeenOnboarding,
      'themeMode': _themeMode.name,
      'passwordResetRequested': _passwordResetRequested,
      'passwordResetCompleted': _passwordResetCompleted,
      'passwordResetEmail': _passwordResetEmail,
      'notificationsEnabled': notificationsEnabled,
      'emailUpdatesEnabled': emailUpdatesEnabled,
      'locationServicesEnabled': locationServicesEnabled,
      'smartLockerAlertsEnabled': smartLockerAlertsEnabled,
      'selectedLanguage': selectedLanguage,
      'selectedCurrency': selectedCurrency,
      'appRating': appRating,
      'paymentMethods': paymentMethods,
      'addressBook': addressBook,
      'blockedUsers': blockedUsers,
      'sessionUserId': _sessionUser?.id,
      'users': _users.map(_userToMap).toList(),
      'accounts': _accounts.map((entry) => entry.toMap()).toList(),
      'items': _items.map(_itemToMap).toList(),
      'bookings': _bookings.map(_bookingToMap).toList(),
      'conversations': _conversations.map(_conversationToMap).toList(),
      'messagesByConversation': _messagesByConversation.map(
        (key, value) => MapEntry(key, value.map(_messageToMap).toList()),
      ),
      'notifications': _notifications.map(_notificationToMap).toList(),
      'favoriteIds': _favoriteIds.toList(),
      'emailLog': _emailLog.map((entry) => entry.toMap()).toList(),
    };
    await file.writeAsString(jsonEncode(payload));
  }

  Map<String, dynamic> _userToMap(UserModel user) => {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'avatarUrl': user.avatarUrl,
        'bio': user.bio,
        'location': user.location,
        'rating': user.rating,
        'reviewCount': user.reviewCount,
        'itemsListed': user.itemsListed,
        'totalRentals': user.totalRentals,
        'isVerified': user.isVerified,
        'joinedDate': user.joinedDate.toIso8601String(),
      };

  UserModel _userFromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        avatarUrl: map['avatarUrl'] as String?,
        bio: map['bio'] as String?,
        location: map['location'] as String?,
        rating: (map['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: map['reviewCount'] as int? ?? 0,
        itemsListed: map['itemsListed'] as int? ?? 0,
        totalRentals: map['totalRentals'] as int? ?? 0,
        isVerified: map['isVerified'] as bool? ?? false,
        joinedDate: DateTime.parse(map['joinedDate'] as String),
      );

  Map<String, dynamic> _itemToMap(RentalItemModel item) => {
        'id': item.id,
        'title': item.title,
        'description': item.description,
        'categoryId': item.categoryId,
        'categoryName': item.categoryName,
        'pricePerDay': item.pricePerDay,
        'deposit': item.deposit,
        'imageUrls': item.imageUrls,
        'ownerId': item.ownerId,
        'ownerName': item.ownerName,
        'ownerAvatarUrl': item.ownerAvatarUrl,
        'ownerRating': item.ownerRating,
        'distanceKm': item.distanceKm,
        'location': item.location,
        'rating': item.rating,
        'reviewCount': item.reviewCount,
        'isAvailable': item.isAvailable,
        'features': item.features,
        'isFeatured': item.isFeatured,
      };

  RentalItemModel _itemFromMap(Map<String, dynamic> map) => RentalItemModel(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        categoryId: map['categoryId'] as String,
        categoryName: map['categoryName'] as String,
        pricePerDay: (map['pricePerDay'] as num).toDouble(),
        deposit: (map['deposit'] as num?)?.toDouble() ?? 0,
        imageUrls: (map['imageUrls'] as List<dynamic>).cast<String>(),
        ownerId: map['ownerId'] as String,
        ownerName: map['ownerName'] as String,
        ownerAvatarUrl: map['ownerAvatarUrl'] as String?,
        ownerRating: (map['ownerRating'] as num?)?.toDouble() ?? 5,
        distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
        location: map['location'] as String,
        rating: (map['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: map['reviewCount'] as int? ?? 0,
        isAvailable: map['isAvailable'] as bool? ?? true,
        features:
            (map['features'] as List<dynamic>? ?? const []).cast<String>(),
        isFeatured: map['isFeatured'] as bool? ?? false,
      );

  Map<String, dynamic> _bookingToMap(BookingModel booking) => {
        'id': booking.id,
        'itemId': booking.itemId,
        'itemTitle': booking.itemTitle,
        'itemImageUrl': booking.itemImageUrl,
        'renterId': booking.renterId,
        'ownerId': booking.ownerId,
        'ownerName': booking.ownerName,
        'startDate': booking.startDate.toIso8601String(),
        'endDate': booking.endDate.toIso8601String(),
        'pricePerDay': booking.pricePerDay,
        'serviceFee': booking.serviceFee,
        'deposit': booking.deposit,
        'totalAmount': booking.totalAmount,
        'status': booking.status.name,
        'pickupLocation': booking.pickupLocation,
        'hasSmartLocker': booking.hasSmartLocker,
        'lockerCode': booking.lockerCode,
      };

  BookingModel _bookingFromMap(Map<String, dynamic> map) => BookingModel(
        id: map['id'] as String,
        itemId: map['itemId'] as String,
        itemTitle: map['itemTitle'] as String,
        itemImageUrl: map['itemImageUrl'] as String,
        renterId: map['renterId'] as String,
        ownerId: map['ownerId'] as String,
        ownerName: map['ownerName'] as String,
        startDate: DateTime.parse(map['startDate'] as String),
        endDate: DateTime.parse(map['endDate'] as String),
        pricePerDay: (map['pricePerDay'] as num).toDouble(),
        serviceFee: (map['serviceFee'] as num?)?.toDouble() ?? 0,
        deposit: (map['deposit'] as num?)?.toDouble() ?? 0,
        totalAmount: (map['totalAmount'] as num).toDouble(),
        status: BookingStatus.values.firstWhere(
          (status) => status.name == map['status'],
          orElse: () => BookingStatus.upcoming,
        ),
        pickupLocation: map['pickupLocation'] as String?,
        hasSmartLocker: map['hasSmartLocker'] as bool? ?? false,
        lockerCode: map['lockerCode'] as String?,
      );

  Map<String, dynamic> _conversationToMap(ConversationModel conversation) => {
        'id': conversation.id,
        'otherUserId': conversation.otherUserId,
        'otherUserName': conversation.otherUserName,
        'otherUserAvatar': conversation.otherUserAvatar,
        'lastMessage': conversation.lastMessage,
        'lastMessageTime': conversation.lastMessageTime.toIso8601String(),
        'unreadCount': conversation.unreadCount,
        'relatedItemId': conversation.relatedItemId,
        'relatedItemTitle': conversation.relatedItemTitle,
      };

  ConversationModel _conversationFromMap(Map<String, dynamic> map) =>
      ConversationModel(
        id: map['id'] as String,
        otherUserId: map['otherUserId'] as String,
        otherUserName: map['otherUserName'] as String,
        otherUserAvatar: map['otherUserAvatar'] as String?,
        lastMessage: map['lastMessage'] as String,
        lastMessageTime: DateTime.parse(map['lastMessageTime'] as String),
        unreadCount: map['unreadCount'] as int? ?? 0,
        relatedItemId: map['relatedItemId'] as String?,
        relatedItemTitle: map['relatedItemTitle'] as String?,
      );

  Map<String, dynamic> _messageToMap(MessageModel message) => {
        'id': message.id,
        'senderId': message.senderId,
        'receiverId': message.receiverId,
        'content': message.content,
        'timestamp': message.timestamp.toIso8601String(),
        'isRead': message.isRead,
        'type': message.type.name,
      };

  MessageModel _messageFromMap(Map<String, dynamic> map) => MessageModel(
        id: map['id'] as String,
        senderId: map['senderId'] as String,
        receiverId: map['receiverId'] as String,
        content: map['content'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        isRead: map['isRead'] as bool? ?? false,
        type: MessageType.values.firstWhere(
          (type) => type.name == map['type'],
          orElse: () => MessageType.text,
        ),
      );

  Map<String, dynamic> _notificationToMap(NotificationItem notification) => {
        'id': notification.id,
        'title': notification.title,
        'body': notification.body,
        'type': notification.type.name,
        'timestamp': notification.timestamp.toIso8601String(),
        'isRead': notification.isRead,
        'actionId': notification.actionId,
      };

  NotificationItem _notificationFromMap(Map<String, dynamic> map) =>
      NotificationItem(
        id: map['id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        type: NotificationType.values.firstWhere(
          (type) => type.name == map['type'],
          orElse: () => NotificationType.system,
        ),
        timestamp: DateTime.parse(map['timestamp'] as String),
        isRead: map['isRead'] as bool? ?? false,
        actionId: map['actionId'] as String?,
      );
}

class _AuthAccount {
  final String userId;
  final String email;
  final String? password;
  final String provider;

  const _AuthAccount({
    required this.userId,
    required this.email,
    this.password,
    required this.provider,
  });

  factory _AuthAccount.fromMap(Map<String, dynamic> map) => _AuthAccount(
        userId: map['userId'] as String,
        email: map['email'] as String,
        password: map['password'] as String?,
        provider: map['provider'] as String,
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'email': email,
        'password': password,
        'provider': provider,
      };
}

class _EmailLog {
  final String email;
  final String subject;
  final String body;
  final DateTime timestamp;

  const _EmailLog({
    required this.email,
    required this.subject,
    required this.body,
    required this.timestamp,
  });

  factory _EmailLog.fromMap(Map<String, dynamic> map) => _EmailLog(
        email: map['email'] as String,
        subject: map['subject'] as String,
        body: map['body'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );

  Map<String, dynamic> toMap() => {
        'email': email,
        'subject': subject,
        'body': body,
        'timestamp': timestamp.toIso8601String(),
      };
}
