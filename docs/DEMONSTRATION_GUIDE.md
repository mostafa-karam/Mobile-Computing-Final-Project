# Demonstration Guide — Smart Campus App

Follow this step-by-step sequence during the university project discussion to showcase all six mandatory assignment components clearly and reliably.

---

## Pre-Demonstration Checklist

1. Ensure the device/emulator is connected to Wi-Fi before starting (we will toggle Airplane Mode during Component 5).
2. Have Firebase Console open on **Realtime Database → Data** and **Firestore Database → Data** in a browser tab.
3. Verify the Smart Campus app is installed and launched.

---

## Step-by-Step Presentation Sequence

### 1. Authentication & Persistent Session (Component 2)
1. Start on the **Login** screen.
2. Demonstrate form validation by tapping **Sign In** with empty fields or an invalid email format.
3. Navigate to **Create an account** (**Registration** screen).
4. Register a new student account (e.g., Full Name, University Email, optional Photo URL, Password, Confirm Password).
5. Show that registration navigates directly to the **Home Dashboard**.
6. Close the app completely and reopen it → demonstrate **persistent authentication** (the student remains signed in).

### 2. Cloud Firestore User Profile (Component 3)
1. Open the **Profile** tab in the bottom navigation bar.
2. Show the user's `name`, `email`, `Joined` date (`createdAt`), and avatar.
3. In Firebase Console → **Firestore Database**, open the `users` collection and point out that the document ID equals the user's Firebase Auth `uid`, containing `name`, `email`, `photoUrl`, and `createdAt`.
4. Edit the user's **Full Name** and **Photo URL** in the Profile screen and tap **Save Profile Changes**.
5. Clear the Photo URL (or enter an unreachable image URL) to demonstrate the automatic **initials fallback** (and error fallback when an image fails to load).

### 3. Live Campus Announcements via Realtime Database (Component 4)
1. Open the **Notices** tab.
2. Keep the phone/emulator visible next to Firebase Console → **Realtime Database → Data → announcements**.
3. **Add** a new announcement node in Firebase Console (`title`, `body`, `timestamp`) → show it appears instantly in the app without pulling to refresh.
4. **Edit** the `body` or `title` in Firebase Console → show it updates live.
5. **Delete** that node in Firebase Console → show it is removed immediately.
6. Point out that student accounts have read-only access while only authorized admins (`CampusConfig.adminEmails` / RTDB rules) can publish/edit/delete notices.

### 4. External REST API — Live Campus Weather (Component 6)
1. Open the **Campus** tab (or view the weather card on the **Home** Dashboard).
2. Show the live temperature, condition, feels-like temperature, humidity, wind speed, and multi-day forecast fetched from **Open-Meteo** using `package:http`.
3. Tap **Refresh** to demonstrate the loading indicator and updated timestamp.
4. Show `lib/config/campus_config.dart` to highlight how campus coordinates can be changed without touching application logic.

### 5. Offline Class Schedule & Airplane Mode Test (Component 5 — Critical)
1. **While Online**:
   - Open the **Schedule** tab.
   - Tap **Add Class** and create 2–3 classes (Course Name, Day, Time, Room).
2. **Close and Reopen App**:
   - Force-close the app and reopen it to verify the classes are persisted in Hive.
3. **Enable Airplane Mode** (turn off Wi-Fi and Mobile Data):
   - Open the **Schedule** tab (or even tap **Open Offline Class Schedule (Hive)** from Login if signed out).
   - Verify all previously stored classes display immediately with zero network dependency.
   - **Add** another class while offline.
   - **Edit** an existing class (e.g., change its room or time) while offline.
   - **Delete** one class while offline.
   - Force-close and reopen the app **while still in Airplane Mode** → confirm the updated schedule remains intact.
4. Also open the **Campus** tab while in Airplane Mode and tap **Retry** on Weather to show the clear network error message and retry button!

### 6. SharedPreferences Theme Persistence & Accessibility (Components 1 & 5)
1. Tap the **Settings** gear icon in the top AppBar.
2. Switch **Appearance & Theme** from **Light Mode** to **Dark Mode**.
3. Navigate across Home, Schedule, Notices, Campus, and Profile to show the consistent Dark Mode Material 3 styling.
4. Close and reopen the app → verify **Dark Mode** is restored automatically from `SharedPreferences`.
5. Increase device font scale in Android/OS accessibility settings to show layouts remain readable with zero text clipping or overflow.
6. Finally, open **Settings → Sign Out** to demonstrate clean logout.
