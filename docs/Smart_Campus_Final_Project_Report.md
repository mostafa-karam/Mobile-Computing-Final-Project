# Smart Campus App — Final Project Report

**Course:** Mobile Computing  
**Project Title:** Smart Campus App  
**Platform & Framework:** Flutter 3.47.8 / Dart 3.13.7  
**Repository:** https://github.com/mostafa-karam/Mobile-Computing-Final-Project.git  
**Date:** December 7, 2026

---

## 1. Introduction

Modern university campuses rely on multiple disconnected channels for academic schedules, administrative announcements, campus services, and student profiles. Students frequently lose mobile connectivity inside lecture halls, underground labs, or transit corridors while checking their daily timetable, yet still expect real-time updates when online.

The **Smart Campus App** is a cross-platform Flutter application engineered to unify essential campus workflows into a cohesive, accessible, Material 3 mobile experience. It integrates **Firebase Authentication**, **Cloud Firestore**, **Firebase Realtime Database**, **Hive**, **SharedPreferences**, and the **Open-Meteo public REST API** while preserving strict separation of concerns across UI, state management, domain models, and data services.

---

## 2. Project Objectives

The primary objectives derived from the Mobile Computing Final Project specification are:

1. Build an intuitive, accessible Flutter UI with at least five functional screens, responsive layouts, high contrast, and support for increased device font scaling.
2. Implement secure, persistent email/password authentication via Firebase Authentication with clear, user-friendly error messages.
3. Store and manage user profile data (`name`, `email`, `photoUrl`, `createdAt`) in a Cloud Firestore `users` collection keyed by Firebase Auth `uid`, using external image URLs with automatic initials and error fallbacks (without paid Firebase Storage).
4. Stream live campus announcements (`title`, `body`, `timestamp`) from Firebase Realtime Database so additions, edits, and deletions appear immediately without manual refresh.
5. Implement a 100% offline-capable class schedule (`courseName`, `day`, `time`, `room`) with full CRUD using Hive, verified to operate independently of Firebase and internet connectivity (including airplane mode), alongside persistent user settings in SharedPreferences.
6. Fetch and parse live public REST API data (Open-Meteo Weather API) using the `http` package into typed Dart model classes with loading indicators, error handling, and retry support.

---

## 3. Application Overview

The Smart Campus App provides **eight complete screens** organized around an adaptive navigation shell:

1. **Login Screen (`LoginScreen`)**: Email/password sign-in, form validation, friendly Firebase error translation, link to Registration, direct access to the offline Hive schedule, and Local Preview Mode fallback when Firebase credentials are not yet configured.
2. **Registration Screen (`RegisterScreen`)**: Creates a Firebase Auth account and automatically writes the `users/{uid}` Firestore profile document.
3. **Home Dashboard (`DashboardScreen`)**: Displays a personalized greeting with the user's avatar/initials, quick-navigation cards, live Open-Meteo campus weather summary, today's offline classes, and the two latest live announcements.
4. **Class Schedule (`ScheduleScreen`)**: Full offline CRUD timetable grouped by weekday, sorted chronologically by start time, with a "TODAY" badge and weekday filter chips.
5. **Campus Announcements (`AnnouncementsScreen`)**: Real-time stream of campus notices sorted newest-first, with admin-restricted publish/edit/delete controls.
6. **Campus Information (`CampusInfoScreen`)**: Live campus weather details, 4-day Open-Meteo forecast, configurable campus coordinates, campus facility hours, and emergency support contacts.
7. **User Profile (`ProfileScreen`)**: Displays profile avatar (with initials fallback and error fallback), member join date, and an inline edit form updating `name` and `photoUrl` in Firestore.
8. **Settings (`SettingsScreen`)**: Light / Dark / System theme selector persisted via `SharedPreferences`, backend connection diagnostics, and logout with confirmation.

---

## 4. Flutter UI and Navigation Implementation

