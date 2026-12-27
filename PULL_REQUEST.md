# Integrate Firebase authentication and attendance into UMP Scanner

Base main at 8ea2e55 • Head firebase-backend

## Audit and approach

Only main was advertised at checkout. Reviewed README, docs/CAHIER DES CHARGES.pdf, all 14 original Dart files and platform configuration. The prototype opened the teacher screen directly. There was no login. The student ID student_001, fixed classroom location, timestamp tokens and independent memory stores could not support two phones. History was static and the test expected a counter. The scanner, GPS quality checks, 15-second QR display, attendance list and PDF service were reusable.

The implementation keeps the screen flow and blue Material styling. It replaces local decisions with one callable function and uses Firestore listeners to update lists. The specification’s BF01–BF13 guide the changes.

## Review areas

- lib/main.dart, auth.dart and backend.dart initialize Firebase, restore sign-in, route by protected profiles and map errors.
- lib/teacher.dart and features/qr_code cover module/group creation and archive, session location from teacher GPS, configurable duration and radius, rotating QR, scanning, stop and resume.
- features/attendance and shared/models connect courses, personal and teacher history, live counts and PDF export.
- functions, firestore.rules and firebase.json enforce roles, ownership, group eligibility, expiry, distance and atomic uniqueness. The integration directory exercises the rules and callable handler locally.
- Android Gradle and manifest changes enable Google Services and Internet. iOS usage descriptions cover camera and location. Updated pubspec, lockfiles and generated plugin registrations.
- See FIREBASE_SETUP.md for deployment, costs and the two-phone checklist. BACKEND_EXPLANATION.md describes the schema and presentation talking points.

## Verification

- Flutter 3.50.4, Dart 3.14.4. Dependency resolution and formatting passed. Flutter analyze found no issues. All 3 Flutter tests passed.
- Node 24 locally, Node 22 deployment target. All 12 validation tests passed. One Firestore emulator workflow passed with simulated identities, denied reads/writes, concurrent duplicate scans, teacher list and stop. It does not exercise the Auth service or callable HTTP layer.
- Android debug build attempted and blocked by missing Android SDK. Native configuration also requires the project’s Google Services file. iOS unbuilt.
- Web debug compilation passed without live Firebase values. This checks compilation only.

- The local demo web build compiled. The separate demo/check.js HTTP test passed against Auth, Functions and Firestore emulators, including password sign-in, access control, distance, actual 15-second expiration, QR renewal, duplicate rejection and closure. The Windows launcher and physical devices remain untested. See LOCAL_DEMO.md for rehearsal without billing.

## Before a live Firebase demonstration

Register the client apps, enable email/password, create the database, approve billing and deploy rules and the callable. Provision a teacher and assign a student to the same group. Verify real sign-in, GPS, camera, expiry, PDF printing and restart on two devices. Student GPS can be spoofed. The radius is a proximity check, not proof of presence. Review institutional privacy and retention requirements before using real records.
