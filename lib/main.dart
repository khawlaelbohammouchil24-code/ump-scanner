import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'auth.dart';
import 'backend.dart';

import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final app = localDemo
      ? await Firebase.initializeApp(demoProjectId: 'demo-ump')
      : await Firebase.initializeApp(
          options: kIsWeb
              ? const FirebaseOptions(
                  apiKey: String.fromEnvironment('apiKey'),
                  appId: String.fromEnvironment('appId'),
                  messagingSenderId: String.fromEnvironment(
                    'messagingSenderId',
                  ),
                  projectId: String.fromEnvironment('projectId'),
                  authDomain: String.fromEnvironment('authDomain'),
                )
              : null,
        );
  await connectBackend(app);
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
      builder: (context, child) => localDemo
          ? Banner(
              message: 'LOCAL',
              location: BannerLocation.topStart,
              child: child,
            )
          : child!,
      home: const AuthGate(),
    );
  }
}
