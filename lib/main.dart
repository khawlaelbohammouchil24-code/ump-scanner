import 'package:flutter/material.dart';

import 'features/qr_code/screens/generate_qr_screen.dart';

void main() {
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
      home: const GenerateQrScreen(),
    );
  }
}
