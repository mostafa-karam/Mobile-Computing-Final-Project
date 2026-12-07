# Smart Campus App — Mobile Computing Final Project Technical Report

---

## PRELIMINARY PAGES

### Cover & Project Title Information

- **University:** `[University Name — Placeholder]`
- **Faculty / Department:** `[Faculty / Department Name — Placeholder]`
- **Course Title & Code:** Mobile Computing (`[Course Code — Placeholder]`, Fall 2026)
- **Project Title:** **Smart Campus App**
- **Instructor / Supervisor:** `[Instructor / Supervisor Name — Placeholder]`
- **Student Information:**

| Student Name | Student ID | Role / Contribution |
|---|---|---|
| `[Student 1 Name — Placeholder]` | `[Student 1 ID]` | `[Role — Placeholder]` |
| `[Student 2 Name — Placeholder]` | `[Student 2 ID]` | `[Role — Placeholder]` |
| `[Student 3 Name — Placeholder]` | `[Student 3 ID]` | `[Role — Placeholder]` |

- **Submission Date:** `[Submission Date — e.g., December 2026]`
- **GitHub Repository:** https://github.com/mostafa-karam/Mobile-Computing-Final-Project.git

---

### Declaration

We hereby declare that this technical report and the accompanying **Smart Campus App** software artifact submitted for the Mobile Computing Final Project represent our team's original engineering and documentation work, except where external frameworks, libraries, APIs, and official technical references are explicitly cited. All source code details, architectural diagrams, screenshots, and test outcomes reported herein are derived directly from the implemented workspace repository.

- **Signatures:** `[Student Signatures — Placeholder]`
- **Date:** `[Date — Placeholder]`

---

### Acknowledgement

We express our sincere gratitude to `[Instructor Name — Placeholder]` and the teaching assistants of the Mobile Computing course for providing the project specification, practical laboratory sessions, and constructive guidance on mobile architecture, cloud synchronization, and offline-first persistence. We also acknowledge the open-source maintainers of Flutter, Dart, FlutterFire, Hive, and Open-Meteo whose tools enabled this implementation.

---

### Abstract

University students routinely rely on fragmented portals to check class timetables, read administrative notices, verify campus facility hours, and maintain personal profiles. In real academic settings—such as lecture halls with poor cellular reception or evaluation under airplane mode—schedule access must remain operational without internet connectivity while cloud announcements and weather information update dynamically when online. This report documents the design, implementation, and verification of the **Smart Campus App**, a cross-platform mobile and web application developed with **Flutter 3.47.8** and **Dart 3.13.7** using Material 3. The application implements eight responsive screens backed by `provider` state management and clean separation across models, services, and UI layers. Cloud capabilities integrate **Firebase Authentication** for persistent email/password sessions, **Cloud Firestore** (`users/{uid}`) for UID-keyed student profiles with URL-based avatars and initials fallbacks, and **Firebase Realtime Database** (`/announcements`) for zero-refresh live notice streaming with admin-restricted writes. Local offline resilience is achieved through **Hive** (`class_schedule_box`) supporting full offline CRUD timetable management and **SharedPreferences** for persistent theme restoration (`light`, `dark`, `system`). Real-time campus weather is fetched from the **Open-Meteo REST API** using `package:http` and parsed into typed Dart models with loading, error, and retry states. Verification via `flutter analyze` produced zero issues, all **25/25** automated unit and widget tests passed (including simulated blocked-network Hive tests), live end-to-end Firebase Auth, Firestore, RTDB, and Open-Meteo verification succeeded on Chrome Web, while native Android APK compilation remains blocked on the build host due to an absent Android SDK.

---

### List of Abbreviations

| Abbreviation | Full Term |
|---|---|
| API | Application Programming Interface |
| APK | Android Application Package |
| CRUD | Create, Read, Update, Delete |
| HTTP / HTTPS | Hypertext Transfer Protocol / Secure |
| IDE | Integrated Development Environment |
| JSON | JavaScript Object Notation |
| M3 | Material Design 3 |
| NoSQL | Not Only SQL |
| REST | Representational State Transfer |
| RTDB | Firebase Realtime Database |
| SDK | Software Development Kit |
| UI / UX | User Interface / User Experience |
| UID | Unique User Identifier (Firebase Authentication) |
| URL | Uniform Resource Locator |
| WMO | World Meteorological Organization |

---

## CHAPTER 1 — INTRODUCTION

### 1.1 Background

Modern higher-education campuses operate as dynamic ecosystems where students move continuously between classrooms, laboratories, libraries, and administrative offices. Essential daily workflows—checking upcoming lectures and room numbers, monitoring urgent departmental announcements, checking local campus weather before commuting, and maintaining up-to-date student contact profiles—are often scattered across separate websites, static PDFs, and messaging groups. Mobile computing technologies allow these workflows to be consolidated into a single responsive client capable of combining real-time cloud synchronization with resilient on-device storage.

### 1.2 Problem Statement

Students frequently face four practical obstacles when relying on conventional web portals or naive online-only mobile applications:

1. **Loss of Schedule Access Offline:** Lecture timetables hosted solely in cloud databases become inaccessible in basement laboratories, crowded auditoriums, or airplane mode.
2. **Delayed Campus Announcements:** Static notice boards or polling-based feeds require manual refreshes and fail to reflect urgent cancellations or room changes in real time.
3. **Fragmented Identity & Profile Management:** Without persistent authentication and UID-bound cloud profiles, students must re-authenticate repeatedly or lack control over basic profile details.
4. **Lack of Live Contextual Information:** Campus apps rarely integrate external environmental data (such as live weather conditions and multi-day forecasts) with clear loading and offline failure recovery.

### 1.3 Motivation

The Mobile Computing curriculum emphasizes combining declarative cross-platform UI construction, cloud Backend-as-a-Service (BaaS) integration, local binary/key-value persistence, and external REST API consumption. Building the **Smart Campus App** from scratch provides a realistic engineering testbed where each technology is selected for its architectural strengths—specifically pairing Firebase's managed authentication and real-time databases with Hive's zero-network local storage.

### 1.4 Project Purpose

The purpose of this project is to design, implement, test, and document a complete, submission-ready **Smart Campus App** satisfying every mandatory requirement specified in `Fall26_Mobile_Computing_Final_Project_Smart_Campus.pdf`.

### 1.5 Project Objectives

1. Construct an accessible, responsive Flutter Material 3 interface comprising at least five functional screens (eight implemented) supporting large device font scaling and high-contrast light/dark themes.
2. Implement persistent email/password registration, login, and logout using Firebase Authentication with form validation and user-friendly error messages.
3. Provision and manage student profiles (`name`, `email`, `photoUrl`, `createdAt`) in Cloud Firestore under `users/{uid}`, storing images as external URLs with automatic initials and error fallbacks.
4. Stream campus announcements (`title`, `body`, `timestamp`) in real time using Firebase Realtime Database so additions, edits, and deletions reflect immediately without manual refresh.
5. Build a 100% offline-capable class schedule (`courseName`, `day`, `time`, `room`) with full CRUD using Hive alongside persistent application theme preferences in SharedPreferences.
6. Fetch, parse, and display live campus weather data from the Open-Meteo public REST API using `package:http` with typed Dart models, loading indicators, error handling, and retry controls.

### 1.6 Project Scope

The implemented scope encompasses the complete Flutter client (`lib/`), automated unit and widget tests (`test/`), Firebase security rules (`firestore.rules`, `database.rules.json`), Firebase project wiring (`smart-campus-mk26`), live screenshot capture (`docs/screenshots/`), architectural diagrams (`docs/diagrams/`), and submission documentation. Out-of-scope features—such as push notifications via FCM, automated university ERP timetable import, or paid Firebase Storage binary uploads—are documented as future enhancements rather than claimed as implemented.