- **Navigation Architecture**: `SmartCampusApp` (`lib/app/app.dart`) wraps the app in a `MultiProvider` and renders `_AuthGate` as the home widget. `_AuthGate` reactively switches between `LoginScreen` and `MainShellScreen` based on `AuthProvider.isAuthenticated`. Secondary screens (`/register`, `/settings`, `/offline-schedule`) use named routes in `AppRoutes` (`lib/app/router.dart`).
- **Adaptive Shell**: `MainShellScreen` (`lib/screens/shell/main_shell_screen.dart`) renders a Material 3 `NavigationBar` on mobile screens (`< 760px`) and automatically adapts to a `NavigationRail` on wider viewports (`>= 760px`), preserving tab state with `IndexedStack`.
- **Accessibility & Font Scaling**: Layouts avoid fixed heights on text cards, wrap horizontal items with `Wrap`, use `Expanded`/`Flexible` inside rows, and wrap forms in `SingleChildScrollView`. Automated widget tests verify zero overflow exceptions at `2.0x` device font scaling (`TextScaler.linear(2.0)`).
- **Reusable Widgets**: Modular components under `lib/widgets/` include `CampusAvatar`, `WeatherCard`, `AnnouncementCard`, `ScheduleFormSheet`, `SectionHeader`, `LoadingStateView`, `EmptyStateView`, and `ErrorStateView`.

---

## 5. Firebase Authentication Implementation

