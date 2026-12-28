# UMP Scanner • local rehearsal on Windows

This optional mode runs the existing Flutter screens against the Firebase Emulator Suite. It uses a disposable demo-ump project, separate accounts, the same callable function and the repository’s Firestore rules. It does not need a billing account, a live Firebase login or google-services.json for Chrome. Never enter real passwords into the demo.

1. For two wireless phones see [WIFI_DEMO.md](WIFI_DEMO.md). For USB open the integration-final checkout in File Explorer. Keep the old folder with your Android configuration. Use a trusted computer with Flutter, Chrome, Node.js 22 or 24, Java 21 and an internet connection for first-time downloads. The launcher also checks Android Studio’s bundled Java if java is missing from PATH.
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

The debug demo skips the Google Services plugin and requires no production JSON. The demo uses a separate Firebase app. Run flutter devices and then flutter run -d DEVICE_ID --dart-define=UMP_DEMO=true from the new folder. Use a debug build. Remove the forwards after the demo with adb reverse --remove tcp:PORT for each port.

If the laptop cannot get a fix accurate to 50 m, use a second connected Android phone for the teacher with the same forwards. The real scanner needs a camera and two screens. On a single machine, you can review both dashboards by signing out and switching accounts. The automated check below exercises attendance without hardware.

## Automated backend rehearsal

With the launcher stopped and Java 21 installed, run these commands from the project root. The check uses synthetic coordinates and emulator passwords. It verifies that the server rejects an unauthorized request, a student opening a session, excessive distance, an old token after 15 seconds, a duplicate and a closed session.

~~~cmd
set FUNCTIONS_DISCOVERY_TIMEOUT=90
npm --prefix functions ci
npx -y -p node@22 -p firebase-tools@14.27.0 firebase emulators:exec --only auth,firestore,functions --project demo-ump "node demo/check.js"
~~~

If ports 8080, 9099 or 5001 are occupied, close the other local emulator first. The CLI version here is pinned for Java 21 compatibility. A newer CLI may require a newer JDK. Normal flutter run without UMP_DEMO targets the configured live project. See FIREBASE_SETUP.md before using it. Live account roles and deployment remain separate.

## Répétition sur un seul PC

1. Double-cliquez sur START_DEMO.cmd. Attendez le mot de passe temporaire et le bandeau LOCAL. Gardez la fenêtre ouverte. Utilisez uniquement les comptes fictifs indiqués dans le terminal.
2. Connectez-vous comme enseignant. Ajoutez un cours de test au groupe G1. Actualisez la page dans le même navigateur pour vérifier la reconnexion. Déconnectez-vous avec la flèche en haut à droite.
3. Connectez-vous comme étudiant et retrouvez ce cours dans My courses. Si la localisation du PC manque de précision ou si vous ne disposez pas de caméra, utilisez le test ci-dessus pour montrer la validation côté serveur. Il démarre sa propre base temporaire après la fermeture du lanceur.
4. Pour la démonstration complète avec téléphone, suivez les étapes USB ci-dessus. Montrez une première présence, puis un refus de doublon. Ouvrez Attendance list & PDF et choisissez Enregistrer au format PDF. Terminez la séance.

Sur Spark, les profils réels et les règles Firestore sont distincts de cette démonstration. Les opérations qui utilisent attendanceApi nécessitent ici les émulateurs. Ne lancez aucune commande de déploiement des fonctions pour la soutenance.

## Android sur Windows

1. Lancez START_DEMO.cmd. Dans Chrome, gardez le nom d’hôte localhost pour que FlutterFire retrouve la session locale après actualisation. Attendez le bandeau LOCAL.
2. Branchez un téléphone de test avec le débogage USB activé et acceptez la connexion sur le téléphone. Utilisez un appareil sans installation existante de cette application pour préserver les données. Le mode local utilise le même identifiant Android.
3. Dans un nouveau terminal, vérifiez que la commande adb devices indique device. Depuis le dossier du projet, lancez ANDROID_DEMO.cmd. Si plusieurs téléphones sont connectés, ajoutez le numéro de série après la commande. Le script configure les trois ports sans remplacer une redirection existante et démarre Flutter en mode local.
4. Connectez le professeur dans Chrome et l’étudiant sur Android. Utilisez uniquement le mot de passe temporaire du terminal. Pour la caméra et le GPS, accordez les autorisations sur le téléphone. À la fin, déconnectez les comptes et utilisez q dans les deux terminaux. Retirez uniquement les redirections créées pour le test, comme indiqué plus haut.

Pour produire uniquement l’APK de démonstration, exécutez `flutter build apk --debug --dart-define=UMP_DEMO=true`. Le fichier se trouve dans `build/app/outputs/flutter-apk/app-debug.apk`. Une installation manuelle nécessite aussi les émulateurs Firebase et les trois redirections USB. Ne publiez pas cet APK de débogage.

**Vérifications historiques de la branche backend avant intégration** — Compilation Android API 36, signature APK v2 et identifiant com.example.qr_attendance. Sur Chrome avec localhost, les deux comptes temporaires ont ouvert leur tableau de bord, affiché le cours G1, conservé la session après actualisation et pu se déconnecter. Le démarrage sur Android et les capteurs restent à vérifier sur un appareil.