### 1.7 Proposed Solution

The proposed solution adopts a layered Flutter architecture powered by `provider` (`ChangeNotifier`) state management:
- **Cloud Layer (`smart-campus-mk26`):** `FirebaseAuth` handles identity and persistent tokens; Cloud Firestore stores `users/{uid}` profiles; Firebase Realtime Database pushes live `/announcements` over WebSockets.
- **Offline Persistence Layer:** `ScheduleService` opens a local Hive box (`class_schedule_box`) with a manual binary `ScheduleItemAdapter` (`typeId = 0`), operating independently of Firebase and the internet. `PreferencesService` persists `ThemeMode` via `SharedPreferences`.
- **External API Layer:** `WeatherService` queries Open-Meteo over HTTPS using `package:http` and configurable coordinates in `CampusConfig`.

### 1.8 Expected Outcomes

Upon completion, a student can register once, remain signed in across app restarts, update their profile name and avatar URL, observe live announcements pushed from Firebase Console or an admin account, inspect live campus weather with graceful offline retry behavior, toggle and persist dark mode, and manage their weekly class schedule reliably in airplane mode.

### 1.9 Report Organization

- **Chapter 2** analyzes functional, non-functional, hardware, software, and user requirements alongside a Requirements Traceability Matrix.
- **Chapter 3** presents system architecture, data models, security rules, and eight technical diagrams.
- **Chapter 4** evaluates every technology and package selected in `pubspec.yaml`.
- **Chapter 5** details the exact source-level implementation of all six components.
- **Chapter 6** showcases and explains all ten live captured application screens.
- **Chapter 7** documents testing strategy, test cases, and verified execution outcomes.
- **Chapter 8** examines security posture, configuration hygiene, limitations, and future work.
- **Chapter 9** concludes the report, followed by IEEE-style **References** and **Appendices A–G**.

---

## CHAPTER 2 — REQUIREMENTS ANALYSIS

### 2.1 Functional Requirements

| Req ID | Component | Functional Requirement Description |
|---|---|---|
| **FR-1** | Flutter UI & Navigation | Provide at least 5 functional screens (8 implemented: Login, Registration, Home Dashboard, Class Schedule, Campus Announcements, Campus Info, Profile, Settings) with adaptive navigation (`NavigationBar`/`NavigationRail` + named routes) and accessible responsive layouts. |
| **FR-2** | Firebase Authentication | Support email/password registration, login, logout, persistent authentication across restarts (`authStateChanges()`), client-side form validation, and clear error messages (`wrong-password`, `invalid-email`, `email-already-in-use`, `weak-password`, `network-request-failed`). |
| **FR-3** | Firestore User Profile | Automatically create a document in collection `users` with document ID equal to Auth `uid` containing `name`, `email`, `photoUrl`, and `createdAt`; allow reading and updating `name` and `photoUrl`; render `Image.network` with initials fallback when empty or failing to load (no Firebase Storage). |
| **FR-4** | Realtime Database Notices | Store announcements (`title`, `body`, `timestamp`) in Firebase Realtime Database; stream updates instantaneously (`onValue`) when added, edited, or deleted; format timestamps; restrict in-app writes to authorized admins; handle loading/empty/error states. |
| **FR-5** | Offline Schedule & Prefs | Persist classes (`courseName`, `day`, `time`, `room`) locally in Hive with full CRUD, weekday grouping, today highlight, chronological sorting, and validation—functioning 100% offline in airplane mode; persist `ThemeMode` in `SharedPreferences` across restarts. |
| **FR-6** | External REST API | Fetch live campus weather from Open-Meteo via `http`, parse JSON into typed Dart models (`WeatherInfo`, `DailyForecast`), show loading indicator, handle missing internet/HTTP errors clearly, provide retry functionality, and externalize campus coordinates in `CampusConfig`. |

### 2.2 Non-Functional Requirements

- **Usability & Accessibility:** Support `2.0x` device font scaling (`TextScaler.linear(2.0)`) without render overflow; provide `48dp` minimum button heights and high-contrast Material 3 color schemes in Light and Dark themes.
- **Reliability & Offline Availability:** Schedule CRUD and theme persistence must initialize before UI rendering in `main.dart` and never block on network availability.
- **Maintainability:** Separate presentation (`screens/`, `widgets/`), state (`providers/`), services (`services/`), and models (`models/`), using service abstractions (`AuthService`, `UserProfileService`, `AnnouncementsService`) for testability.
- **Security & Privacy:** Enforce per-UID access in `firestore.rules`, admin-only writes in `database.rules.json`, and zero hardcoded API keys in tracked source code (`lib/firebase_options.dart` reads `--dart-define-from-file=firebase_env.json`).

### 2.3 Hardware Requirements

- **Development Workstation:** 64-bit Windows/macOS/Linux host, minimum 8 GB RAM (16 GB recommended), ~15 GB free disk space for Android/desktop toolchains.
- **Target Mobile / Web Device:** Android smartphone/emulator running Android 6.0+ (`minSdk >= 23` configured in `android/app/build.gradle.kts`), or modern Chromium/Edge browser for web execution.

### 2.4 Software Requirements

- **Flutter SDK:** `3.47.8` (stable) with **Dart SDK** `^3.13.7` (`pubspec.yaml`).
- **Packages:** `firebase_core ^5.2.0`, `firebase_auth ^7.1.0`, `cloud_firestore ^7.2.0`, `firebase_database ^13.1.0`, `hive ^2.2.3`, `hive_flutter ^1.1.0`, `shared_preferences ^2.5.6`, `http ^1.6.0`, `provider ^6.1.5+1`, `intl ^0.20.3`, `cupertino_icons ^1.0.8`.
- **Development & QA Tools:** `flutter_test`, `integration_test`, `flutter_lints ^6.0.0`, Firebase CLI (`15.38.1`), Git.

### 2.5 User Requirements

- **Student Users:** Sign up quickly, stay logged in, view today's classes and weather at a glance, manage weekly classes offline, receive instant campus announcements, customize profile name/avatar URL, and switch between light and dark themes.
- **Authorized Campus Administrators:** Publish, edit, and delete announcements from either Firebase Console or in-app admin controls (`CampusConfig.adminEmails` / `/admins/{uid}`).

### 2.6 System Constraints

1. **No Paid Firebase Storage:** Profile photos must be stored as URLs in Firestore rather than uploaded binaries.
2. **Airplane-Mode Schedule Isolation:** `ScheduleService` cannot depend on Firebase offline cache or external APIs.
3. **Host Android SDK Absence:** On the current build workstation, Android SDK is not installed, restricting native Android APK compilation to a host with `ANDROID_HOME` configured.

### 2.7 Use Cases & Requirements Traceability Matrix

Primary use cases include: **UC-1** Student Registration & Auto-Profile Creation, **UC-2** Persistent Sign-In & Error Recovery, **UC-3** Profile Update & Avatar Fallback, **UC-4** Real-Time Announcement Consumption (and Admin Publishing), **UC-5** Offline Timetable Management in Airplane Mode, **UC-6** Live Weather Lookup & Offline Retry, and **UC-7** Theme Mode Persistence.

**Table 2.1: Requirements Traceability Matrix**