- **Service Layer**: `FirebaseAuthService` (`lib/services/auth_service.dart`) wraps `FirebaseAuth.instance` for `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, `signOut`, and `authStateChanges()`.
- **Persistent Sessions**: Firebase Authentication persists tokens locally on device; `AuthProvider` subscribes to `authStateChanges()` at startup so reopening the app restores the authenticated session automatically without re-login.
- **Validation & Friendly Errors**: `Validators` (`lib/utils/validators.dart`) validates email syntax, password length (`>= 6`), and password confirmation client-side before network calls. `FirebaseAuthService.mapFirebaseAuthError` maps error codes (`wrong-password`, `invalid-credential`, `invalid-email`, `email-already-in-use`, `weak-password`, `user-not-found`, `user-disabled`, `too-many-requests`, `network-request-failed`, `operation-not-allowed`) into clear messages shown in an error banner.

---

## 6. Firestore User Profile Implementation

- **Collection & Document Key**: `FirestoreUserProfileService` (`lib/services/user_profile_service.dart`) stores documents in the `users` collection using the Firebase Auth `uid` as the exact document ID (`users/{uid}`).
- **Schema (`UserProfile`)**:
  - `name` (`String`)
  - `email` (`String`)
  - `photoUrl` (`String` — external image URL; Firebase Storage is deliberately avoided)
  - `createdAt` (`Timestamp`)
- **Lifecycle**:
  1. **Auto-creation**: Upon successful registration, `AuthProvider.register` immediately writes `UserProfile` to `users/{uid}`.
  2. **Real-time Reading & Editing**: `AuthProvider` watches `users/{uid}` via `.snapshots()` and updates `name` and `photoUrl` via `updateUserProfile`.
  3. **Avatar & Fallback**: `CampusAvatar` (`lib/widgets/campus_avatar.dart`) loads `photoUrl` via `Image.network` inside `ClipOval`. If `photoUrl` is empty or `errorBuilder` triggers (e.g., broken URL or offline), it seamlessly renders the user's computed initials (`UserProfile.initials`) over a university gradient circle.
- **Security Rules (`firestore.rules`)**: Enforces `request.auth != null && request.auth.uid == userId` for reads, creates, and updates, plus field type validation and immutability of `email` and `createdAt` on updates.

---

## 7. Firebase Realtime Database Implementation

- **Database Path & Schema**: `RtdbAnnouncementsService` (`lib/services/announcements_service.dart`) connects to `/announcements` in Firebase Realtime Database. Each child node stores `title` (`String`), `body` (`String`), and `timestamp` (`int` epoch milliseconds).
- **Live Sync Without Refresh**: `watchAnnouncements()` listens to `_database.ref('announcements').onValue`. Every snapshot maps child nodes into `List<Announcement>` sorted descending by `timestamp`. Adding, editing, or deleting a node in Firebase Console or from an authorized admin client updates the Flutter UI immediately.
- **Access Control**: Write buttons (`Post Notice`, `Edit`, `Delete`) in `AnnouncementsScreen` are only shown when `AuthProvider.isAdmin` is true (`CampusConfig.adminEmails`), and server-side security rules in `database.rules.json` enforce that only UIDs in `/admins/{uid}` or authorized admin emails can write to `/announcements`, while authenticated students have read-only access.
- **Formatting & States**: `DateTimeUtils.formatAnnouncementTimestamp` formats timestamps cleanly (e.g., `Today, 10:40 AM` or `Sun, Dec 6, 2026 • 9:40 AM`), and `AnnouncementsScreen` handles loading, empty, and error states with retry support.

---

## 8. Hive Offline Schedule Implementation

- **Zero Cloud/Network Dependency**: `ScheduleService` (`lib/services/schedule_service.dart`) opens a local Hive box (`class_schedule_box`) using `ScheduleItemAdapter` (`typeId = 0`, manual binary `TypeAdapter` in `lib/models/schedule_item.dart`). It has zero references to Firebase or HTTP.
- **Data Model (`ScheduleItem`)**: `id`, `courseName`, `day`, `time`, `room`. Unique IDs combine microsecond timestamps with a monotonic counter (`cls_<microseconds>_<counter>`) to prevent collisions during rapid consecutive writes.
- **Full CRUD & Enhancements**:
  - **Create / Edit**: `ScheduleFormSheet` (`lib/widgets/schedule_form_sheet.dart`) provides validated inputs for course name, weekday dropdown, class time (with `showTimePicker` helper), and room.
  - **Read & Organize**: `ScheduleProvider` groups classes by academic weekday, marks the current day with a `TODAY` pill, exposes `todayClasses` to the Dashboard, and sorts sessions chronologically using `DateTimeUtils.parseTimeToMinutes`.
  - **Delete**: Confirms deletion before removing from Hive.
  - **Standalone Offline Access**: Accessible directly from `LoginScreen` via **"Open Offline Class Schedule (Hive)"** so students can inspect and modify their timetable in airplane mode even if signed out.

---

## 9. SharedPreferences Implementation

- **Persisted Setting**: `PreferencesService` (`lib/services/preferences_service.dart`) stores the user's selected `ThemeMode` (`light`, `dark`, `system`) under key `smart_campus_theme_mode` in `SharedPreferences`.
- **Startup Restoration**: In `main.dart`, `preferencesService.loadThemeMode()` is awaited *before* `runApp(...)`, passing `initialThemeMode` into `SmartCampusApp` and `ThemeProvider`. This guarantees zero theme flicker on restart and applies the saved theme across every screen in the application.

---

## 10. External REST API Implementation

- **Provider & Endpoint**: `WeatherService` (`lib/services/weather_service.dart`) uses `package:http` to query the public Open-Meteo Forecast API (`https://api.open-meteo.com/v1/forecast`) with a 12-second timeout.
- **Configurable Campus Coordinates**: `CampusConfig.latitude`, `CampusConfig.longitude`, and `CampusConfig.timezone` (`lib/config/campus_config.dart`) allow switching campus locations without altering any service or UI code.
- **Typed Dart Models**: `WeatherInfo` and `DailyForecast` (`lib/models/weather_info.dart`) parse current temperature, apparent temperature, humidity, wind speed, precipitation, WMO weather codes, day/night flag, and 4-day daily min/max temperatures, throwing `FormatException` on malformed responses.
- **UI States & Error Handling**: `WeatherService` catches `TimeoutException`, `SocketException`, `http.ClientException`, `FormatException`, and non-200 HTTP status codes, surfacing clear `WeatherServiceException` messages in `WeatherCard` alongside a loading spinner and **Retry** button.

---

## 11. Application Architecture

The codebase follows a clean layered architecture:

