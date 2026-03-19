// lib/utils/constants.dart
// App-wide constants

class AppConstants {
  // App info
  static const String appName = 'ShareHub';
  static const String appTagline = 'Rent anything, from anyone, nearby';

  // Routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String authGate = '/auth';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String emailVerification = '/email-verification';
  static const String passwordReset = '/password-reset';
  static const String home = '/home';
  static const String itemDetail = '/item-detail';
  static const String booking = '/booking';
  static const String favorites = '/favorites';
  static const String rentals = '/rentals';
  static const String addItem = '/add-item';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String chat = '/chat';
  static const String settings = '/settings';
  static const String smartFeatures = '/smart-features';

  // Fallback remote images used by seeded sample content
  static const String baseImageUrl = 'https://picsum.photos/seed';

  // Service fee rate
  static const double serviceFeeRate = 0.12;

  // Mock data counts
  static const int nearbyItemsCount = 8;
  static const int popularItemsCount = 6;
}

class AppAssets {
  static const String brandArtwork = 'assets/images/sharehub_brand_art.png';
  static const String launcherArtwork = 'assets/images/sharehub_launcher_art.png';
  static const String productSquareArtwork =
      'assets/images/sharehub_product_square.png';
}

class AppStrings {
  static const String searchHint = 'Search items nearby...';
  static const String noFavorites = 'No favorites yet';
  static const String noFavoritesSubtitle = 'Items you love will appear here';
  static const String noRentals = 'No rentals yet';
  static const String noRentalsSubtitle = 'Start renting to see your history here';
  static const String noNotifications = 'You\'re all caught up!';
  static const String noMessages = 'No messages yet';
}

class AppAuthStrings {
  static const String registrationFailed =
      'We could not create your account. Please try again.';
  static const String signInFailed =
      'We could not sign you in. Please try again.';
  static const String verificationEmailSent =
      'We sent a verification email to your inbox. Please confirm your email before signing in.';
  static const String verificationEmailResent =
      'A new verification email has been sent.';
  static const String passwordResetSent =
      'Password reset email sent successfully.';
  static const String passwordResetCheckInbox =
      'Please check your email to reset your password.';
  static const String passwordResetReady =
      'Enter your new password to finish resetting your account.';
  static const String passwordResetCompleted =
      'Password changed successfully.';
  static const String passwordResetLoginPrompt =
      'Log in with your new password to continue.';
  static const String passwordResetPendingTitle =
      'Reset email sent';
  static const String passwordResetPendingAction =
      'I changed my password';
  static const String passwordResetContinueAction =
      'Log in with new password';
  static const String passwordResetInvalidCode =
      'This password reset link is invalid or has already been used.';
  static const String passwordResetExpiredCode =
      'This password reset link has expired. Request a new email and try again.';
  static const String passwordResetConfirmFailed =
      'We could not reset your password. Please try again.';
  static const String signInFirstToResend =
      'Sign in first to resend the verification email.';
  static const String emailVerifiedSuccess = 'Your email has been verified.';
  static const String emailStillUnverified =
      'We have not detected email verification yet. Please check your inbox again.';
  static const String unverifiedEmail =
      'Your email is not verified yet. Please check your inbox.';
  static const String noInternet =
      'No internet connection. Check your network and try again.';
  static const String unknownError =
      'Something went wrong. Please try again.';
  static const String invalidEmail = 'Enter a valid email address.';
  static const String weakPassword =
      'Your password is too weak. Use at least 6 characters.';
  static const String emailAlreadyUsed =
      'This email address is already in use.';
  static const String userNotFound = 'No account was found for this email.';
  static const String wrongPassword =
      'Incorrect email or password. Please try again.';
  static const String tooManyRequests =
      'Too many sign-in attempts. Please try again later.';
  static const String providerDisabled =
      'Email and password sign-in is not enabled in Firebase.';
  static const String resetPasswordTooShort =
      'Use at least 6 characters for your new password.';
  static const String passwordsDoNotMatch = 'Passwords do not match.';
}
