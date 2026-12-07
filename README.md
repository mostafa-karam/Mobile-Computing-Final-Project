# Smart Campus App | Mobile Computing | Final Project

A university **Smart Campus** mobile and multi-platform application built with **Flutter** and **Dart** for the Mobile Computing Final Project. It combines Firebase cloud services, 100% offline local persistence via Hive and SharedPreferences, and live campus weather from the Open-Meteo public REST API in a responsive Material 3 interface.

---

## Features

1. **8 Complete Functional Screens & Adaptive Navigation**
   - **Login** (`LoginScreen`): Email/password sign-in, validation, friendly error messages, direct Offline Schedule shortcut, and Local Preview Mode fallback when Firebase is unlinked.
   - **Registration** (`RegisterScreen`): Account creation with automatic Cloud Firestore `users/{uid}` provisioning.
   - **Home Dashboard** (`DashboardScreen`): Personalized welcome card with avatar/initials, quick navigation tiles, live Open-Meteo weather summary, today's offline classes, and latest live announcements.
   - **Class Schedule** (`ScheduleScreen`): Full CRUD (`Create`, `Read`, `Update`, `Delete`) stored offline in Hive, grouped by weekday, sorted chronologically, with today highlighting and weekday filter chips.
   - **Campus Announcements** (`AnnouncementsScreen`): Live-streaming Firebase Realtime Database feed (`onValue`) reflecting additions, edits, and deletions without manual refresh; admin-restricted write controls.
   - **Campus Information** (`CampusInfoScreen`): Live Open-Meteo weather + 4-day forecast, configurable campus coordinates, campus facility hours, and emergency contacts.
   - **User Profile** (`ProfileScreen`): Reads and updates `name` and `photoUrl` in Firestore `users/{uid}`, displaying `Image.network` with automatic initials fallback when `photoUrl` is empty or fails to load.
   - **Settings** (`SettingsScreen`): Light / Dark / System theme switcher persisted with `SharedPreferences`, application diagnostics, and logout.

2. **Accessibility & Responsive Design**
   - Adaptive `NavigationBar` on mobile viewports and `NavigationRail` on wider viewports (`>= 760px`).
   - Tested at `2.0x` system font scale (`TextScaler.linear(2.0)`) on a narrow `412×915` viewport with zero render overflow exceptions.
   - High-contrast Material 3 Light and Dark color palettes.

---

## Technologies Used

| Layer | Technology / Package | Purpose |
|---|---|---|
| UI Framework | Flutter `3.47.8` / Dart `3.13.7` | Cross-platform Material 3 mobile/desktop/web UI |
| State Management | `provider` (`^6.1.5+1`) | Reactive `ChangeNotifier` state management |
| Authentication | `firebase_auth` (`^7.1.0`) | Email/password login, registration, persistent session |
| User Profile DB | `cloud_firestore` (`^7.2.0`) | `users/{uid}` documents (`name`, `email`, `photoUrl`, `createdAt`) |
| Live Notices DB | `firebase_database` (`^13.1.0`) | Real-time `onValue` stream at `/announcements` |
| Offline Schedule | `hive` (`^2.2.3`) & `hive_flutter` | 100% offline NoSQL box for CRUD class schedule |
| App Settings | `shared_preferences` (`^2.5.6`) | Persistent `ThemeMode` across app restarts |
| External REST API | `http` (`^1.6.0`) + Open-Meteo API | Live campus weather & multi-day forecast |
| Formatting | `intl` (`^0.20.3`) | Locale-safe date and timestamp formatting |

---

## Architecture

```text
lib/
├── main.dart                         # App bootstrap (Hive, SharedPreferences, Firebase)
├── firebase_options.dart             # Credential-free template (populated by flutterfire configure)
├── app/
│   ├── app.dart                      # MultiProvider wiring, ThemeMode, AuthGate
│   ├── router.dart                   # Named route table
│   └── theme/app_theme.dart          # Material 3 Light & Dark university themes
├── config/
│   └── campus_config.dart            # Configurable campus coordinates, facilities, admin emails
├── models/
│   ├── announcement.dart             # RTDB announcement model
│   ├── schedule_item.dart            # Hive ScheduleItem + manual TypeAdapter
│   ├── user_profile.dart             # Firestore user profile + initials helper
│   └── weather_info.dart             # Open-Meteo JSON parser + WMO code mapping
├── services/
│   ├── firebase_bootstrap.dart       # Safe Firebase initialization guard
│   ├── auth_service.dart             # FirebaseAuth + friendly error code mapping
│   ├── user_profile_service.dart     # Firestore users/{uid} CRUD & stream
│   ├── announcements_service.dart    # RTDB /announcements stream & admin writes
│   ├── schedule_service.dart         # 100% offline Hive CRUD & chronological sort
│   ├── preferences_service.dart      # SharedPreferences theme persistence
│   └── weather_service.dart          # Open-Meteo HTTP client & error handling
├── providers/
│   ├── auth_provider.dart
│   ├── schedule_provider.dart
│   ├── announcements_provider.dart
│   ├── weather_provider.dart
│   └── theme_provider.dart
├── screens/
│   ├── auth/{login_screen.dart, register_screen.dart}
│   ├── shell/main_shell_screen.dart
│   ├── dashboard/dashboard_screen.dart
│   ├── schedule/schedule_screen.dart
│   ├── announcements/announcements_screen.dart
│   ├── campus_info/campus_info_screen.dart
│   ├── profile/profile_screen.dart
│   └── settings/settings_screen.dart
├── widgets/
│   ├── announcement_card.dart
│   ├── campus_avatar.dart
│   ├── schedule_form_sheet.dart
│   ├── section_header.dart
│   ├── state_views.dart
│   └── weather_card.dart
└── utils/
    ├── date_time_utils.dart
    └── validators.dart
```