1. **Configuration (`lib/config/`)**: Campus coordinates, facility directory, emergency contacts, and admin allowlist.
2. **Models (`lib/models/`)**: Immutable value classes (`UserProfile`, `Announcement`, `ScheduleItem`, `WeatherInfo`, `DailyForecast`) with explicit serialization.
3. **Services (`lib/services/`)**: Platform and I/O boundaries abstracted behind clean interfaces (`AuthService`, `UserProfileService`, `AnnouncementsService`) plus `ScheduleService`, `PreferencesService`, and `WeatherService`.
4. **Providers (`lib/providers/`)**: `ChangeNotifier` state holders coordinating async operations, loading/error states, and UI notifications.
5. **Screens & Widgets (`lib/screens/`, `lib/widgets/`)**: Declarative Material 3 UI consuming providers via `context.watch` / `context.read`.

---

## 12. Technology Justification

| Choice | Justification |
|---|---|
| **Flutter & Material 3** | Single Dart codebase targeting Android, Web, and Windows with consistent responsive Material 3 components and accessibility support. |
| **Provider** | Official lightweight `ChangeNotifier` state management with minimal boilerplate, strong testability via constructor injection, and clear separation from UI widgets. |
| **Firebase Authentication** | Managed email/password identity with built-in local session persistence, token refresh, and standardized error codes. |
| **Cloud Firestore (`users/{uid}`)** | Structured document database ideal for per-user profiles keyed by Auth `uid`, supporting fine-grained per-user security rules and `.snapshots()` listeners. Storing `photoUrl` as a string avoids Firebase Storage billing requirements. |
| **Firebase Realtime Database (`/announcements`)** | Ultra-low-latency JSON synchronization over WebSockets (`onValue`), making live broadcast announcements reflect instantly on add/edit/delete without polling or manual refresh. |
| **Hive** | Pure-Dart, zero-native-dependency binary NoSQL store providing synchronous reads and fast disk writes, guaranteeing 100% offline schedule availability in airplane mode. |
| **SharedPreferences** | Lightweight key-value storage specifically suited for small primitive user preferences like `ThemeMode` restored before the first frame. |
| **Open-Meteo REST API (`http`)** | Free, unauthenticated, reliable public weather API returning clean JSON with WMO codes, avoiding API key leakage in public repositories. |

---

## 13. Testing Methodology

Testing combined automated unit tests, automated widget tests, static analysis, native compilation checks, and live integration screenshot verification:

1. **Static Analysis**: `flutter analyze` across all Dart source and test files.
2. **Unit Tests (`test/unit/`)**:
   - Form validation and Firebase Auth error-code mapping (`validators_and_auth_errors_test.dart`).
   - Model serialization, initials computation, epoch parsing, and Open-Meteo JSON parsing (`models_serialization_test.dart`).
   - Real disk-backed Hive CRUD, chronological sorting, box close/reopen persistence, and `SharedPreferences` theme restoration (`hive_schedule_and_prefs_test.dart`).
   - HTTP `MockClient` tests for Open-Meteo 200 OK, HTTP 500, `SocketException`, and `WeatherProvider` error-to-retry recovery (`weather_service_test.dart`).
3. **Widget Tests (`test/widget/smart_campus_widget_test.dart`)**:
   - `CampusAvatar` empty-URL initials fallback.
   - Login form validation and navigation to Registration and Offline Schedule.
   - End-to-end authenticated preview flow: Dashboard weather, bottom navigation across all 5 tabs, Schedule add/edit/delete, Profile editing, and Settings Dark Mode persistence.
   - `2.0x` device font scaling stress test at `412×915` verifying zero layout overflow exceptions.
4. **Live Integration & Build Verification**:
   - `flutter build windows --debug` to compile the full native app.
   - `flutter test integration_test/screenshot_capture_test.dart -d windows` executing the live app against the real Open-Meteo HTTPS endpoint and capturing PNG screenshots.
   - `flutter build apk --debug` attempted to verify Android toolchain readiness.

---

## 14. Testing Results

