# UMP Scanner

UMP Scanner lets university teachers open attendance sessions and students check in with a rotating QR and a precise GPS fix. A trusted local Wi-Fi network can host the entire class demo without deploying Cloud Functions.

## Start here

1. Install Flutter with Dart 3.13.5 or a compatible newer 3.x release, Android SDK, Node 22 and Java 21 or newer. Run `flutter doctor -v`.
2. Check out `integration-final`. Run `flutter pub get` in the repository root. On Windows, set `$env:FLUTTER_WINDOWS='false'` in the current PowerShell if you only target Android and desktop symlinks are unavailable.
3. Follow [the two-phone guide](WIFI_DEMO.md). For localhost or USB see [LOCAL_DEMO.md](LOCAL_DEMO.md). For a separate live installation see [FIREBASE_SETUP.md](FIREBASE_SETUP.md). Never commit local Firebase configuration, service account files or keys.
4. Run `flutter analyze`, `flutter test` and the [backend checks](TEST_REPORT.md). Read the [French presentation](PRESENTATION_DEMO.md).

## Architecture

- Flutter starts at `lib/main.dart`. Firebase Auth restores sessions. AuthGate reads the UID's Firestore profile. Role selection controls the login form. Only the trusted profile selects an authorized dashboard.
- `lib/interface.dart` and its parts contain onboarding, navigation, profile, QR settings, shared controls and the original campus painting. The theme and logo live in `lib/brand.dart` and `assets/images`.
- `lib/teacher.dart` and `lib/features` handle course management, dynamic QR display, camera capture, geolocator, real-time Firestore history and PDF printing. Students see actual recorded attendance counts. Absences and percentages require a complete schedule and roster.
- `functions/index.js` processes authenticated callable requests in transactions. A teacher selects an assigned group through a course. The session has its own deadline. Each QR expires after at most 15 seconds. The backend checks identity, role, group, time, token, reported accuracy and distance, then creates one record per session and UID. Firestore rules deny direct writes. The profile operation updates only the name.
- `demo/` seeds temporary accounts. The Wi-Fi relay forwards three selected ports to the loopback emulators. Normal builds use the production configuration. The demo flag selects demo-ump.

## Branches and contributors

| Branch | Contribution |
| --- | --- |
| main | Aya’s QR, location, attendance and PDF implementation |
| firebase-backend | Khawla’s Firebase services, rules and demo tooling |
| frontend-amine | Mohammad Amine’s standalone design and Flutter screens |
| integration-final | Khawla’s integration for team review |

See [team contributions](TEAM_CONTRIBUTIONS.md). The integration retains the backend SDK baseline and uses the existing material_ui package. The original prototype's SDK declaration stays on its source branch.
