# Firebase Setup Guide — Smart Campus App

This guide explains step by step how to connect the Smart Campus Flutter application to your own Firebase project (Authentication, Cloud Firestore, and Firebase Realtime Database) without storing any private credentials in Git.

---

## 1. Prerequisites

1. A Google account with access to [Firebase Console](https://console.firebase.google.com/).
2. Node.js / npm installed, then install Firebase CLI and FlutterFire CLI:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
3. Ensure `%LOCALAPPDATA%\Pub\Cache\bin` (Windows) or `~/.pub-cache/bin` (macOS/Linux) is in your `PATH`.

---

## 2. Create the Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/) and click **Add project**.
2. Name the project (e.g., `smart-campus-app`) and complete project creation.
3. Click **Continue** to open the project dashboard.

---

## 3. Enable Required Firebase Services

### 3.1 Firebase Authentication (Email/Password)
1. In the left sidebar, go to **Build → Authentication → Get started**.
2. Open the **Sign-in method** tab.
3. Select **Email/Password**, toggle **Enable**, and click **Save**.

### 3.2 Cloud Firestore (`users` collection)
1. In the left sidebar, go to **Build → Firestore Database → Create database**.
2. Choose **Start in production mode** (we will apply the provided `firestore.rules` file).
3. Select the closest Cloud Firestore region and click **Enable**.
4. Required schema created automatically on student registration:
   - Collection: `users`
   - Document ID: `<firebase_auth_uid>`
   - Fields:
     ```json
     {
       "name": "Mostafa Karam",
       "email": "mostafa@university.edu",
       "photoUrl": "https://example.com/avatar.jpg",
       "createdAt": "<Firestore Timestamp>"
     }
     ```
   - **Important:** Profile images are stored as external URLs in `photoUrl` (Firebase Storage is intentionally NOT used).

5. Open **Firestore Database → Rules**, paste the contents of [`firestore.rules`](../firestore.rules), and click **Publish**:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read: if request.auth != null && request.auth.uid == userId;

         allow create: if request.auth != null
           && request.auth.uid == userId
           && request.resource.data.keys().hasAll(['name', 'email', 'photoUrl', 'createdAt'])
           && request.resource.data.name is string
           && request.resource.data.name.size() >= 2
           && request.resource.data.email is string
           && request.resource.data.photoUrl is string
           && request.resource.data.createdAt is timestamp;

         allow update: if request.auth != null
           && request.auth.uid == userId
           && request.resource.data.name is string
           && request.resource.data.name.size() >= 2
           && request.resource.data.photoUrl is string
           && request.resource.data.email == resource.data.email
           && request.resource.data.createdAt == resource.data.createdAt;

         allow delete: if false;
       }

       match /{document=**} {
         allow read, write: if false;
       }
     }
   }
   ```

### 3.3 Firebase Realtime Database (`announcements`)
1. In the left sidebar, go to **Build → Realtime Database → Create Database**.
2. Select a region and start in **locked mode**.
3. Required JSON structure at root `/announcements`:
   ```json
   {
     "announcements": {
       "-O1NoticeExample01": {
         "title": "Midterm Exam Schedule Published",
         "body": "The Fall semester midterm timetable is now available.",
         "timestamp": 1796630400000
       },
       "-O1NoticeExample02": {
         "title": "Library Extended Hours",
         "body": "Central Library floors 2 and 3 are open until 10:00 PM.",
         "timestamp": 1796544000000
       }
     },
     "admins": {
       "<admin_user_uid>": true
     }
   }
   ```
4. Open **Realtime Database → Rules**, paste [`database.rules.json`](../database.rules.json), and click **Publish**:
   ```json
   {
     "rules": {
       "announcements": {
         ".read": "auth != null",
         ".write": "auth != null && (root.child('admins').child(auth.uid).val() === true || auth.token.email === 'admin@smartcampus.edu' || auth.token.email === 'dean.office@smartcampus.edu')",
         "$announcementId": {
           ".validate": "newData.hasChildren(['title', 'body', 'timestamp']) && newData.child('title').isString() && newData.child('title').val().length > 0 && newData.child('body').isString() && newData.child('body').val().length > 0 && newData.child('timestamp').isNumber()"
         }
       },
       "admins": {
         "$uid": {
           ".read": "auth != null && auth.uid === $uid",
           ".write": false
         }
       }
     }
   }
   ```

---

## 4. Link Your Flutter App (Zero Keys in Git)

By default, [`lib/firebase_options.dart`](../lib/firebase_options.dart) reads Firebase values via `--dart-define-from-file` so **zero API keys or app IDs are stored in version control**:

1. Copy [`firebase_env.example.json`](../firebase_env.example.json) to `firebase_env.json` (which is gitignored) and fill in your Firebase Web & Android app configuration.
2. Run the app locally with:
   ```bash
   flutter run -d chrome --dart-define-from-file=firebase_env.json
   ```
   *(Or press **F5** in VS Code using the pre-configured `.vscode/launch.json`.)*
3. On Android, place `google-services.json` in `android/app/google-services.json` (also gitignored; pre-wired in `android/app/build.gradle.kts` when present).

Alternatively, you may overwrite `lib/firebase_options.dart` locally with:

```bash
firebase login
flutterfire configure
```

> **Zero manual Dart edits needed:** `FirebaseBootstrap.initialize()` in `lib/services/firebase_bootstrap.dart` automatically detects `DefaultFirebaseOptions.currentPlatform` whenever either `--dart-define-from-file=firebase_env.json` is passed or `flutterfire configure` is run.

---

## 5. Managing Announcements from Firebase Console (Live Demo Method)

During the project discussion, you can demonstrate real-time updates directly from the Firebase Console:

1. Open **Firebase Console → Realtime Database → Data** while the Smart Campus app is open on the **Notices** tab.
2. **Add an Announcement**:
   - Hover over `announcements` and click **`+`**.
   - Key: e.g. `notice_live_demo` (or any unique key).
   - Add three child fields:
     - `title` (String): `"Live Demo Announcement"`
     - `body` (String): `"This notice appeared automatically via RTDB onValue stream."`
     - `timestamp` (Number): current epoch milliseconds (e.g. `1796640000000`).
   - Click **Add** → the app updates immediately without refreshing.
3. **Edit an Announcement**:
   - Click on an existing announcement's `title` or `body` value in the Firebase Console, edit the text, and press **Enter** → the card updates instantly in the app.
4. **Delete an Announcement**:
   - Hover over an announcement node and click the **trash (delete)** icon → the card disappears immediately from the app.

---

## 6. Security Notes

- `android/app/google-services.json`, `GoogleService-Info.plist`, service account JSONs, and `.env` are excluded in `.gitignore`.
- Never commit private keys or Admin SDK credentials to a public GitHub repository.
- Only accounts listed in `CampusConfig.adminEmails` / `/admins/{uid}` have write access to `/announcements`.
