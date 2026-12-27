import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'auth.dart';

import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: kIsWeb
        ? const FirebaseOptions(
            apiKey: String.fromEnvironment('apiKey'),
            appId: String.fromEnvironment('appId'),
            messagingSenderId: String.fromEnvironment('messagingSenderId'),
            projectId: String.fromEnvironment('projectId'),
            authDomain: String.fromEnvironment('authDomain'),
          )
        : null,
  );
  runApp(const QRAttendanceApp());
}

class QRAttendanceApp extends StatelessWidget {
  const QRAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QR Attendance',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
