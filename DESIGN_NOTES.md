# Design Notes

Notes on the main decisions behind Feedback Collector, the problems I hit while building it, and what I would improve next. Setup and screenshots are in the [README](README.md).

## Design choices

### Architecture

- **Clean architecture by feature.** `auth`, `feedback` and `export` each have `domain`, `data` and `presentation` layers. Domain code has no dependency on Flutter plugins, so the core logic can be tested with in-memory fakes.
- **No use-case layer.** Each repository method would have needed a use case that only forwarded the call, so BLoCs call repository interfaces directly. That keeps the code small without mixing the layers.
- **Three BLoCs, one job each:**
  - `AuthBloc`: sign-in, the owner lock and sign-out.
  - `FeedbackFlowBloc`: holds the report draft across the three steps. One BLoC sits above the navigator, so going back keeps what was typed, and finishing or discarding a report resets everything in one place.
  - `ExportBloc`: count, biometric check, then export, as an explicit sequence of states the UI can follow.
- **get_it** for dependency injection. Services are singletons and BLoCs are factories. A `--dart-define=USE_FAKE_AUTH=true` flag swaps in a fake auth repository, so the app runs without Firebase.

### Data and storage

- **One `DatabaseService`** wraps sqflite and owns the schema, migrations and transactions; repositories only call its insert and query helpers. There are four tables: `device_owner`, `feedback_users`, `feedback`, and `feedback_media` (with `ON DELETE CASCADE`). Foreign keys are switched on.
- **A report is saved in one transaction** (user, feedback and media rows), so a failure can't leave half a report behind. The generated id is the report number shown on the Thank You screen.
- **Media files are copied to `Download/FeedbackCollector/Media/`** as soon as the report is submitted. The database stores both the content URI and a readable path, and the readable path goes into the CSV.
- **The CSV follows the five required columns.** User details become one multi-line cell. Media paths are listed after the description in the last column. Fields are escaped per RFC 4180, and the file starts with a UTF-8 byte-order mark so Excel opens it with the correct encoding.

### Security

- **Owner lock.** The first Google account to sign in is stored as the device owner. Any other account is signed out of Google before reaching Firebase, and is told which account owns the device.
- **Biometric gate** on both export and sign-out. The device PIN or pattern is accepted as a fallback, because not every device has a fingerprint sensor. Without sign-out protection, anyone holding the phone could sign the owner out.

### UI

- **The "carbon-copy report pad" idea.** The person filling in the report is usually handed someone else's phone. A paper form is something everyone already knows how to fill in, so each step is a sheet with ruled boxes. Submitting tears the sheet off to reveal a pink "reporter's copy" with the report number, and a fresh sheet lands for the next person.
- **One main action per screen.** Dark blue is used only for typed text, the focused field and the primary button. Exits and owner tools stay grey, so the next step is always the most visible thing.
- **Motion with a purpose:** horizontal shared-axis transitions between steps, the tear on submit, and the new sheet landing. All of them become instant when the system's reduce-motion setting is on. The 4-second countdown stays a real timer either way.
- **Accessibility:** light and dark themes, at least 48dp touch targets, error messages shown with an icon as well as colour, and layouts checked at 1.3× and 2× text size.

## Challenges

1. **Scoped storage across Android versions.** The first plugin I tried for MediaStore (`media_store_plus`) was compiled against an older SDK and failed the AAR metadata check. I replaced it with a small Kotlin MethodChannel ([ScopedStorageHandler.kt](android/app/src/main/kotlin/com/example/remortward_assignment/ScopedStorageHandler.kt)):
   - On Android 10 and later it writes through `MediaStore.Downloads`, so no permission is needed.
   - On older versions it writes to the public Downloads folder and runs a media scan, with `WRITE_EXTERNAL_STORAGE` limited to API 28 and below.
2. **Dependency version conflicts.** `permission_handler` 13 needs `compileSdk 37`, so I pinned version 12. `local_auth` requires `MainActivity` to extend `FlutterFragmentActivity`.
3. **API changes in google_sign_in 7.** The plugin now uses `initialize()` and `authenticate()` instead of `signIn()`. I rewrote the sign-in flow for the new API and mapped a cancelled sign-in to a quiet state rather than an error.
4. **Kotlin build cache errors** when the project and the Gradle cache sit on different drives. I fixed this by turning off incremental Kotlin compilation in `gradle.properties`.
5. **Draft state with back navigation.** Each step saves its fields when the user leaves it, including with the system back gesture. "Discard report" closes the steps first and then resets the draft, so a step that is closing can't write old data back in.
6. **Checking the UI without a device.** I didn't have an emulator, so I rendered each screen at phone size, in light and dark mode and at large text sizes, using Flutter's golden test tooling with the real fonts. The images in the README come from that.

## Improvements

- **Sync and sharing:** upload reports to a backend, or Firebase Storage and Firestore, so the owner isn't limited to CSV, and share the export straight from the app.
- **Export options:** filter by date or export only new reports, and offer a ZIP of the CSV plus its media files.
- **Media handling:** video thumbnails and compression, size limits, and a preview before submitting.
- **Owner management:** a protected way to transfer ownership or reset the app, since the owner can currently only be changed by clearing app data.
- **Data protection:** encrypt the database (for example with SQLCipher), and keep a draft through app restarts.
- **Testing:** repository tests against an in-memory database, widget tests for each screen, and an integration test of the full report flow on a real device.
- **Reach:** translations and iOS support. The domain and BLoC layers are platform-independent; only the storage channel is Android-specific.
