# Integration test report

## Environment and setup

Windows, Flutter 3.47.7, Dart 3.13.5, Android SDK 36, Gradle 9.3.1, Android Gradle Plugin 9.1.0, Java 24.0.2 and Java 17 compile targets. Node 26 was installed locally. Firebase CLI 14.27.0 ran with Node 22. Prefer Node 22 for all backend commands. npm reported engine and deprecation warnings with the installed Node. No Firebase deployment was run.

The existing backend supports Dart ^3.13.5 and material_ui ^1.14.0. The standalone frontend requested Dart ^3.14.2. The integrated source compiled under the existing backend constraint. No SDK or direct dependency upgrade was needed. Flutter resolved test_api 0.7.12 instead of 0.7.14 and removed the unused transitive listen dependency.

## Checks executed

| Check | Result |
| --- | --- |
| flutter pub get | Initially failed Windows desktop symlink setup. Passed with FLUTTER_WINDOWS=false in the process. |
| flutter analyze --no-pub | Clean after fixing Row ambiguity and lint findings. |
| flutter test --no-pub -r expanded | 10 passed. Onboarding, login validation, teacher registration isolation, host validation, QR format, error handling, QR controls and PDFs for 0, 1 and 120 records. |
| Local Flutter render harness | Four 390 × 844 previews. Fixed role card overflow with minimum height and explicitly selected Roboto for the wordmark and button. Temporary harness reran successfully after fixing its encoding. |
| BUILD_WIFI_APK.cmd with a private laptop IPv4 | Debug APK built, 235364002 bytes, min API 24, target API 36, package com.example.qr_attendance. apksigner verify confirmed v2. No production JSON required. |
| npm --prefix functions test | 15 passed including invalid and expired tokens, stopped and expired sessions, wrong group, missing role, duplicate, outside radius, missing, zero or inaccurate GPS. |
| npm --prefix integration test under emulators | One integration suite passed. Includes authenticated access, rejected direct writes, profile field isolation, role escalation attempts, course ownership, concurrent duplicate scans, history and attendance list queries. |
| node demo/check.js | Passed on loopback. Repeated via the laptop’s private IPv4 with UMP_TEST_HOST set and remote peers blocked. Auth, wrong password rejection, role enforcement, distance, 15-second expiry, renewal, successful attendance, both users reading the same Firestore record, duplicate rejection and closure passed on the LAN address. |
| node demo/wifi.js --self-only and STOP_WIFI_DEMO.cmd | Temporary accounts and TCP listeners started. After fixing Windows status-file matching, the stop script ended the relay and no listeners remained on the three demo ports. |

## Repeat on a disposable emulator project

From PowerShell at the repository root, without another demo running, use the following. The integration suite clears its test Firestore database. Keep the demo project ID and loopback protection.

```powershell
$env:FLUTTER_WINDOWS='false'
flutter pub get
flutter analyze --no-pub
flutter test --no-pub -r expanded
npm.cmd --prefix functions ci
npm.cmd --prefix integration ci
npm.cmd --prefix functions test
$env:FUNCTIONS_DISCOVERY_TIMEOUT='90'
npx.cmd -y -p node@22 -p firebase-tools@14.27.0 firebase emulators:exec --project demo-ump --only auth,firestore,functions "npm --prefix integration test && node demo/check.js"
```

To repeat the laptop-only IP test, set `$env:UMP_TEST_HOST` to the private adapter IPv4 and repeat the emulator command with only `node demo/check.js` as its final argument. The initial retry found port 8080 occupied by the previous Java emulator. Verify ownership before stopping a leftover process.

## Limits and pending checks

- The active Windows network was Public. The full Private network launcher and connections from external devices were not tested. The self-only relay accepted traffic from this computer alone. No firewall settings were changed.
- No integrated browser or Android runtime session was exercised. Use two phones for login persistence, role mismatch, activation, logout, profile changes, course selection, live QR and countdown, camera and precise GPS permission grants and denials, location drift, real attendance updates, history, print preview, save and closure.
- Test an incorrect private host, offline startup, mid-session Wi-Fi loss and recovery. A syntactically valid wrong private address can still time out. GPS in automated checks was synthetic.
- PDF tests check generation and file structure. The source includes module, group, session ID, name, UID, date and time. Visual output and non-Latin names need device checks. Built-in Helvetica reports limited Unicode support.
- Android build warnings include legacy Kotlin Gradle plugin use by FlutterFire, SDK XML version differences and older Java targets in dependencies. No upgrade was attempted.
- Photo changes, notification preferences and switching language are unavailable. Email, role and group are read-only. No absence percentages are inferred. Existing demo credentials and records are disposable. Never use personal information in the demo.
