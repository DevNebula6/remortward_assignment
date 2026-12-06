# Feedback Collector

An Android app built with Flutter for collecting bug reports from people on the device owner's phone. The owner signs in with Google and hands the phone to someone. That person fills in a short three-step report: who they are, what went wrong, and screenshots or videos. Reports are stored on the device. The owner can export them all to a CSV file after confirming with a fingerprint or the device lock.

<p>
  <img src="screenshots/01_login_light.png" width="200" alt="Login">
  <img src="screenshots/03_user_details_light.png" width="200" alt="User details">
  <img src="screenshots/07_bug_description_light.png" width="200" alt="Bug description">
  <img src="screenshots/11_media_light.png" width="200" alt="Media collection">
  <img src="screenshots/13_thank_you_light.png" width="200" alt="Thank you">
</p>

## Screenshots

The UI looks like a carbon-copy report pad. Each step is a paper sheet on a grey desk, and form fields are ruled boxes. Dark blue "ink" marks only what the person types and the one main button on each screen. Steps slide sideways. Submitting tears the sheet off to reveal a pink "reporter's copy" with the report number. After 4 seconds, a fresh sheet drops in for the next person.

| | Light | Dark |
|---|---|---|
| **1. Google login** | <img src="screenshots/01_login_light.png" width="220"> | <img src="screenshots/02_login_dark.png" width="220"> |
| **2. User details** (home after sign-in, with Export and Sign out) | <img src="screenshots/03_user_details_light.png" width="220"> | <img src="screenshots/04_user_details_dark.png" width="220"> |
| Validation errors | <img src="screenshots/05_user_details_errors_light.png" width="220"> | <img src="screenshots/06_user_details_errors_dark.png" width="220"> |
| **3. Bug description** | <img src="screenshots/07_bug_description_light.png" width="220"> | <img src="screenshots/08_bug_description_dark.png" width="220"> |
| **4. Media collection**, empty | <img src="screenshots/09_media_empty_light.png" width="220"> | <img src="screenshots/10_media_empty_dark.png" width="220"> |
| Media collection, with attachments | <img src="screenshots/11_media_light.png" width="220"> | <img src="screenshots/12_media_dark.png" width="220"> |
| **5. Thank you** (returns to User Details by itself) | <img src="screenshots/13_thank_you_light.png" width="220"> | <img src="screenshots/14_thank_you_dark.png" width="220"> |

**Submit animation.** The sheet tears off mid-way, showing the blank sheet underneath:

<img src="screenshots/15_submit_tear_animation.png" width="220">

**Large text.** Layouts at 1.3× and 2× system font size:

<p>
  <img src="screenshots/text_scale_1.3x_user_details.png" width="160">
  <img src="screenshots/text_scale_1.3x_media.png" width="160">
  <img src="screenshots/text_scale_1.3x_thank_you.png" width="160">
  <img src="screenshots/text_scale_2.0x_user_details.png" width="160">
  <img src="screenshots/text_scale_2.0x_media.png" width="160">
  <img src="screenshots/text_scale_2.0x_thank_you.png" width="160">
</p>

## Features

- **Owner-only Google sign-in** (Firebase Auth). The first Google account to sign in becomes the device owner, and other accounts are refused after that. Signing out needs the owner's fingerprint or device lock.
- **Three-step report.** User details (name, email, contact number) → bug description (summary, description, device auto-detected and editable) → media (gallery, camera photo, camera video, up to 10 attachments).
- **Thank you screen.** Shows the report number and time filed, then returns to a fresh User Details form after 4 seconds.
- **Local storage.** Reports are kept in SQLite (sqflite) behind a database service. Attachments are copied to `Download/FeedbackCollector/Media/`.
- **CSV export.** After a fingerprint or device-lock check, every report is written to `Download/FeedbackCollector/Exports/feedback_export_<timestamp>.csv`. The columns are **Device Owner | User Details | Bug/Issue | User Device | Description and Media Links**.
- **Scoped storage.** On Android 10 and later, files go through MediaStore, so no storage permission is needed. On older versions the app uses the public Downloads folder with `WRITE_EXTERNAL_STORAGE`.
- **Light and dark themes**, reduced-motion support, and layouts that hold up at large text sizes.

## Architecture

Clean architecture, organised by feature. Each feature has `domain` (entities and repository interfaces), `data` (repository implementations and models) and `presentation` (BLoCs, pages and widgets) layers. State is managed with `flutter_bloc`. Dependencies are registered with `get_it`. BLoCs talk to repository interfaces directly; there's no use-case layer, to keep things simple.

```
lib/
├── main.dart, app.dart          # Entry point, theme, auth gate
├── core/
│   ├── database/                # DatabaseService (sqflite, schema, transactions)
│   ├── di/                      # get_it registrations
│   ├── services/                # Scoped storage (MediaStore), biometrics, device info
│   ├── theme/                   # Colour schemes, pad colours, motion tokens
│   ├── widgets/                 # Report sheet, form box field, step meter
│   └── utils/, error/
└── features/
    ├── auth/                    # Google sign-in, owner lock, AuthBloc
    ├── feedback/                # Report flow, FeedbackFlowBloc, 4 screens
    └── export/                  # CSV builder, ExportBloc, export button
```

Files are saved to Downloads by a small Kotlin MethodChannel ([ScopedStorageHandler.kt](android/app/src/main/kotlin/com/example/remortward_assignment/ScopedStorageHandler.kt)) instead of a plugin. It writes through MediaStore on API 29 and later, and falls back to the public Downloads folder below that.

## Setup

Requirements: Flutter 3.47 or later, plus an Android device or emulator.

```bash
flutter pub get
```

### Firebase (needed for real Google sign-in)

1. Create a Firebase project and enable **Google** under Authentication → Sign-in method.
2. Run `flutterfire configure` and choose Android. This adds `google-services.json` and the Google services Gradle plugin.
3. Add your debug SHA-1 to the Firebase Android app. You can get it with `cd android && ./gradlew signingReport`.

```bash
flutter run
```

### Run without Firebase

To try the app without setting up Firebase, use a fake sign-in that logs in as a sample owner:

```bash
flutter run --dart-define=USE_FAKE_AUTH=true
```

The device needs a screen lock (PIN, pattern or fingerprint) for export and sign-out to work.

## Design notes

The design choices, challenges and possible improvements are written up in [DESIGN_NOTES.md](DESIGN_NOTES.md).

## Tests

```bash
flutter test
```

The tests cover the CSV format and escaping, the feedback flow BLoC, and the export BLoC.
