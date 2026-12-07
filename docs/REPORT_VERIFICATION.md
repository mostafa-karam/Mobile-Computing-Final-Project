# Smart Campus App — Report & Repository Verification Record

This file records the verified evidence inventory supporting `docs/Smart_Campus_Final_Project_Report.docx`, `docs/Smart_Campus_Final_Project_Report.pdf`, and `docs/Smart_Campus_Final_Project_Report.md`.

## 1. Report Deliverables & Layout Inspection

| Artifact | Path | Verified Properties |
|---|---|---|
| Word Report | `docs/Smart_Campus_Final_Project_Report.docx` | A4 academic layout, automatic Word Table of Contents updated via Microsoft Word COM, dynamic `Page X of Y` footer, 8 technical diagrams + 10 app screenshots embedded |
| Exported PDF | `docs/Smart_Campus_Final_Project_Report.pdf` | 38 pages exported via Microsoft Word COM (`wdFormatPDF`); all 38 pages visually inspected: zero blank pages, intact image+caption pairing, clean table widths, complete Chapter 1–9, References `[1]`–`[11]`, and Appendices A–G |
| Markdown Source | `docs/Smart_Campus_Final_Project_Report.md` | Synchronized editable source covering Preliminary pages, Abstract, Chapters 1–9, References, and Appendices A–G |
| Technical Diagrams | `docs/diagrams/` | 8 high-DPI PNGs (`fig3_1` through `fig3_8`), visually inspected after generation |
| Live Screenshots | `docs/screenshots/` | 10 PNGs (`01_login.png` through `10_dark_mode.png`) captured at `824x1830` via `tool/capture_screenshots_test.dart` |

## 2. Placeholders Retained Intentionally

Per academic integrity requirements, unknown institutional and personal submission metadata were never fabricated and remain explicitly marked as placeholders in the report cover and preliminary tables:
- `[University Name — Placeholder]`
- `[Faculty / Department Name — Placeholder]`
- `[Course Code — Placeholder]`
- `[Instructor / Supervisor Name — Placeholder]`
- `[Student Name(s) & ID(s) — Placeholder]`
- `[Submission Date — Placeholder]`
- `[Signatures — Placeholder]`

## 3. Verified Implementation & Firebase Evidence

- **Firebase Project:** `smart-campus-mk26`
  - **Authentication:** Email/Password enabled; live Web test verified registration (`demo.student.check@smartcampus.edu`, `UID: esBO42xn7hUzIZIN3mIE6ePivR52`).
  - **Cloud Firestore:** Database `(default)` (`eur3`) with `firestore.rules` and `firestore.indexes.json` deployed; live registration verified creation of `users/esBO42xn7hUzIZIN3mIE6ePivR52`.
  - **Firebase Realtime Database:** `smart-campus-mk26-default-rtdb` (`https://smart-campus-mk26-default-rtdb.firebaseio.com`, `us-central1`, `ACTIVE`) with `database.rules.json` deployed and 3 seeded announcements (`notice_01`, `notice_02`, `notice_03`).
- **Offline Storage:** Hive `class_schedule_box` (`ScheduleItemAdapter`, `typeId: 0`) verified with real disk reopen tests and blocked-network `HttpOverrides` (`SocketException`) tests; `SharedPreferences` key `smart_campus_theme_mode` verified across Light/Dark/System themes.
- **External REST API:** Open-Meteo `GET https://api.open-meteo.com/v1/forecast` (`package:http`, 12s timeout) verified via `MockClient` tests (HTTP 200, HTTP 500, `SocketException`, `WeatherProvider` retry) and live fetch (`18°C • Partly Cloudy`).
- **Secret Hygiene:** Firebase options are loaded dynamically in `lib/firebase_options.dart` via `const String.fromEnvironment(...)` supplied by gitignored `firebase_env.json` (`--dart-define-from-file=firebase_env.json`), with `firebase_env.example.json` tracked as a clean template and `android/app/google-services.json` excluded via `.gitignore`.

## 4. Command Verification Summary & Honest Limitations

- `flutter analyze`: Passed (`No issues found!`).
- `flutter test -r expanded`: Passed (`25/25` — 20 unit tests + 5 widget tests, 0 failed, 0 skipped).
- `flutter build web --release --dart-define-from-file=firebase_env.json`: Passed (`√ Built build\web`).
- `flutter build apk --debug`: Blocked on current Windows workstation because Android SDK (`ANDROID_HOME`) is not installed.
- **Physical Android Hardware Airplane-Mode Test (`TC-11`):** Marked **Not Tested** on this host due to the missing Android SDK / physical device build step; full offline persistence was verified instead via real disk-backed Hive box reopen tests and `HttpOverrides` blocked-network unit tests.