| Assignment Requirement | Implementation Module | Primary Source Files | Verification Method | Status |
|---|---|---|---|---|
| **Comp 1:** >= 5 Flutter screens, navigation, accessibility, contrast | Shell, Router, Theme, 8 Screens, Widgets | `lib/app/app.dart`, `router.dart`, `app_theme.dart`, `main_shell_screen.dart`, `lib/screens/**` | Widget tests (`smart_campus_widget_test.dart`), `2.0x` font scale test, live screenshots | **Implemented & Verified** |
| **Comp 2:** Firebase Auth (register, login, logout, persistent session, errors) | `FirebaseAuthService`, `AuthProvider`, `Validators` | `lib/services/auth_service.dart`, `lib/providers/auth_provider.dart`, `login_screen.dart`, `register_screen.dart` | Unit error-mapping tests + Live Chrome Web registration against `smart-campus-mk26` | **Implemented & Verified** |
| **Comp 3:** Firestore `users/{uid}` (`name`, `email`, `photoUrl`, `createdAt`), edit, URL + initials fallback | `FirestoreUserProfileService`, `UserProfile`, `CampusAvatar` | `lib/services/user_profile_service.dart`, `user_profile.dart`, `profile_screen.dart`, `campus_avatar.dart`, `firestore.rules` | Serialization unit tests, `CampusAvatar` empty & broken URL tests, live Firestore write check | **Implemented & Verified** |
| **Comp 4:** RTDB `/announcements` (`title`, `body`, `timestamp`), live stream, admin writes | `RtdbAnnouncementsService`, `AnnouncementsProvider`, `AnnouncementCard` | `lib/services/announcements_service.dart`, `announcements_provider.dart`, `announcements_screen.dart`, `database.rules.json` | Model unit tests, RTDB rules deployment, seeded `/announcements` streamed in live browser test | **Implemented & Verified** |
| **Comp 5:** Hive offline CRUD schedule (airplane mode) + SharedPreferences setting | `ScheduleService`, `ScheduleItemAdapter`, `PreferencesService`, `ThemeProvider` | `lib/services/schedule_service.dart`, `schedule_item.dart`, `schedule_screen.dart`, `preferences_service.dart`, `theme_provider.dart`, `settings_screen.dart` | Real Hive reopen unit tests, simulated blocked-network (`HttpOverrides`) test, widget CRUD & Dark Mode test | **Implemented & Verified** |
| **Comp 6:** Public REST API (`http`), Dart model, loading, error, retry | `WeatherService`, `WeatherInfo`, `WeatherProvider`, `WeatherCard` | `lib/services/weather_service.dart`, `weather_info.dart`, `weather_provider.dart`, `weather_card.dart`, `campus_config.dart` | `MockClient` unit tests (200/500/`SocketException`/retry) + Live Open-Meteo fetch (`18°C`) in browser & screenshots | **Implemented & Verified** |

---

## CHAPTER 3 — SYSTEM ARCHITECTURE AND DESIGN

### 3.1 Overall System Architecture

The Smart Campus App integrates a Flutter presentation/state client with three persistence and data backends: local on-device storage (Hive and SharedPreferences), Firebase Cloud Services (`smart-campus-mk26`), and the external Open-Meteo REST API. As shown in **Figure 3.1**, offline timetable and theme storage never traverse the network layer, ensuring deterministic offline availability.

![Figure 3.1: Overall System Architecture of the Smart Campus App](diagrams/fig3_1_overall_system_architecture.png)

### 3.2 Application Architecture

Inside `lib/`, responsibilities are cleanly decoupled across seven directories (**Figure 3.2**): `app/` (entry wiring, routing, themes), `config/` (campus metadata and coordinates), `models/` (typed domain objects), `services/` (I/O boundaries), `providers/` (`ChangeNotifier` state), `screens/` (8 feature screens + shell), `widgets/` (reusable UI components), and `utils/` (validation and formatting).

![Figure 3.2: Application Component Architecture (lib/)](diagrams/fig3_2_application_component_diagram.png)

### 3.3 Flutter UI Architecture

`AppTheme` (`lib/app/theme/app_theme.dart`) builds cohesive Material 3 `ThemeData` instances for both Light (`_universityNavy = #1A3A6E`, `_academicAmber = #B45309`, `_campusTeal = #0F766E`) and Dark (`#9DBBFF`, `#FBBF24`, `#5EEAD4`) modes with explicit `fontFamily: 'Roboto'`, outlined `CardThemeData` (`borderRadius: 18`), rounded `InputDecorationTheme`, and `48dp` button touch targets.

### 3.4 Navigation Design

Root routing is governed declaratively by `_AuthGate` inside `SmartCampusApp` (`lib/app/app.dart`) combined with `AppRoutes.onGenerateRoute` (`lib/app/router.dart`). As illustrated in **Figure 3.8**, unauthenticated users can navigate from `LoginScreen` to `RegisterScreen` (`/register`), `SettingsScreen` (`/settings`), or directly to standalone `ScheduleScreen(standalone: true)` (`/offline-schedule`) for offline timetable access without authentication. Once authenticated, `_AuthGate` swaps to `MainShellScreen` (`/home`), which uses `IndexedStack` across the five primary tabs (`Home`, `Schedule`, `Notices`, `Campus`, `Profile`) and links to `/settings` from the AppBar.

![Figure 3.8: Application Navigation and Routing Diagram](diagrams/fig3_8_navigation_diagram.png)

### 3.5 Firebase Architecture

Firebase initialization is isolated in `FirebaseBootstrap.initialize()` (`lib/services/firebase_bootstrap.dart`), which invokes `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`. If runtime Firebase environment variables are absent (`--dart-define-from-file=firebase_env.json` not supplied), `DefaultFirebaseOptions` throws a controlled `StateError` that `FirebaseBootstrap` catches so the app enters **Local Preview Mode** gracefully instead of crashing. When configured for `smart-campus-mk26`, `main.dart` injects `FirebaseAuthService`, `FirestoreUserProfileService`, and `RtdbAnnouncementsService`.

### 3.6 Authentication Workflow

**Figure 3.3** traces the authentication and session restoration flow. `AuthProvider` subscribes to `AuthService.authStateChanges()` at startup; on app relaunch, Firebase Auth automatically emits the persisted user session, triggering profile subscription in Firestore and immediate transition to `MainShellScreen`.

![Figure 3.3: Authentication and Session Restoration Sequence](diagrams/fig3_3_authentication_sequence.png)

### 3.7 Firestore Data Model

Cloud Firestore stores user records in the top-level collection `users`, keyed strictly by the user's Firebase Auth `uid`. **Figure 3.4** details the registration-to-profile pipeline:

```json
// Collection: users | Document ID: <firebase_auth_uid>
{
  "name": "Demo Student",
  "email": "demo.student.check@smartcampus.edu",
  "photoUrl": "",
  "createdAt": "2026-12-07T13:04:45.418Z (Firestore Timestamp)"
}
```

![Figure 3.4: User Registration and Firestore Profile Provisioning Workflow](diagrams/fig3_4_user_registration_workflow.png)

### 3.8 Realtime Database Structure

Campus announcements live under `/announcements` in Firebase Realtime Database (`https://smart-campus-mk26-default-rtdb.firebaseio.com`), alongside an `/admins/{uid}` authorization map (**Figure 3.5**):

```json
{
  "announcements": {
    "notice_01": {
      "title": "Midterm Exam Schedule Published",
      "body": "The Fall semester midterm timetable is now available...",
      "timestamp": 1796645400000
    }
  },
  "admins": {
    "<admin_uid>": true
  }
}
```

![Figure 3.5: Live Announcements Data Flow (Firebase Realtime Database)](diagrams/fig3_5_announcement_realtime_flow.png)

### 3.9 Hive Database Design

`ScheduleService` (`lib/services/schedule_service.dart`) stores `ScheduleItem` records (`id`, `courseName`, `day`, `time`, `room`) in the Hive box `class_schedule_box` using a manual binary `ScheduleItemAdapter` (`typeId = 0`) in `lib/models/schedule_item.dart`. **Figure 3.6** illustrates how all CRUD reads and writes stay purely local to the device.

