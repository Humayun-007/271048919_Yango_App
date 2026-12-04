# Yango — Ride-booking simulation

**Version:** 1.0 · **Platform:** Android · **Framework:** Flutter / Dart

## 1. App name and description

Yango is an independent academic mobile application that demonstrates a two-sided ride-booking workflow for passengers and drivers in Lahore. It combines a Flutter interface, Firebase Authentication and Cloud Firestore, a Supabase landmark catalogue, local SQLite storage, device GPS and earnings analytics. It is not affiliated with the commercial Yango service and does not dispatch vehicles, process payments or provide road navigation.

## 2. Features

- [x] Passenger and driver registration, login, logout, password reset and Remember Me.
- [x] Role-based navigation, profile management, branded splash screen and settings.
- [x] Pickup and destination selection from 34 supported Lahore landmarks, with search aliases and tappable map markers.
- [x] Device GPS marker and estimated accuracy, separate from the selected public landmark.
- [x] Estimated fares, driver availability, trip requests, acceptance, status progression, cancellation and ride history.
- [x] Single-active-ride restrictions for passengers and drivers.
- [x] Assigned driver and vehicle details, predefined trip messages, one rating per completed ride and selectable feedback.
- [x] Driver earnings dashboard and interactive seven-day chart.
- [x] Ride history search, status and vehicle filters, and sorting.
- [x] Camera/gallery profile images, preview and removal; private Firestore image storage.
- [x] Account-scoped SQLite favorites CRUD, pending operations and Firestore synchronization.
- [x] Persistent passenger and driver preferences and in-app ride updates.
- [x] REST-based landmark retrieval and network/form error handling.

**Advanced features selected:** Location/GPS and data visualization (fl_chart).

The project was manually tested on an Android emulator and a physical Android phone. The developer reported 60 passing checks across four final testing rounds, including overlapping regression checks. This is not an independent security audit or a production certification.

## 3. Installation instructions

Install Flutter (including Dart), Git, Android Studio and Android SDK tools. VS Code with the Flutter/Dart extensions is recommended. Configure an Android emulator or connect a compatible Android device. Check the toolchain:

```sh
flutter doctor
flutter --version
```

Clone the repository (access is required if it is private):

```sh
git clone https://github.com/Humayun-007/271048919_Yango_App.git
cd 271048919_Yango_App
flutter pub get
```

Complete the backend configuration in Section 7. The checked-in `pubspec.yaml` and `pubspec.lock` are the authoritative dependency and version lists.

For APK installation, use the separately submitted `Yango_v1.0.apk`. Install only this trusted project build, grant foreground location permission if testing GPS, and use fictional test accounts. The APK has been tested on Android; other generated platform folders have not been validated as release targets.

## 4. How to run the project

```sh
flutter devices
flutter analyze
flutter test
flutter run -d <device-id>
```

Replace `<device-id>` with an identifier from `flutter devices`. To build an Android release:

```sh
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`. Distribute a copy as `Yango_v1.0.apk`. Use the same signing configuration when updating an existing installation.

### Demonstration workflow

1. Create fictional driver and passenger accounts. Complete a fictional driver trip card and enable driver availability.
2. On the passenger interface, select two supported public landmarks and a vehicle category; review the fare and request a simulated trip.
3. On the driver interface, accept the request and advance the status. Use the predefined chat options during the active trip.
4. Complete the simulated trip. Review passenger history, submit one rating and check the driver earnings chart.
5. Demonstrate GPS, landmark search, favorites and offline/reconnect behavior separately. Use an emulator's simulated location for recorded GPS examples to avoid exposing a private address.

### Architecture and source organization

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | App entry point, service initialization and launch flow |
| `lib/models/` | Domain models |
| `lib/screens/` | Authentication, passenger, driver and shared interfaces |
| `lib/services/` | Authentication, booking, profiles, GPS, preferences, feedback and favorites |
| `lib/widgets/` | Reusable cards, maps, charts and navigation elements |
| `lib/utils/` | Theme, landmark coordinates, search and error utilities |
| `lib/config/` | Client backend configuration |
| `test/` | Automated tests |
| `backend/` | Database rules and catalogue setup reference files |

UI state uses Flutter stateful widgets and asynchronous builders; Firestore streams deliver live ride data. SQLite is used for local favorite-place persistence and pending changes, not for offline vehicle dispatch.

## 5. Dependencies and packages used

| Package | Role |
| --- | --- |
| `firebase_core`, `firebase_auth` | Firebase initialization and identity |
| `cloud_firestore` | Cloud data, transactions and real-time streams |
| `supabase_flutter` | Supabase client setup |
| `http` | REST requests, where declared in the project manifest |
| `flutter_map`, `latlong2` | Map rendering, coordinates and distance calculations |
| `geolocator` | Foreground device positioning and accuracy |
| `sqflite` | SQLite favorites and pending operations |
| `shared_preferences` | Persistent user preferences and session choices |
| `image_picker` | Camera and gallery integration |
| `fl_chart` | Interactive earnings visualization |
| `flutter_test` | Automated tests |

Consult `pubspec.yaml` for the complete package list and `pubspec.lock` for resolved versions.

## 6. Screenshots

> **Submission preparation:** Replace the following image references with the final captured screenshots by placing actual PNG files at the indicated paths. The screenshots are not included in this documentation starter. Capture fictional account data only; do not include personal photos, private addresses, account email addresses or credentials.

