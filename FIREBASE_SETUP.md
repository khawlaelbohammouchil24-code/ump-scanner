# UMP Scanner demo setup

Use an isolated university demo project with fictitious students. Keep the same Firebase project for every device. The repository contains no project ID, Firebase client config or private keys.

## 1. Firebase Console

1. In [Firebase Console](https://console.firebase.google.com/) create or select your demo project. Copy the **Project ID** from Project settings → General. Set an environment variable named PROJECT_ID to that value for the shell examples below.
2. Open Build → Authentication → Get started → Sign-in method. Enable **Email/Password**, save it and leave email link sign-in off.
3. Open Build → Firestore Database → Create database. Choose Standard edition, the **(default)** database, Native mode and production rules. Choose an appropriate location before creation. Functions currently use us-central1. For better latency choose a nearby matching region in both the onCall options and FirebaseFunctions.instanceFor(region: ...) if required by your institution.
4. In Project settings → Your apps → Add app → Android, register **com.example.qr_attendance** exactly. Download google-services.json into android/app/google-services.json. No SHA fingerprint is needed for email/password. Gradle already applies Google Services. FlutterFire calls Firebase.initializeApp using the native resources.
5. Deploying Cloud Functions requires **Blaze** and a linked billing account. Obtain approval before upgrading. Configure Google Cloud Billing budget alerts. Alerts do not cap spending. Invocations, Firestore reads/writes, storage, builds, container images and outbound data may incur charges beyond free quotas. A displayed QR requests about four refreshes per minute. End sessions when finished. See [pricing](https://firebase.google.com/pricing).

## 2. Deploy from the repository root

Install Node 22, the Firebase CLI, Flutter stable (tested tooling 3.50.4 / Dart 3.14.4), Android Studio, Android SDK, platform tools and JDK 17. Use your own authorized Firebase account. No service account JSON is required.

```sh
npm install -g firebase-tools
firebase login
firebase projects:list
npm --prefix functions ci
npm --prefix functions test
firebase deploy --project "$PROJECT_ID" --only firestore:rules,functions:attendanceApi
flutter doctor -v
flutter doctor --android-licenses
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Select the physical Android device with USB debugging enabled. To build separately run `flutter build apk --debug`. If deployment asks for API activation, enable the listed services in the same project. Allow a few minutes for first-time permissions. Deploying rules replaces that database's rules, so review existing projects first. Never enable public test mode as a workaround.

## 3. Provision two accounts

* **Enseignant.** In Authentication → Users → Add user create the teacher with a unique password. Copy the UID. In Firestore → Data create a document under users with that exact UID as document ID. Add role as string teacher and groups as an array with a string element G1. If a student profile already exists for this trusted teacher, edit the same document. Verify identity before granting rights.
* **Étudiant.** On another phone choose Create student account. If setup was interrupted, use Activate student account. Find the UID in Authentication, verify the student against the roster, then edit users/{uid} in Firestore. Keep role as string student, change group from empty to string G1 and optionally add name as a string. Use a short Latin-script demo name for the default PDF font. A student without a group cannot validate. These values are case sensitive.
* Never give students console access. Do not share passwords or paste tokens into the project. Sign out between demonstrations.

## 4. Two-device demonstration

1. Sign in as teacher. Enter a module, select G1 and add the course. Tap it, allow precise location, choose 5 minutes and 100 m, then start. The teacher’s phone defines the room centre. Keep the QR visible and watch it change after 15 seconds.
2. Sign in as student, confirm the course appears, grant camera and precise location permissions and scan a fresh QR. Allow extra time on first use. If the GPS fix or function cold start takes too long, tap retry on a new code. Use a location with GPS accuracy better than 50 m.
3. Show the student history and the teacher’s Attendance list & PDF. Use the PDF icon to print or save. Repeat the scan and confirm the count stays at one. Test a stale screenshot and a second account assigned to G2.
4. End the session. Return to history and open the saved list. Back navigation alone leaves a session open until its deadline. Use the QR icon in history to resume or stop it. Restart the app to check persistence and sign out.
5. Also test disabled GPS, camera denial, location denial, an offline device and a phone beyond the radius. On permanent denial use system app settings. If a request times out, check history before retrying.

## Other targets

* **Web.** Register a Web app in the same project. Copy apiKey, appId, messagingSenderId, projectId and authDomain from its SDK configuration into a local JSON object named .env.web.json (ignored). Add the host under Authentication → Settings → Authorized domains if necessary. Run `flutter run -d chrome --dart-define-from-file=.env.web.json`. Use HTTPS or localhost for camera and GPS. Browser location can be imprecise.
* **iOS.** On macOS register com.example.qrAttendance, download GoogleService-Info.plist and add it via Xcode to the Runner target. Select your signing team and ensure the deployment target meets Firebase requirements. Camera and foreground GPS descriptions are included. Run flutter doctor and flutter run on the device. iOS builds require Xcode.

## Local Firestore integration test

Install Java 21 and Firebase CLI. Run npm ci in functions and integration. From the root start `firebase emulators:start --only firestore --project demo-ump`. In a second shell enter integration and run `FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 npm test` using the displayed local port. The test clears only the local demo-ump database. Expected denied writes appear in emulator logs. It invokes the callable handler directly with simulated identities, so it does not test real passwords, deployed HTTP transport or hardware.
