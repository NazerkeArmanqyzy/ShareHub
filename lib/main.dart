// lib/main.dart
// ShareHub - Peer-to-peer rental marketplace
// Entry point with routing configuration

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'firebase_options.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/auth_gate.dart';
import 'screens/email_verification_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/add_item_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/rentals_screen.dart';
import 'screens/smart_features_screen.dart';
import 'services/app_controller.dart';
import 'services/auth_link_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Lock to portrait orientation for a consistent mobile experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ShareHubApp());
}

class ShareHubApp extends StatefulWidget {
  const ShareHubApp({super.key});

  @override
  State<ShareHubApp> createState() => _ShareHubAppState();
}

class _ShareHubAppState extends State<ShareHubApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AuthLinkHandler.instance.initialize(_navigatorKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppController.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: AppController.instance.themeMode,
          initialRoute: AppConstants.splash,
          onGenerateRoute: (settings) {
            if (settings.name == AppConstants.passwordReset) {
              final args = settings.arguments as PasswordResetRouteArgs?;
              return MaterialPageRoute<void>(
                builder: (_) => ResetPasswordScreen(args: args),
                settings: settings,
              );
            }
            return null;
          },
          routes: {
            AppConstants.splash: (_) => const SplashScreen(),
            AppConstants.onboarding: (_) => const OnboardingScreen(),
            AppConstants.authGate: (_) => const AuthGate(),
            AppConstants.login: (_) => const LoginScreen(),
            AppConstants.signup: (_) => const SignupScreen(),
            AppConstants.emailVerification: (_) =>
                const EmailVerificationScreen(),
            AppConstants.home: (_) => const AuthGate(),
            AppConstants.itemDetail: (_) => const ItemDetailScreen(),
            AppConstants.booking: (_) => const BookingScreen(),
            AppConstants.addItem: (_) => const AddItemScreen(),
            AppConstants.notifications: (_) => const NotificationsScreen(),
            AppConstants.chat: (_) => const ChatInboxScreen(),
            AppConstants.settings: (_) => const SettingsScreen(),
            AppConstants.profile: (_) => const ProfileScreen(),
            AppConstants.rentals: (_) => const RentalsScreen(),
            AppConstants.smartFeatures: (_) => const SmartFeaturesScreen(),
          },
        );
      },
    );
  }
}
