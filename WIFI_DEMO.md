# Two Android phones over Wi-Fi

The Windows laptop hosts the free Firebase Emulator Suite for project `demo-ump`. The teacher displays a QR. The student scans it. Both apps talk to the same laptop. No deployment, Blaze, router changes or USB forwarding are needed.

## Prepare before class

1. Install Flutter, Android Studio with Android SDK and platform tools, Java 21+ and Node.js 22 with npm. Check `flutter doctor -v`, `node -v` and `java -version` in a new terminal. The first run downloads packages. Rehearse with internet access and leave several GB of free disk space.
2. Connect the laptop and both phones to a password-protected personal Wi-Fi or hotspot. Avoid public, campus and guest networks. Use only fictitious data. Demo traffic is cleartext and Firebase emulators have administrative endpoints. Anyone with network access to those ports could modify demo data.
3. On Windows open Settings → Network & Internet → Wi-Fi → the connected network. Only for a network you own and trust, use the Private profile. Keep the firewall enabled. Run `ipconfig` and find the Wi-Fi adapter's IPv4 address. Ignore VPN, virtual adapters, gateways and phone addresses.
4. Open PowerShell in this checkout. Run `.\START_WIFI_DEMO.cmd` and enter the laptop IPv4 shown in the list. The launcher rejects Public networks. Wait for **Ready** and the temporary password. Keep the terminal open. If asked to allow broad Node or Java access, decline and configure the narrow rule below.

## Windows Firewall

The CLI keeps firebase.json on loopback for USB and local seeding. A Node TCP relay binds only the selected IPv4 and accepts peers on its subnet. Auth uses 9099, Firestore 8080 and callable Functions 5001. The hub and emulator UI are not forwarded. Never expose these services to the internet.

Use Windows Defender Firewall with Advanced Security → Inbound Rules → New Rule → Custom. Select TCP and local ports 9099,8080,5001. Under Scope set the local address to the selected laptop IPv4 and the remote addresses to the two phone Wi-Fi IPv4 addresses found in their network details. Choose Allow and **Private only**. Name the rule UMP temporary demo. Review existing broad Node allowances. Disable or remove the temporary rule after class. See [Microsoft firewall rule reference](https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule).

## Build and install once per host address

In a second PowerShell window at the repository root run the command printed by the launcher, prefixed with .\ in PowerShell. Replace LAPTOP_IP with the actual address.

```powershell
.\BUILD_WIFI_APK.cmd LAPTOP_IP
```

This runs Flutter with `--debug --dart-define=UMP_DEMO=true --dart-define=UMP_EMULATOR_HOST=LAPTOP_IP`. The APK is `build/app/outputs/flutter-apk/app-debug.apk`. The demo build skips the production Google Services plugin. Cleartext permission is confined to the debug manifest. Do not distribute it as a release.

Transfer the same file to both phones by Quick Share or USB. Open it in Files and allow installation from this source temporarily if needed. Revoke that permission afterwards. Avoid replacing an existing app containing important data. The Android application ID is shared with the original project. Disconnect USB. Rebuild and reinstall on both phones whenever the laptop IPv4 changes. If an old demo session persists, sign out before starting the new rehearsal.

## Present

1. Check the LOCAL ribbon. Tap Commencer → Enseignant on one phone. Use `teacher@example.com` and the password printed in the first terminal. On the other choose Étudiant and `student@example.com` with the same password. Do not use real credentials.
2. Teacher → Générer un QR de présence → Developpement mobile / G1. Alternatively create a course for G1. Select radius and total duration. Grant precise location, then display the QR. Wait for a 15-second rotation.
3. Student → Scanner un QR de présence. Allow camera and precise location. Aim at a fresh QR. If permissions take too long, retry with the next code. Verify the student history and teacher list. Scan again to demonstrate duplicate rejection.
4. Teacher → Présences et PDF → PDF icon → Save as PDF. Return to the QR and terminate the session. A session left via Back can be resumed through history while active.
5. Sign out on both phones via the side menu. Run `.\STOP_WIFI_DEMO.cmd` in the second terminal. It signals the relay to exit and checks for a remaining Java emulator using this checkout’s rules and the original PID and start time. If local script execution is restricted, check the ports manually. Ctrl+C in the first terminal is a fallback. Wait for shutdown. Remove the temporary firewall rule. The demo database is temporary and is not exported.

## Troubleshooting

- **No connection** — Confirm the APK host, network, firewall, terminal and private profile. Disable VPN routing for the demo. Switch to a personal hotspot if client isolation blocks peer traffic. Wi-Fi transports requests. GPS determines proximity.
- **Port occupied** — Stop any previous USB or Wi-Fi launcher. Use `Get-NetTCPConnection -State Listen -LocalPort 9099,8080,5001` and inspect the owning PID. Only stop a process you recognize as your own leftover demo. Never terminate unknown services.
- **GPS or camera denied** — Open Android Settings → Apps → UMP Scanner or qr_attendance → Permissions. Enable camera, location while in use and precise location. Reopen the scanner. Try outdoors or near a window. Accuracy must be positive and at most 50 m. GPS indoors can drift and client-reported positions can be spoofed.
- **Build problems** — Check Flutter doctor and Android licenses. The script disables Windows desktop builds only in its own shell. Use Node 22 and Java 21+. If npm cannot reach the registry, restore internet access for setup.
- **Fallback** — See [USB rehearsal](LOCAL_DEMO.md). Never run both launchers at once. [Firebase emulator configuration](https://firebase.google.com/docs/emulator-suite/install_and_configure).