| Screen | Screenshot |
| --- | --- |
| Branded splash | ![Splash](docs/screenshots/01_splash.png) |
| Authentication | ![Login](docs/screenshots/02_login.png) |
| Passenger home | ![Passenger home](docs/screenshots/03_passenger_home.png) |
| GPS and landmark search | ![GPS and search](docs/screenshots/04_gps.png) |
| Fare estimate | ![Fare estimate](docs/screenshots/05_fare.png) |
| Ride tracking | ![Ride tracking](docs/screenshots/06_tracking.png) |
| Driver dashboard | ![Driver dashboard](docs/screenshots/07_driver_home.png) |
| Earnings analytics | ![Earnings analytics](docs/screenshots/08_earnings.png) |
| Trip messages | ![Trip messages](docs/screenshots/09_chat.png) |
| Settings | ![Settings](docs/screenshots/10_settings.png) |

## 7. Firebase and backend setup

### Firebase

- Create or select a Firebase project in the Firebase console. Register the Android application using the application ID in `android/app/build.gradle.kts` (the classroom build uses `com.yango.project.yango`).
- Enable Email/Password authentication and provision Cloud Firestore. Use restrictive security rules; do not enable public read/write test rules.
- Install Firebase CLI and FlutterFire CLI if needed. Run `firebase login`, `dart pub global activate flutterfire_cli`, then `flutterfire configure` for your chosen Firebase project to generate `lib/firebase_options.dart`. Obtain the matching Android `google-services.json` if required by the Android setup.
- Compare `backend/firestore.rules` with the final rules exported from the working Firebase console. The included rules are the Phase 9.3 reference, not a verified export of the live project. For a new backend, review and publish the reviewed rules using the Firestore console. Create any composite indexes requested by Firestore.
- Create fictional users through the application so their role records are initialized consistently. Do not copy real user records or private media into the submission.

### Supabase

- For a new, empty project, run `backend/supabase_fresh_setup.sql` in the SQL editor to create the public read-only catalogue of 34 locations. This setup script is provided for reproducibility and has not been executed on a new backend. Do not run it on the existing working database.
- `backend/supabase_add_locations.sql` is the historical add-only migration from the 15-location catalogue; the working project has already applied it.
- Configure `lib/config/supabase_config.dart` with the project URL and client publishable key (`SupabaseConfig.url` and `SupabaseConfig.publishableKey`). Never use a service-role or secret key in the mobile client.
- Keep Supabase row-level security enabled and allow clients read-only access to the public catalogue. Keep the Firestore permitted location list and Dart catalogue consistent with Supabase names.

### Data model overview

- `users/{uid}`: user identity, role and profile fields.
- `users/{uid}/favorites/{favoriteId}`: account-specific saved landmarks.
- `users/{uid}/privateMedia/avatar`: private compressed avatar data.
- `users/{uid}/driverTripDetails/{cardId}`: driver-owned fictional trip card.
- `driverDirectory/{driverId}`: demo availability metadata.
- `activeRideLocks/{uid}`: active-ride reference used by booking transactions.
- `rides/{rideId}`: simulated trip record, status, fare, optional driver details, messages and rating.
- SQLite `favorites`: account-scoped saved records, pending and deleted flags.
- Supabase `public.locations`: `id`, `name`, `city`; approximate coordinates are maintained in the Dart catalogue.

Keep service account files, private signing keys, access tokens, passwords and actual user data out of Git. Use a private repository with instructor access and review security rules before sharing the application.

## 8. Known issues and limitations

- Academic simulation only: no real transport booking, payment processing, verified driver identity, live vehicle tracking or road routing. Fare amounts are simulated; map lines are illustrative straight-line previews.
- Search covers 34 curated public landmarks, not arbitrary addresses. GPS accuracy depends on device conditions and permissions; the suggested landmark may differ from device position. Exact personal coordinates are not persisted in shared booking records.
- Media uses compressed private Firestore records instead of Firebase Cloud Storage; the specific Firebase Storage rubric requirement is not fully met.
- Profile email editing is not implemented. Name/photo editing and local settings are supported.
- Notifications are in-app, not Firebase Cloud Messaging push notifications. Chat and review text are predefined.
- Cloud operations require connectivity; offline favorites can be queued, but full ride booking is not available offline.
- The release build has emitted nonfatal Gradle/Java dependency warnings. The final build and Android installation succeeded according to the developer's report.
- OpenStreetMap public tile services are subject to usage limits and availability. No offline tile download or production service guarantee is provided.

## 9. Future enhancements

- Verified email-change workflow and dedicated cloud object storage for media.
- Push notifications with explicit notification preferences.
- Wider public landmark coverage and a suitable geocoding/routing provider, subject to privacy and usage policies.
- Expanded automated integration, accessibility and security testing, and validation on additional devices.

## 10. Credits and references

- Flutter and Dart: https://docs.flutter.dev/ and https://dart.dev/
- Firebase: https://firebase.google.com/docs
- Supabase: https://supabase.com/docs
- Package documentation: https://pub.dev/
- OpenStreetMap data and attribution: https://www.openstreetmap.org/copyright
- OpenStreetMap tile policy: https://operations.osmfoundation.org/policies/tiles/
- Public landmark coordinate references: [backend/LOCATION_SOURCES.md](backend/LOCATION_SOURCES.md).
- UI planning: project Figma design and original route-inspired classroom branding.
- Assessment basis: Mobile App Development Project Guidelines & Requirements, Sections 2–6.

This project is an independent educational simulation and is not endorsed by or affiliated with the commercial Yango service. Map attribution must remain visible when using OpenStreetMap data.
