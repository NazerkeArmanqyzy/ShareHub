# ShareHub 🔄

**Peer-to-peer rental marketplace for students**  
*Rent anything, from anyone, nearby*

---

## 📱 App Overview

ShareHub is a Flutter MVP app that lets students rent and share everyday items like cameras, tools, camping gear, sports equipment, and electronics from people nearby — instead of buying them.

## 🗂 Project Structure

```
lib/
├── main.dart                    # App entry point & routing
├── models/
│   ├── user_model.dart
│   ├── rental_item_model.dart
│   ├── booking_model.dart
│   ├── category_model.dart
│   ├── message_model.dart
│   └── notification_model.dart
├── screens/
│   ├── splash_screen.dart
│   ├── onboarding_screen.dart
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── main_shell.dart          # Bottom nav shell
│   ├── home_screen.dart
│   ├── item_detail_screen.dart
│   ├── booking_screen.dart
│   ├── favorites_screen.dart
│   ├── rentals_screen.dart
│   ├── add_item_screen.dart
│   ├── profile_screen.dart
│   ├── notifications_screen.dart
│   ├── chat_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── item_card.dart
│   └── common_widgets.dart
├── services/
│   └── mock_data_service.dart
└── utils/
    ├── app_theme.dart
    ├── constants.dart
    └── helpers.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x
- Dart 3.x
- Android Studio or VS Code with Flutter plugin

### Run the app

```bash
# 1. Get dependencies
flutter pub get

# 2. Run on device/emulator
flutter run

# 3. Build APK for presentation
flutter build apk --release
```

## 🎨 Design System

| Element       | Value                  |
|---------------|------------------------|
| Primary color | `#FF6B2C` (Orange)     |
| Font          | Poppins                |
| Corner radius | 14–16px (cards)        |
| Theme         | Light, clean, modern   |

## ✨ Smart Features (Placeholder / Future)

| Feature              | Status |
|----------------------|--------|
| AI Photo Search      | Beta UI |
| AI Price Advisor     | Beta UI |
| AI Demand Map        | Beta UI |
| Smart Lockers (QR)   | Beta UI |

## 📦 Screens Included

- ✅ Splash Screen
- ✅ 3-step Onboarding
- ✅ Login + Sign Up
- ✅ Home (Search, Categories, Nearby, Popular, Recommended)
- ✅ Item Detail with Gallery
- ✅ Booking with Calendar + Price Breakdown
- ✅ Favorites (Grid)
- ✅ My Rentals (Tabs: Active / Upcoming / Past)
- ✅ Add Item Form with AI Price Suggestion
- ✅ Profile with Stats + Listings
- ✅ Notifications Center
- ✅ Chat Inbox + Chat UI
- ✅ Settings

## 🔌 Backend Integration

The app uses `MockDataService` for all data. To connect a real backend:

1. Create API services in `lib/services/`
2. Replace `MockDataService` calls with real API calls
3. Add state management (Riverpod, Bloc, or Provider)
4. Integrate Firebase or Supabase for auth/database

---

*Built for student startup presentation — ShareHub MVP*