![Figure 3.6: 100% Offline Class Schedule Workflow (Hive + Airplane Mode)](diagrams/fig3_6_offline_schedule_workflow.png)

### 3.10 SharedPreferences Design

`PreferencesService` (`lib/services/preferences_service.dart`) persists the user's selected `ThemeMode` under the string key `smart_campus_theme_mode` (`'light'`, `'dark'`, `'system'`). `main.dart` awaits `preferencesService.loadThemeMode()` prior to `runApp(...)` and seeds `ThemeProvider(initialThemeMode: savedThemeMode)`, preventing any theme flash at startup.

### 3.11 REST API Architecture

**Figure 3.7** depicts `WeatherService.fetchCampusWeather()` (`lib/services/weather_service.dart`), which reads `CampusConfig.latitude` (`30.0444`), `CampusConfig.longitude` (`31.2357`), and `CampusConfig.timezone` (`'auto'`), sends an HTTPS `GET` request to `https://api.open-meteo.com/v1/forecast` with a 12-second timeout, and maps responses or network/HTTP/parse failures to `WeatherInfo` or `WeatherServiceException`.

![Figure 3.7: External REST API Workflow — Open-Meteo Weather Integration](diagrams/fig3_7_rest_api_workflow.png)

### 3.12 Data Flow

State flows unidirectionally: Services execute network or disk I/O and return typed models or domain exceptions; `ChangeNotifier` providers update internal fields and invoke `notifyListeners()`; screens observe providers via `context.watch<T>()` and trigger actions via `context.read<T>()`.

### 3.13 Security Considerations

- **Firestore Rules (`firestore.rules`):** Restrict read, create, and update on `users/{userId}` to `request.auth != null && request.auth.uid == userId`, enforcing field types and preserving `email`/`createdAt` immutability on update.
- **RTDB Rules (`database.rules.json`):** Restrict `/announcements` `.read` to authenticated users (`auth != null`) and `.write` strictly to `/admins/{uid}` or `CampusConfig.adminEmails` tokens (`admin@smartcampus.edu`, `dean.office@smartcampus.edu`), with `.validate` schema rules.
- **Secret Hygiene:** Firebase keys are excluded from tracked source files via `.gitignore` (`firebase_env.json`, `android/app/google-services.json`, `service-account*.json`) and injected at build/run time using `--dart-define-from-file=firebase_env.json`.

---

## CHAPTER 4 — TECHNOLOGIES AND TOOLS

### 4.1 Flutter (`3.47.8`)
Google's cross-platform UI toolkit compiles declarative widget trees to native ARM, x64, and Web targets from one codebase. Selected for its Material 3 support, responsive layout primitives, and single-codebase delivery across Android and Web. Limitations include larger binary footprints on desktop debug builds when linking native C++ SDKs.

### 4.2 Dart (`^3.13.7`)
Soundly null-safe, strongly typed language powering Flutter and Hive adapters. Enables compile-time checking of models, async streams, and switch expressions (`mapFirebaseAuthError`, `describeWmoCode`).

### 4.3 Firebase Authentication (`firebase_auth ^7.1.0`)
Managed authentication service supporting email/password sign-in, account creation, and local token persistence. Eliminates custom JWT/password-hashing backend maintenance while exposing standardized exception codes. Requires network connectivity for initial login/registration.

### 4.4 Cloud Firestore (`cloud_firestore ^7.2.0`)
Document-oriented NoSQL database storing per-user profiles at `users/{uid}`. Selected because document IDs map directly to Firebase Auth UIDs, supporting real-time `.snapshots()` listeners and granular per-document security rules. Storing `photoUrl` as an external URL avoids Firebase Storage billing requirements.

### 4.5 Firebase Realtime Database (`firebase_database ^13.1.0`)
Low-latency JSON tree database synchronized over WebSockets (`onValue`). Chosen specifically for campus announcements because additions, edits, and deletions push instantaneously to connected clients without manual refresh. Requires careful `.write` rules to prevent unauthorized student edits.

### 4.6 Hive (`hive ^2.2.3`, `hive_flutter ^1.1.0`)
Pure-Dart binary key-value/NoSQL database with synchronous reads and zero native C dependencies. Selected for the class schedule because it persists directly on-device (filesystem on mobile/desktop, IndexedDB on web) and remains 100% operational in airplane mode. Requires explicit `TypeAdapter` registration (`ScheduleItemAdapter`).

### 4.7 SharedPreferences (`shared_preferences ^2.5.6`)
Platform-backed lightweight key-value store (`SharedPreferences` on Android, `localStorage` on Web). Ideal for storing primitive settings like `smart_campus_theme_mode` before the first frame, though unsuitable for structured multi-record datasets like timetables.

### 4.8 HTTP Package (`http ^1.6.0`)
Official Dart composable HTTP client. Used in `WeatherService` with constructor injection of `http.Client`, allowing clean `MockClient` unit testing for HTTP 200, HTTP 500, and `SocketException` scenarios without external network dependencies in tests.

### 4.9 External REST API (Open-Meteo Forecast API)
Free, unauthenticated public weather REST API (`https://api.open-meteo.com/v1/forecast`). Selected because it requires no API key (preventing secret leakage), provides WMO weather codes, current metrics (`temperature_2m`, `apparent_temperature`, `relative_humidity_2m`, `wind_speed_10m`), and 4-day daily forecasts.

### 4.10 State Management (`provider ^6.1.5+1`)
Official Flutter wrapper over `InheritedWidget` and `ChangeNotifier`. Selected for clear separation of business logic from UI widgets, low boilerplate, and straightforward constructor injection in tests.

### 4.11 Development Tools
Visual Studio Code, Flutter CLI (`flutter analyze`, `flutter test`, `flutter build`), Firebase CLI (`15.38.1`), FlutterFire CLI (`1.5.0`), and Python 3.12 (`python-docx`, `matplotlib`, `PIL`, Microsoft Word COM) for documentation verification.

### 4.12 Git and GitHub
Distributed version control hosted at `https://github.com/mostafa-karam/Mobile-Computing-Final-Project.git`, enforcing `.gitignore` policies so no Firebase secrets or build directories enter version control.

**Table 4.1: Technology Selection Summary**

| Package / Tool | Version | Role in Smart Campus | Key Advantage |
|---|---|---|---|
| `firebase_core` | `^5.2.0` | Firebase app initialization | Unified multi-platform options API |
| `firebase_auth` | `^7.1.0` | Email/password identity & sessions | Built-in local token persistence |
| `cloud_firestore` | `^7.2.0` | `users/{uid}` profile storage | UID-scoped rules & `.snapshots()` |
| `firebase_database` | `^13.1.0` | `/announcements` live feed | Instant WebSocket `onValue` sync |
| `hive` / `hive_flutter` | `^2.2.3` / `^1.1.0` | Offline schedule database | Zero-network fast binary storage |
| `shared_preferences` | `^2.5.6` | Theme preference persistence | Simple synchronous/async key-value |
| `http` | `^1.6.0` | Open-Meteo REST client | Testable with `MockClient` |
| `provider` | `^6.1.5+1` | App-wide `ChangeNotifier` state | Clean DI & minimal boilerplate |
| `intl` | `^0.20.3` | Date/timestamp formatting | Consistent `DateFormat` output |

---

## CHAPTER 5 — IMPLEMENTATION DETAILS

### 5.1 Flutter UI and Navigation

