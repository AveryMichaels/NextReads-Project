# NextReads

An all-in-one app for book lovers to track, review, and find their next read.
Search millions of titles through the Open Library API, keep track of what you've read, are reading, and want to read, and take the **NextReads Matchmaker** quiz when you can't decide what to pick up next.

**Team D:** Avery Michaels (home dashboard, book search, shelves) · Kalie Devine (login/registration, quiz, book info page)

---

## Required tools

| Tool | Version |
|---|---|
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | Stable channel, with **Dart 3.13.2 or newer** |
| [Android Studio](https://developer.android.com/studio) | Latest |
| VS Code or Android Studio | Any |

## Libraries

These are listed in `pubspec.yaml` and installed automatically by `flutter pub get`.

| Package | Purpose |
|---|---|
| `firebase_core` | Connects the app to Firebase |
| `firebase_auth` | User registration, sign-in, and password reset |
| `cloud_firestore` | Stores each user's library, progress, and reviews |
| `http` | Calls the Open Library API |
| `cupertino_icons` | iOS-style icons |
| `flutter_lints` (dev) | Code style checks |

---

## Steps to run the app

1. Clone the repository or unzip the project, then open a terminal in the project folder:
   ```bash
   cd next_reads_project
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Open an Android emulator from Android Studio
   ```bash
   flutter devices
   ```

4. Run the app:
   ```bash
   flutter run
   ```
   If more than one device is connected, pick one with `flutter run -d <device-id>`.

5. **Create an account.** On the login screen, tap **Sign Up**, enter your name, email, and a password (at least 6 characters), and then you will be logged in and land on the home dashboard.

---

## Setup: Firebase, APIs, and keys

**No extra setup is needed.** The project is already connected to the Firebase project `mobile-apps-project-658d0` through these included files:

- `lib/firebase_options.dart`: Firebase settings for Android, iOS, macOS, web, and Windows
- `android/app/google-services.json`: Android Firebase configuration
- `firebase.json`: FlutterFire CLI configuration

### Open Library API

**No API key or account is required.** The app calls Open Library's free public endpoints:

| Endpoint | Used for |
|---|---|
| `https://openlibrary.org/search.json` | Book search |
| `https://openlibrary.org/works/{id}.json` | Book descriptions and subjects |
| `https://covers.openlibrary.org/b/id/{id}-{S/M/L}.jpg` | Cover images |

Documentation: https://openlibrary.org/developers/api