---

## Installation & How to Run

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Configure Firebase** (required for live Auth, Firestore, and Realtime Database):
   - Copy `firebase_env.example.json` to `firebase_env.json` (gitignored) and fill in your Firebase Web/Android keys (or run `flutterfire configure` locally).
   - Follow [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) for Firestore/RTDB rules setup.
   *(If `firebase_env.json` is not supplied at run time, the app launches cleanly and offers **Local Preview Mode** plus direct access to the **Offline Class Schedule** and live **Open-Meteo Weather**.)*
3. **Run the app:**
   ```bash
   flutter run -d chrome --dart-define-from-file=firebase_env.json
   ```

---

## API Configuration

Campus weather coordinates and metadata are centralized in [`lib/config/campus_config.dart`](lib/config/campus_config.dart):
- `CampusConfig.latitude` (default `30.0444`)
- `CampusConfig.longitude` (default `31.2357`)
- `CampusConfig.timezone` (default `'auto'`)

Update these constants to point the weather service to any university campus without changing any service or UI logic.

---

## Testing

Run static analysis and the complete automated unit + widget test suite:

```bash
flutter analyze
flutter test -r expanded
```

**Observed Results (2026-12-07):**
- `flutter analyze`: **0 issues found**.
- `flutter test`: **25 / 25 tests passed** (20 unit tests covering validators, Firebase Auth error mapping, model serialization, real Hive persistence across box reopen, simulated airplane-mode zero-network CRUD, SharedPreferences theme persistence, Open-Meteo JSON parsing, HTTP 500 & `SocketException` handling + 5 widget tests covering avatar initials fallback on empty and broken URLs, form validation & navigation, full CRUD/profile/theme flow, and `2.0x` font scaling without overflow).
- `flutter build web --release`: **Succeeded** (`build\web`, linked to Firebase project `smart-campus-mk26`).
- `flutter test tool/capture_screenshots_test.dart -r expanded`: **1 / 1 passed** (captured all 10 live screenshots with Firebase linked and live Open-Meteo weather).

See [`docs/DEMONSTRATION_GUIDE.md`](docs/DEMONSTRATION_GUIDE.md) for the step-by-step airplane-mode verification procedure.

---

## Screenshots

| Login | Registration | Home Dashboard | Class Schedule | Add / Edit Class |
|---|---|---|---|---|
| ![Login](docs/screenshots/01_login.png) | ![Register](docs/screenshots/02_register.png) | ![Dashboard](docs/screenshots/03_dashboard.png) | ![Schedule](docs/screenshots/04_schedule.png) | ![Add Class](docs/screenshots/05_add_edit_class.png) |

| Announcements | Campus Weather | User Profile | Settings | Dark Mode |
|---|---|---|---|---|
| ![Announcements](docs/screenshots/06_announcements.png) | ![Weather](docs/screenshots/07_campus_weather.png) | ![Profile](docs/screenshots/08_profile.png) | ![Settings](docs/screenshots/09_settings.png) | ![Dark Mode](docs/screenshots/10_dark_mode.png) |

---

## Documentation

- [Comprehensive Final Project Report (Markdown)](docs/Smart_Campus_Final_Project_Report.md)
- [Comprehensive Final Project Report (DOCX)](docs/Smart_Campus_Final_Project_Report.docx)
- [Firebase Setup & Security Rules Guide](docs/FIREBASE_SETUP.md)
- [Live & Airplane-Mode Demonstration Guide](docs/DEMONSTRATION_GUIDE.md)

---

## Known Limitations

- **Android APK Build on Current Host**: Android SDK / Android Studio is not installed on the build machine (`No Android SDK found. Try setting the ANDROID_HOME environment variable.`), so `flutter build apk --debug` must be executed on a machine with Android SDK installed.
- **Firebase Credentials**: No Firebase API keys or `google-services.json` are committed to this public repository for security. Linking a live Firebase project requires running `flutterfire configure` with your Google account (detailed in `docs/FIREBASE_SETUP.md`).