| Check / Suite | Command | Result | Details |
|---|---|---|---|
| Static Analysis | `flutter analyze` | **PASS** | `No issues found!` |
| Unit & Widget Tests | `flutter test -r expanded` | **PASS (25/25)** | 20 unit tests + 5 widget tests passed; 0 failures, 0 skipped |
| Windows Debug Build | `flutter build windows --debug` | **PASS** | Built `build\windows\x64\runner\Debug\smart_campus.exe` |
| Live Integration Capture | `flutter test integration_test/screenshot_capture_test.dart -d windows` | **PASS (1/1)** | Captured all 10 screenshots including live `17°C • Partly Cloudy` Open-Meteo data |
| Android Debug APK | `flutter build apk --debug` | **BLOCKED (Host Env)** | Failed with `No Android SDK found. Try setting the ANDROID_HOME environment variable.` |

---

## 15. Challenges and Solutions

1. **Millisecond Timestamp Collisions in Hive IDs**:
   - *Challenge*: During automated Hive CRUD tests, consecutive `addClass` calls within the same millisecond on Windows produced identical `DateTime.now().microsecondsSinceEpoch` keys, overwriting earlier entries.
   - *Solution*: Added a monotonic static counter (`_idCounter`) in `ScheduleService.addClass` (`cls_<microseconds>_<counter>`), ensuring globally unique keys.
2. **Flutter `testWidgets` `FakeAsync` vs. Disk I/O**:
   - *Challenge*: Calling real Hive file I/O (`RandomAccessFile`) inside `testWidgets` (`FakeAsync` zone) caused pending async futures to stall widget test teardown.
   - *Solution*: Tested real disk-backed Hive persistence across box close/reopen in standard `test()` unit tests (`hive_schedule_and_prefs_test.dart`) and injected an in-memory `ScheduleService` subclass into widget tests to verify UI CRUD without `FakeAsync` deadlocks.
3. **Zero-Credential Firebase Safety & Local Preview**:
   - *Challenge*: Committing Firebase credentials to a public GitHub repository violates security best practices, yet evaluators and screenshot drivers need to run the app cleanly before linking a personal Firebase project.
   - *Solution*: Shipped a credential-free `lib/firebase_options.dart` template guarded by `FirebaseBootstrap.initialize()`, clearly presenting a Local Preview Mode option and standalone Offline Schedule access until `flutterfire configure` replaces `lib/firebase_options.dart` automatically.

---

## 16. Screenshots

All screenshots below were captured from the live running Smart Campus Flutter application at mobile phone resolution (`412×915` @ `2.0x` pixel ratio = `824×1830` PNG), including live Open-Meteo weather data fetched during execution:

1. **Login Screen** (`docs/screenshots/01_login.png`)
2. **Registration Screen** (`docs/screenshots/02_register.png`)
3. **Home Dashboard** (`docs/screenshots/03_dashboard.png`)
4. **Offline Class Schedule** (`docs/screenshots/04_schedule.png`)
5. **Add / Edit Class Sheet** (`docs/screenshots/05_add_edit_class.png`)
6. **Live Campus Announcements** (`docs/screenshots/06_announcements.png`)
7. **Campus Info & Live Open-Meteo Weather** (`docs/screenshots/07_campus_weather.png`)
8. **User Profile & Initials Fallback** (`docs/screenshots/08_profile.png`)
9. **Settings & Theme Persistence** (`docs/screenshots/09_settings.png`)
10. **Dark Mode Dashboard** (`docs/screenshots/10_dark_mode.png`)

*(Embedded visually in `docs/Smart_Campus_Final_Project_Report.docx` and `README.md`.)*

---

## 17. Conclusion

The **Smart Campus App** successfully fulfills all six mandatory requirements of the Mobile Computing Final Project: a responsive 8-screen Material 3 Flutter UI, Firebase Authentication with persistent sessions and friendly error handling, Cloud Firestore user profiles (`users/{uid}`) with URL/initials fallback, real-time Firebase Realtime Database announcements with admin write protection, a 100% offline Hive class schedule verified across restarts alongside SharedPreferences theme persistence, and live Open-Meteo REST weather integration. All 25 unit and widget tests pass with zero analyzer warnings, and full setup, testing, and demonstration documentation is provided for university evaluation.
