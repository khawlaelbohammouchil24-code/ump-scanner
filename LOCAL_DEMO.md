# UMP Scanner • local rehearsal on Windows

This optional mode runs the existing Flutter screens against the Firebase Emulator Suite. It uses a disposable demo-ump project, separate accounts, the same callable function and the repository’s Firestore rules. It does not need a billing account, a live Firebase login or google-services.json for Chrome. Never enter real passwords into the demo.

1. Extract the updated ZIP into a **new** folder. Keep the old folder with your Android configuration. Use a trusted computer with Flutter, Chrome, Node.js 22 or 24, Java 21 and an internet connection for first-time downloads. The launcher also checks Android Studio’s bundled Java if java is missing from PATH.
2. Double-click START_DEMO.cmd. Leave the terminal open. It installs dependencies and launches Auth, Firestore and Functions locally. The first run can take several minutes. Wait for the temporary password and Chrome. The LOCAL ribbon identifies the isolated app.
3. Sign in as teacher@example.com with that temporary password. Choose Developpement mobile / G1. Grant precise location access, set a session duration and radius, then start. Leave the QR visible.
4. On a second device use student@example.com with the same temporary password. Allow camera and location, scan a fresh QR and check history. Open the teacher list, verify the count and print the PDF. Stop the session. Press q in the original Flutter terminal to shut down. Data and credentials are temporary.

## Second device via USB

Enable USB debugging on a trusted Android phone and connect it. With Android platform-tools on PATH, run the following in another CMD window. Use a single attached phone or specify its serial with adb -s SERIAL. Forward only these local ports, never expose emulators on the public internet.

~~~cmd
adb reverse tcp:9099 tcp:9099
adb reverse tcp:8080 tcp:8080
adb reverse tcp:5001 tcp:5001
~~~

For native Android, copy your existing google-services.json into android/app in this new folder. The Gradle plugin needs it to build. The demo uses a separate Firebase app. Run flutter devices and then flutter run -d DEVICE_ID --dart-define=UMP_DEMO=true from the new folder. Use a debug build. Remove the forwards after the demo with adb reverse --remove tcp:PORT for each port.

If the laptop cannot get a fix accurate to 50 m, use a second connected Android phone for the teacher with the same forwards. The real scanner needs a camera and two screens. On a single machine, you can review both dashboards by signing out and switching accounts. The automated check below exercises attendance without hardware.

## Automated backend rehearsal

With the launcher stopped and Java 21 installed, run these commands from the project root. The check uses synthetic coordinates and emulator passwords. It verifies that the server rejects an unauthorized request, a student opening a session, excessive distance, an old token after 15 seconds, a duplicate and a closed session.

~~~cmd
npm --prefix functions ci
npx -y firebase-tools@14.27.0 emulators:exec --only auth,firestore,functions --project demo-ump "node demo/check.js"
~~~

If ports 8080, 9099 or 5001 are occupied, close the other local emulator first. The CLI version here is pinned for Java 21 compatibility. A newer CLI may require a newer JDK. Normal flutter run without UMP_DEMO targets the configured live project. See FIREBASE_SETUP.md before using it. Live account roles and deployment remain separate.
