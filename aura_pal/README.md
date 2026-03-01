# AuraPal

**For entertainment and self-reflection only.**

AuraPal is a Flutter app that provides entertainment-only aura readings from selfies, palm reading insights from guided Q&A, daily horoscopes, and friend compatibility scores.

> **Disclaimer:** AuraPal readings are NOT medical, psychological, scientific, or predictive. They are generated from simple image metrics and templates for fun and self-reflection.

## File Tree

```
aura_pal/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── assets/
│   └── images/
│       └── .gitkeep
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── models.dart                 # barrel export
│   │   ├── aura_archetype.dart         # AuraArchetype enum (7 types)
│   │   ├── aura_reading.dart           # AuraReading model
│   │   ├── daily_profile.dart          # DailyProfile + Horoscope models
│   │   ├── friend_profile.dart         # FriendProfile + FriendSharedSummary
│   │   ├── image_metrics.dart          # ImageMetrics (brightness/contrast/warmth)
│   │   ├── palm_reading.dart           # PalmReading + PalmTraits models
│   │   └── user_profile.dart           # UserProfile model
│   ├── providers/
│   │   ├── providers.dart              # barrel export
│   │   ├── friends_provider.dart       # FriendsNotifier (StateNotifier)
│   │   ├── reading_provider.dart       # ReadingNotifier (aura + palm flow)
│   │   ├── service_providers.dart      # singleton service providers
│   │   ├── settings_provider.dart      # AppSettings (StateNotifier)
│   │   └── user_provider.dart          # UserNotifier (profile management)
│   ├── screens/
│   │   ├── onboarding/
│   │   │   └── onboarding_screen.dart  # Welcome + profile creation
│   │   ├── read/
│   │   │   ├── read_tab.dart           # Main Read tab with actions + today card
│   │   │   ├── aura_scan_screen.dart   # Selfie capture + mood + energy
│   │   │   ├── aura_result_screen.dart # Aura result with glow + interpretation
│   │   │   ├── palm_scan_screen.dart   # Palm photo + guided Q&A
│   │   │   └── palm_result_screen.dart # Palm trait cards + interpretation
│   │   ├── friends/
│   │   │   ├── friends_tab.dart        # Friend list
│   │   │   ├── friend_detail_screen.dart # Friend aura + compatibility
│   │   │   ├── add_friend_screen.dart  # Code entry + QR scanner
│   │   │   └── my_invite_screen.dart   # QR display + share code
│   │   ├── history/
│   │   │   └── history_tab.dart        # Aura + Palm history with filters
│   │   ├── settings/
│   │   │   └── settings_tab.dart       # Privacy, mode, data, disclaimer
│   │   └── shared/
│   │       └── home_shell.dart         # Bottom navigation (4 tabs)
│   ├── services/
│   │   ├── services.dart               # barrel export
│   │   ├── aura_engine.dart            # Archetype mapping + interpretation
│   │   ├── cloud_service.dart          # CloudService interface + stubs
│   │   ├── demo_service.dart           # Mock data for demo mode
│   │   ├── friend_engine.dart          # Invite codes + compatibility
│   │   ├── horoscope_engine.dart       # Seeded daily horoscope generator
│   │   ├── image_metrics_service.dart  # On-device pixel analysis
│   │   ├── palm_engine.dart            # Palm Q&A mapping + interpretation
│   │   ├── permission_service.dart     # Camera/photos permission
│   │   └── storage_service.dart        # Hive local persistence
│   ├── theme/
│   │   └── app_theme.dart              # Material 3 light/dark themes
│   └── widgets/
│       ├── widgets.dart                # barrel export
│       ├── aura_glow.dart              # Animated radial gradient
│       ├── disclaimer_banner.dart      # Reusable disclaimer
│       ├── energy_slider.dart          # Energy level slider (0-100)
│       └── mood_chips.dart             # Selectable mood chips (max 3)
└── test/
    ├── aura_engine_test.dart           # AuraEngine mapping + scoring tests
    ├── friend_engine_test.dart         # Invite code + compatibility tests
    ├── horoscope_engine_test.dart      # Seeded horoscope determinism tests
    ├── image_metrics_service_test.dart # Pixel analysis tests
    ├── models_test.dart                # Serialization roundtrip tests
    └── palm_engine_test.dart           # Palm reading generation tests
```

## Setup Instructions

### Prerequisites
- Flutter SDK >= 3.10.0
- Dart SDK >= 3.0.0

### Quick Start

```bash
cd aura_pal
flutter pub get
flutter run
```

### Run Tests

```bash
cd aura_pal
flutter test
```

### Android Permissions

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Camera for selfie aura and palm scanning -->
    <uses-permission android:name="android.permission.CAMERA" />
    <!-- Photo library access -->
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />

    <application ...>
        ...
    </application>
</manifest>
```

### iOS Permissions

Add to `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>AuraPal uses your camera for selfie aura scans and palm readings. Photos are processed on-device and not stored by default.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>AuraPal can read photos from your library for aura analysis. Photos are processed on-device only.</string>
```

### Cloud Mode (Optional)

Cloud mode is fully stubbed and behind a toggle. To enable:

1. Create a Firebase project
2. Add `google-services.json` to `android/app/`
3. Add `GoogleService-Info.plist` to `ios/Runner/`
4. Uncomment `firebase_core` initialization in `cloud_service.dart`
5. Enable Anonymous Auth in Firebase Console
6. Create Firestore collections: `users`, `invites`, `friendships`

**Important:** Cloud mode only stores derived summaries, never raw photos.

## Architecture

- **Feature-first structure** with clean separation of UI / services / state
- **MVVM-ish pattern** using Riverpod StateNotifiers as view models
- **Pure logic services** (AuraEngine, PalmEngine, HoroscopeEngine, FriendEngine) are easily testable
- **Privacy-first**: photos processed on-device, only derived metrics stored

## Key Features

| Feature | Description |
|---------|-------------|
| Selfie Aura | Analyze selfie → aura archetype + energy score + interpretation |
| Palm Reading | Guided Q&A + image quality → trait cards + interpretation |
| Daily Horoscope | Seeded by userId + date → deterministic daily content |
| Friends | Invite codes + QR → compatibility scoring |
| History | Browse past readings, filter by aura color |
| Demo Mode | Works immediately with mock data, no camera needed |
| Privacy | On-device processing, no uploads, full data export/delete |