`MainShellScreen` (`lib/screens/shell/main_shell_screen.dart`) adapts automatically at `MediaQuery.sizeOf(context).width >= 760`: mobile devices render a bottom `NavigationBar` while wider viewports render a left-hand `NavigationRail`. An `IndexedStack` preserves scroll position across all five tabs, while `AppBar` provides a single-tap Settings icon (`AppRoutes.settings`). Reusable components in `lib/widgets/` (`LoadingStateView`, `EmptyStateView`, `ErrorStateView`, `SectionHeader`, `CampusAvatar`, `WeatherCard`, `AnnouncementCard`, `ScheduleFormSheet`) guarantee uniform padding, contrast, and overflow-free text wrapping at `2.0x` font scaling.

### 5.2 Firebase Authentication

`FirebaseAuthService` (`lib/services/auth_service.dart`) wraps `FirebaseAuth.instance`, converting Firebase error codes into clear messages inside `mapFirebaseAuthError`:

```dart
static String mapFirebaseAuthError(String code) {
  return switch (code) {
    'wrong-password' => 'Incorrect password. Please double-check and try again.',
    'invalid-credential' =>
      'Invalid email or password. Please verify your credentials and try again.',
    'invalid-email' => 'The email address format is invalid.',
    'user-not-found' => 'No account was found for that email address.',
    'email-already-in-use' =>
      'This email address is already registered. Please sign in instead.',
    'weak-password' =>
      'Your password is too weak. Please choose at least 6 characters.',
    'network-request-failed' =>
      'Network connection unavailable. Check your internet and try again.',
    _ => 'Authentication failed ($code). Please try again.',
  };
}
```

When `AuthProvider.register` completes `registerWithEmailAndPassword`, it updates the user's `displayName` and immediately creates their Firestore document before notifying `_AuthGate`.

### 5.3 Firestore User Profiles

`UserProfile` (`lib/models/user_profile.dart`) enforces the four required Firestore fields via `toFirestoreMap()`: `name`, `email`, `photoUrl`, and `createdAt` (`Timestamp.fromDate(createdAt)`). Its `initials` getter extracts up to two uppercase characters from `name` (falling back to `email[0]` or `'?'`). In `ProfileScreen`, `CampusAvatar` (`lib/widgets/campus_avatar.dart`) renders `Image.network(cleanUrl)` inside `ClipOval` and falls back to the initials badge both when `cleanUrl.isEmpty` and inside `errorBuilder` whenever image loading fails.

```dart
if (cleanUrl.isEmpty) {
  return Semantics(label: 'User initials avatar $initials', child: buildFallback());
}
return ClipOval(
  child: Image.network(
    cleanUrl,
    width: size,
    height: size,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => buildFallback(),
  ),
);
```

### 5.4 Firebase Realtime Database

`RtdbAnnouncementsService` (`lib/services/announcements_service.dart`) streams `_database.ref('announcements').onValue`, converts snapshot maps into `List<Announcement>`, and sorts newest-first (`b.timestamp.compareTo(a.timestamp)`). Any addition, edit, or removal in Firebase Console or from an authorized admin account emits a new list immediately to `AnnouncementsProvider` without manual refresh. In-app publish/edit/delete controls in `AnnouncementsScreen` appear only when `AuthProvider.isAdmin` is true (`CampusConfig.adminEmails`), reinforced server-side by `database.rules.json`.

### 5.5 Hive Offline Schedule

`ScheduleService` (`lib/services/schedule_service.dart`) registers `ScheduleItemAdapter` (`typeId = 0`) and opens `class_schedule_box` during `main()` initialization. Each `addClass` call generates a collision-free ID combining `DateTime.now().microsecondsSinceEpoch` with a monotonic static counter (`_idCounter`), discovered and verified during unit testing when rapid consecutive writes occurred within the same Windows clock tick.

```dart
static int compareScheduleItems(ScheduleItem a, ScheduleItem b) {
  final dayCompare = DateTimeUtils.weekdayOrderIndex(a.day)
      .compareTo(DateTimeUtils.weekdayOrderIndex(b.day));
  if (dayCompare != 0) return dayCompare;
  final timeCompare = DateTimeUtils.parseTimeToMinutes(a.time)
      .compareTo(DateTimeUtils.parseTimeToMinutes(b.time));
  if (timeCompare != 0) return timeCompare;
  return a.courseName.toLowerCase().compareTo(b.courseName.toLowerCase());
}
```

Because Hive reads and writes binary records directly to local storage (`ScheduleItemAdapter` in `lib/models/schedule_item.dart`) with zero network calls or Firebase dependencies, the schedule operates identically in airplane mode—even directly from `LoginScreen` via `/offline-schedule`.

### 5.6 SharedPreferences

`PreferencesService` (`lib/services/preferences_service.dart`) saves `'light'`, `'dark'`, or `'system'` under `smart_campus_theme_mode`. On startup, `main.dart` awaits `loadThemeMode()` before `runApp`, and `SettingsScreen` updates `ThemeProvider.setThemeMode(mode)` via a Material 3 `RadioGroup<ThemeMode>`, applying theme changes across all screens immediately and persisting across restarts.

### 5.7 REST API Integration

`WeatherService.fetchCampusWeather()` (`lib/services/weather_service.dart`) constructs the Open-Meteo URI from `CampusConfig` constants (`latitude = 30.0444`, `longitude = 31.2357`, `timezone = 'auto'`) and performs an HTTP `GET` request with a 12-second timeout:

```dart
final response = await _client.get(
  uri,
  headers: const {'Accept': 'application/json'},
).timeout(const Duration(seconds: 12));
if (response.statusCode != 200) {
  throw WeatherServiceException(
    'Weather server returned HTTP ${response.statusCode}. Please try again.',
  );
}
final decoded = jsonDecode(response.body);
return WeatherInfo.fromOpenMeteoJson(decoded);
```

`WeatherInfo.fromOpenMeteoJson` extracts current temperature, apparent temperature, relative humidity, wind speed, precipitation, day/night flag, WMO weather code, and a 4-day `DailyForecast` array, throwing `FormatException` if expected fields are missing.

### 5.8 Error Handling

Error handling spans all layers consistently:
- **Forms:** `Validators` (`lib/utils/validators.dart`) prevents malformed emails, short passwords, mismatched confirmations, blank names, and invalid URLs before requests execute.
- **Authentication & Firestore:** `AppAuthException` and `profileError` banners display actionable feedback with retry actions (`auth.refreshProfile()`).
- **Realtime Database:** `AnnouncementsProvider` handles stream errors via `ErrorStateView` with a Retry button (`announcements.subscribe()`).
- **REST API:** `WeatherService` catches `TimeoutException`, `SocketException`, `http.ClientException`, and `FormatException`, surfacing clear connectivity messages and a Retry trigger in `WeatherCard`.

---

## CHAPTER 6 — USER INTERFACE AND APPLICATION SCREENS

All ten screenshots in **Figures 6.1–6.10** were captured directly from the rendered Smart Campus Flutter application at mobile phone resolution (`412×915` at `2.0x` pixel ratio = `824×1830` PNG) with real `Roboto` typography, Material Icons, and live Open-Meteo weather fetched during execution.

### 6.1 Login and Registration Screens

- **Figure 6.1 — Login Screen (`docs/screenshots/01_login.png`):** Presents the Smart Campus brand header, validated `University Email` and `Password` fields with password visibility toggle, primary `Sign In` button, `Create an account` navigation link, `Open Offline Class Schedule (Hive)` shortcut for airplane-mode access, and `Appearance & App Settings` link.
- **Figure 6.2 — Registration Screen (`docs/screenshots/02_register.png`):** Collects `Full Name`, `University Email`, optional `Profile Photo URL` (with helper explaining automatic initials fallback), `Password`, and `Confirm Password`, automatically provisioning `users/{uid}` in Cloud Firestore upon submission.

| ![Figure 6.1: Login Screen](screenshots/01_login.png) | ![Figure 6.2: Registration Screen](screenshots/02_register.png) |
|---|---|
| *Figure 6.1: Login Screen (`01_login.png`)* | *Figure 6.2: Registration Screen (`02_register.png`)* |

### 6.2 Home Dashboard and Offline Class Schedule

- **Figure 6.3 — Home Dashboard (`docs/screenshots/03_dashboard.png`):** Displays a university-gradient welcome card (`CampusAvatar`, full name, email, and today's class counter), a 2×2 Quick Navigation grid, live Open-Meteo Campus Weather (`18°C • Partly Cloudy`, feels-like temperature, humidity `47%`, wind speed `13.0 km/h`), today's offline Hive classes, and latest announcements.
- **Figure 6.4 — Offline Class Schedule (`docs/screenshots/04_schedule.png`):** Displays the Hive offline assurance banner, horizontal weekday filter chips with per-day counts, a `TODAY` badge on the current weekday, chronologically sorted course cards (course name, time, room), edit/delete actions, and an `Add Class` floating action button.
- **Figure 6.5 — Add / Edit Class Modal Sheet (`docs/screenshots/05_add_edit_class.png`):** Provides validated inputs for Course Name, Weekday dropdown, Class Time (with interactive `showTimePicker` button), and Room/Hall, saving directly to `class_schedule_box`.

| ![Figure 6.3: Home Dashboard](screenshots/03_dashboard.png) | ![Figure 6.4: Offline Class Schedule](screenshots/04_schedule.png) | ![Figure 6.5: Add / Edit Class Sheet](screenshots/05_add_edit_class.png) |
|---|---|---|
| *Figure 6.3: Home Dashboard (`03_dashboard.png`)* | *Figure 6.4: Offline Class Schedule (`04_schedule.png`)* | *Figure 6.5: Add / Edit Class Sheet (`05_add_edit_class.png`)* |

### 6.3 Live Announcements and Campus Weather / Information

- **Figure 6.6 — Campus Announcements (`docs/screenshots/06_announcements.png`):** Displays a live-sync RTDB banner and sorted announcement cards with `NEW` badges for notices under 24 hours old and formatted timestamps (`Today, 10:40 AM`, `Sun, Dec 6, 2026 • 9:40 AM`).
- **Figure 6.7 — Campus Information & Live Weather (`docs/screenshots/07_campus_weather.png`):** Combines the live Open-Meteo weather card, campus coordinates (`30.0444, 31.2357`), a 4-day Upcoming Campus Forecast card, campus facility operating hours (`Central University Library`, `Student Affairs & Registrar`, `IT Helpdesk`, `Health Center`), and emergency support contacts.

| ![Figure 6.6: Live Campus Announcements](screenshots/06_announcements.png) | ![Figure 6.7: Campus Info & Live Weather](screenshots/07_campus_weather.png) |
|---|---|
| *Figure 6.6: Live Announcements (`06_announcements.png`)* | *Figure 6.7: Campus Info & Live Weather (`07_campus_weather.png`)* |

### 6.4 Profile, Settings, and Dark Mode

- **Figure 6.8 — User Profile (`docs/screenshots/08_profile.png`):** Displays the large `CampusAvatar` (`MK` initials fallback), student name, email, account role/join-date chips (`Joined December 7, 2026`), and an inline `Edit Profile` form updating `name` and `photoUrl` in Firestore `users/{uid}`.
- **Figure 6.9 — Settings (`docs/screenshots/09_settings.png`):** Provides SharedPreferences-persisted theme options (`Light Mode`, `Dark Mode`, `Follow System Setting`), an Application Information diagnostic card showing `Connected (Auth, Firestore, Realtime DB)`, and a `Sign Out` action.
- **Figure 6.10 — Dark Mode Dashboard (`docs/screenshots/10_dark_mode.png`):** Demonstrates the full Dark Mode palette applied consistently across navigation chrome, cards, gradients, and text contrast.

| ![Figure 6.8: User Profile](screenshots/08_profile.png) | ![Figure 6.9: Settings](screenshots/09_settings.png) | ![Figure 6.10: Dark Mode Dashboard](screenshots/10_dark_mode.png) |
|---|---|---|
| *Figure 6.8: User Profile (`08_profile.png`)* | *Figure 6.9: Settings (`09_settings.png`)* | *Figure 6.10: Dark Mode (`10_dark_mode.png`)* |

---

## CHAPTER 7 — TESTING AND RESULTS

### 7.1 Testing Strategy

Quality assurance combined static analysis (`flutter analyze`), isolated unit tests (`test/unit/`), full-app widget tests (`test/widget/`), live Chrome Web verification (`flutter run -d web-server`), screenshot capture verification (`tool/capture_screenshots_test.dart`), and build checks across Web, Windows, and Android. Only actually executed tests are reported below.

### 7.2 Unit Testing
Twenty unit tests under `test/unit/` verify form `Validators`, `FirebaseAuthException` error mapping, JSON/Map model round-trips (`UserProfile`, `Announcement`, `ScheduleItem`, `WeatherInfo`), Hive schedule persistence, SharedPreferences theme storage, and Open-Meteo REST parsing.

### 7.3 Widget Testing
Five widget tests under `test/widget/smart_campus_widget_test.dart` verify `CampusAvatar` empty and broken URL initials fallbacks, Login/Register/Offline Schedule routing, offline schedule CRUD dialogs, Profile editing, Dark Mode switching, and `2.0x` text scaling without `RenderFlex` overflow exceptions.

### 7.4 Integration Testing
End-to-end browser verification ran against `flutter run -d web-server` connected to live Firebase project `smart-campus-mk26` using runtime credentials from `firebase_env.json`, completing with zero browser console errors and verified network synchronization.

### 7.5 Authentication Testing
`FirebaseAuthService.mapFirebaseAuthError` passed unit checks for six `FirebaseAuthException` codes (`wrong-password`, `invalid-credential`, `invalid-email`, `email-already-in-use`, `weak-password`, `network-request-failed`). Live Web registration succeeded for `demo.student.check@smartcampus.edu` (`UID: esBO42xn7hUzIZIN3mIE6ePivR52`).

### 7.6 Firestore Testing
`UserProfile` serialization, defaults, empty/whitespace `photoUrl` fallback, and live Firestore profile creation at `users/esBO42xn7hUzIZIN3mIE6ePivR52` on database `(default)` (`eur3`) were verified cleanly alongside deployed `firestore.rules`.

### 7.7 Realtime Database Testing
`Announcement` parsing passed unit tests, `database.rules.json` deployed cleanly to `smart-campus-mk26-default-rtdb`, and seeded announcements (`notice_01`..`notice_03`) loaded live on the Announcements screen and Dashboard without manual refresh.

### 7.8 Hive Persistence Testing
`ScheduleService` CRUD tests opened a real Hive box on disk, inserted 3 courses, closed and reopened the box, edited and deleted items, and reopened again. This suite caught a millisecond ID collision bug during rapid back-to-back writes, resolved by adding a monotonic `_idCounter`.

### 7.9 Offline Testing (Airplane Mode)
Simulated airplane-mode execution installed a global `HttpOverrides` rejecting all outbound network connections with `SocketException` while `ScheduleService` performed add, edit, close/reopen, and delete operations cleanly. Physical Android hardware airplane-mode testing has not been executed on this workstation (missing Android SDK) and is recorded honestly as **Not Tested (TC-11)**.

### 7.10 SharedPreferences Testing
`PreferencesService` unit tests confirmed saving and reloading `ThemeMode.light`, `ThemeMode.dark`, and `ThemeMode.system` under key `smart_campus_theme_mode`, and the Settings widget test verified switching to Dark Mode updates UI brightness immediately.

### 7.11 REST API Testing
`MockClient` tests validated HTTP 200 Open-Meteo JSON parsing (current temperature + 4-day forecast), HTTP 500 error mapping, `SocketException` failure handling, and `WeatherProvider` retry recovery. Live Open-Meteo connectivity also returned `18°C` Partly Cloudy on Dashboard and Campus Info.

### 7.12 Error Handling Testing
Invalid emails, mismatched passwords, invalid photo URLs, corrupted/incomplete weather JSON (`FormatException`), failed HTTP image avatars (`CampusAvatar` fallback), and network outage states (`ErrorStateView` + `Retry` button) all passed automated verification.

**Table 7.1: Automated Unit, Widget, and Live Integration Test Results**

| Test ID | Category & Description | Preconditions | Test Steps | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|---|
| **TC-01** | Auth Validators & Error Code Mapping (`validators_and_auth_errors_test.dart`) | None | Execute 7 unit tests validating email, password length, confirm password, name, optional URL, and `mapFirebaseAuthError` codes. | All invalid inputs rejected; all Firebase error codes map to friendly messages. | All 7 tests passed (`flutter test`). | **Passed** |
| **TC-02** | Model Serialization (`models_serialization_test.dart`) | None | Execute 7 unit tests for `UserProfile` Firestore map + initials, `Announcement` ms/s timestamps, `ScheduleItem` round-trip, and `WeatherInfo` JSON + `FormatException`. | Exact round-trip serialization and exception on malformed weather JSON. | All 7 tests passed (`flutter test`). | **Passed** |
| **TC-03** | Hive Persistence & Reopen (`hive_schedule_and_prefs_test.dart`) | Temp directory | Add 3 unsorted classes, verify weekday/time sort, close Hive box, reopen box, edit a class, delete a class, close and reopen again. | All CRUD changes persist across box restarts and sort chronologically. | Passed; caught and fixed millisecond ID collision via `_idCounter`. | **Passed** |
| **TC-04** | Offline / Simulated Airplane Mode (`hive_schedule_and_prefs_test.dart`) | `HttpOverrides` throwing `SocketException` on any network attempt | Run full `ScheduleService` add, edit, box close/reopen, and delete inside `HttpOverrides.runZoned`. | 100% CRUD and persistence succeed with all outbound HTTP blocked. | Passed (`operates 100% offline when all network HTTP connections are blocked`). | **Passed** |
| **TC-05** | SharedPreferences Theme Persistence (`hive_schedule_and_prefs_test.dart`) | `SharedPreferences.setMockInitialValues({})` | Save and reload `ThemeMode.dark`, `ThemeMode.system`, and default `ThemeMode.light`. | Saved mode restored accurately. | Passed (`flutter test`). | **Passed** |
| **TC-06** | Open-Meteo HTTP Client & Retry (`weather_service_test.dart`) | `MockClient` | Test HTTP 200 JSON parse, HTTP 500 error, `SocketException`, and `WeatherProvider` error-to-success retry flow. | HTTP 200 parses; 500/`SocketException` raise `WeatherServiceException`; retry recovers. | All 4 tests passed (`flutter test`). | **Passed** |
| **TC-07** | `CampusAvatar` Fallbacks (`smart_campus_widget_test.dart`) | Widget test harness | Render `CampusAvatar` with empty `photoUrl` and with failing URL `https://invalid.example.invalid/broken-avatar.png`. | Initials `'MK'` rendered in both empty and failed-image cases. | Both widget tests passed (`flutter test`). | **Passed** |
| **TC-08** | Navigation, Preview CRUD, Profile & Dark Mode (`smart_campus_widget_test.dart`) | Mobile viewport `412×915` | Validate empty Sign In, navigate to Register and Offline Schedule; enter Preview Mode, add/edit/delete class, check Notices & Campus Info, edit Profile name, toggle Dark Mode. | All screens navigate, CRUD updates UI, `ThemeMode.dark` persists in `SharedPreferences`. | Passed (`flutter test`). | **Passed** |
| **TC-09** | Accessibility `2.0x` Font Scaling (`smart_campus_widget_test.dart`) | `412×915` with `textScaleFactorTestValue = 2.0` | Pump Login and Dashboard under `2.0x` text scale. | Zero `RenderFlex` overflow or layout exceptions (`takeException() == null`). | Passed (`flutter test`). | **Passed** |
| **TC-10** | Live End-to-End Web Verification (`smart-campus-mk26`) | `flutter run -d web-server --web-port=8099` with `smart-campus-mk26` | Open in headless browser, register `demo.student.check@smartcampus.edu`, inspect Dashboard, verify Firestore document and RTDB notice stream. | Zero console errors; `users/{uid}` created; live `18°C` weather & RTDB `Midterm Exam Schedule Published` rendered. | Verified live; Firestore doc `users/esBO42xn7hUzIZIN3mIE6ePivR52` confirmed via MCP. | **Passed** |
| **TC-11** | Physical Device Airplane-Mode Demo | Android phone/emulator with APK | Install APK, create classes online, toggle Airplane Mode, restart device/app, test CRUD. | Schedule works offline after physical OS reboot/airplane toggle. | Not executed on physical Android hardware due to missing Android SDK on host. | **Not Tested (Hardware)** |

### 7.13 Build and Static Analysis Results

**Table 7.2: Build and Static Analysis Execution Summary**

| Check | Command Executed | Outcome | Exact Output Summary |
|---|---|---|---|
| Static Analysis | `flutter analyze` | **Passed** | `No issues found!` |
| Full Automated Suite | `flutter test -r expanded` | **Passed (25/25)** | 20 unit tests + 5 widget tests passed; 0 failed, 0 skipped |
| Screenshot Capture Driver | `flutter test tool/capture_screenshots_test.dart -r expanded` | **Passed (1/1)** | Captured all 10 live screenshots with live Open-Meteo weather |
| Web Release Build | `flutter build web --release --dart-define-from-file=firebase_env.json` | **Passed** | `√ Built build\web` |
| Android Debug APK | `flutter build apk --debug` | **Blocked by Host** | `No Android SDK found. Try setting the ANDROID_HOME environment variable.` |

---

## CHAPTER 8 — SECURITY, LIMITATIONS AND FUTURE IMPROVEMENTS

### 8.1 Authentication Security
Firebase Authentication manages password hashing, credential verification, and refresh tokens. Client-side validation (`Validators`) prevents malformed submissions, while `FirebaseAuthService` catches `FirebaseAuthException` without exposing raw stack traces in the UI.

### 8.2 Database Access Control
- **Firestore (`firestore.rules`):** Enforces `request.auth != null && request.auth.uid == userId` for reads, creates, and updates, requires `name` (`size >= 2`), `email`, `photoUrl`, and `createdAt` (`timestamp`), forbids email/createdAt mutation on update, and denies document deletion (`allow delete: if false`) and all other collections.
- **Realtime Database (`database.rules.json`):** Permits `.read` for authenticated users (`auth != null`) and restricts `.write` strictly to `/admins/{uid} === true` or `auth.token.email` matching `admin@smartcampus.edu` / `dean.office@smartcampus.edu`, plus field validation (`title`, `body`, `timestamp`).

### 8.3 Input Validation
All forms (`LoginScreen`, `RegisterScreen`, `ProfileScreen`, `ScheduleFormSheet`, and admin announcement dialogs) enforce non-empty checks, regex email validation, 6-character minimum passwords, password confirmation matching, and `http`/`https` scheme validation for optional `photoUrl` entries.

### 8.4 Sensitive Configuration Management
In earlier project revisions, Firebase Web/Android `DefaultFirebaseOptions` values were briefly placed in `lib/firebase_options.dart`. To satisfy strict repository credential hygiene, those values were moved into a gitignored `firebase_env.json` file (with `firebase_env.example.json` as a clean template) and `lib/firebase_options.dart` was refactored to read `const String.fromEnvironment(...)`. Similarly, `android/app/google-services.json`, keystores, and service-account files are excluded via `.gitignore`.

### 8.5 Current Limitations
1. **Android SDK Unavailable on Build Workstation:** `flutter build apk --debug` could not complete on the current Windows host because Android Studio / Android SDK is not installed (`No Android SDK found`).
2. **Physical Airplane-Mode Demonstration Pending:** Offline schedule behavior was rigorously verified using disk-backed Hive reopen tests and `HttpOverrides` network blocking, but physical Android airplane-mode verification must be performed on an Android device/emulator during demonstration.
3. **Hardcoded Admin Allowlist in Rules:** `database.rules.json` currently references two admin emails alongside `/admins/{uid}`; scaling to larger staff teams should rely solely on `/admins/{uid}` or Firebase Custom Claims.

### 8.6 Future Enhancements
*(The following items represent planned future work and are NOT implemented in the current release:)*
- Push notifications via Firebase Cloud Messaging (FCM) when urgent announcements are published.
- Campus event RSVP and room-booking workflows.
- Automated semester timetable import from university ERP / `.ics` calendar feeds.
- Multi-language localization (`English` / `Arabic` persisted alongside `ThemeMode` in `SharedPreferences`).
- Interactive campus building map integration.

---

## CHAPTER 9 — CONCLUSION

The **Smart Campus App** successfully fulfills all six mandatory requirements of the Mobile Computing Final Project specification. Through a clean, provider-based Flutter Material 3 architecture, the application delivers eight accessible screens integrating **Firebase Authentication**, **Cloud Firestore** (`users/{uid}`), **Firebase Realtime Database** (`/announcements`), **Hive** offline timetable CRUD, **SharedPreferences** theme persistence, and live **Open-Meteo** weather data via `package:http`. Automated verification achieved **0** `flutter analyze` issues, **25/25** passing unit and widget tests (including simulated airplane-mode zero-network Hive persistence), successful Web release compilation, and live end-to-end verification against Firebase project `smart-campus-mk26`. Remaining host-dependent steps—running `flutter build apk --debug` and executing the physical device airplane-mode walkthrough—are fully documented for effortless completion during the final course demonstration.

---

## REFERENCES

[1] Google LLC, "Flutter documentation," *Flutter.dev*. Available: https://docs.flutter.dev/  
[2] Google LLC, "Dart language documentation," *Dart.dev*. Available: https://dart.dev/guides  
[3] Google LLC, "Firebase Authentication documentation," *Firebase*. Available: https://firebase.google.com/docs/auth  
[4] Google LLC, "Cloud Firestore documentation," *Firebase*. Available: https://firebase.google.com/docs/firestore  
[5] Google LLC, "Firebase Realtime Database documentation," *Firebase*. Available: https://firebase.google.com/docs/database  
[6] Invertase, "FlutterFire overview & CLI documentation," *Firebase Flutter*. Available: https://firebase.flutter.dev/  
[7] S. Leier, "Hive — Lightweight and blazing fast key-value database written in pure Dart," *pub.dev*. Available: https://pub.dev/packages/hive  
[8] Flutter Team, "shared_preferences package," *pub.dev*. Available: https://pub.dev/packages/shared_preferences  
[9] Dart Team, "http — A composable, Future-based library for making HTTP requests," *pub.dev*. Available: https://pub.dev/packages/http  
[10] R. Rousselet, "provider — A wrapper around InheritedWidget," *pub.dev*. Available: https://pub.dev/packages/provider  
[11] Open-Meteo, "Open-Meteo Weather Forecast API Documentation," *Open-Meteo.com*. Available: https://open-meteo.com/en/docs  

---

## APPENDICES

### Appendix A — Project Directory Structure

```text
Mobile-Computing-Final-Project/
├── .firebaserc
├── .gitignore
├── PROJECT_STATUS.md
├── README.md
├── analysis_options.yaml
├── database.rules.json
├── firebase.json
├── firebase_env.example.json
├── firestore.indexes.json
├── firestore.rules
├── pubspec.yaml
├── docs/
│   ├── DEMONSTRATION_GUIDE.md
│   ├── FIREBASE_SETUP.md
│   ├── REPORT_VERIFICATION.md
│   ├── Smart_Campus_Final_Project_Report.docx
│   ├── Smart_Campus_Final_Project_Report.md
│   ├── Smart_Campus_Final_Project_Report.pdf
│   ├── diagrams/ (8 architecture & workflow PNGs)
│   └── screenshots/ (10 live application PNGs)
├── lib/
│   ├── firebase_options.dart
│   ├── main.dart
│   ├── app/{app.dart, router.dart, theme/app_theme.dart}
│   ├── config/campus_config.dart
│   ├── models/{announcement.dart, schedule_item.dart, user_profile.dart, weather_info.dart}
│   ├── providers/{announcements_provider.dart, auth_provider.dart, schedule_provider.dart, theme_provider.dart, weather_provider.dart}
│   ├── screens/{announcements/, auth/, campus_info/, dashboard/, profile/, schedule/, settings/, shell/}
│   ├── services/{announcements_service.dart, auth_service.dart, firebase_bootstrap.dart, preferences_service.dart, schedule_service.dart, user_profile_service.dart, weather_service.dart}
│   ├── utils/{date_time_utils.dart, validators.dart}
│   └── widgets/{announcement_card.dart, campus_avatar.dart, schedule_form_sheet.dart, section_header.dart, state_views.dart, weather_card.dart}
├── test/
│   ├── unit/{hive_schedule_and_prefs_test.dart, models_serialization_test.dart, validators_and_auth_errors_test.dart, weather_service_test.dart}
│   └── widget/smart_campus_widget_test.dart
└── tool/
    └── capture_screenshots_test.dart
```

### Appendix B — Database Structures
- **Cloud Firestore (`users/{uid}`):** `{ "name": String, "email": String, "photoUrl": String, "createdAt": Timestamp }`
- **Firebase Realtime Database (`/announcements/{id}`):** `{ "title": String, "body": String, "timestamp": Number (epoch ms) }`
- **Hive (`class_schedule_box`):** Binary `ScheduleItem` (`typeId: 0`): `{ id, courseName, day, time, room }`
- **SharedPreferences:** Key `smart_campus_theme_mode` (`"light"` | `"dark"` | `"system"`).

### Appendix C — Important Code Excerpts
Key verified modules include `FirebaseBootstrap.initialize()` (`lib/services/firebase_bootstrap.dart`), `ScheduleItemAdapter` (`lib/models/schedule_item.dart`), `WeatherService.fetchCampusWeather()` (`lib/services/weather_service.dart`), and `CampusAvatar` (`lib/widgets/campus_avatar.dart`).

### Appendix D — Firebase Configuration Guide
Full setup instructions, security rules deployment, and live Firebase Console announcement management steps are documented in `docs/FIREBASE_SETUP.md`.

### Appendix E — Test Results
All 25 automated tests in `test/unit/` (20) and `test/widget/` (5) pass cleanly (`flutter test -r expanded`), alongside zero analyzer warnings (`flutter analyze`) and passing Web release compilation (`flutter build web --release --dart-define-from-file=firebase_env.json`).

### Appendix F — Additional Application Screenshots
All 10 captured screens (`01_login.png` through `10_dark_mode.png`) are stored at `824×1830` PNG resolution under `docs/screenshots/`.

### Appendix G — Demonstration Instructions
Step-by-step live and airplane-mode evaluation instructions are maintained in `docs/DEMONSTRATION_GUIDE.md`.
