import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../services/qr_session_service.dart';
import '../services/qr_session_manager.dart';

class GenerateQrScreen extends StatefulWidget {
  const GenerateQrScreen({super.key});

  @override
  State<GenerateQrScreen> createState() => _GenerateQrScreenState();
}

class _GenerateQrScreenState extends State<GenerateQrScreen> {
  final QrSessionService qrSessionService = QrSessionManager.instance;

  Timer? displayTimer;

  String? qrData;
  bool isSessionActive = false;

  int remainingSeconds = 15;
  Duration sessionDuration = Duration.zero;

  void startSession() {
    qrSessionService.startSession(
      onNewQr: (token) {
        if (!mounted) return;

        setState(() {
          qrData = token;
          remainingSeconds = 15;
        });
      },
    );

    setState(() {
      isSessionActive = true;
      sessionDuration = Duration.zero;
    });

    displayTimer?.cancel();

    displayTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || !isSessionActive) return;

      final startedAt = qrSessionService.sessionStartedAt;
      final generatedAt = qrSessionService.qrGeneratedAt;

      if (startedAt == null || generatedAt == null) return;

      final now = DateTime.now();

      setState(() {
        sessionDuration = now.difference(startedAt);

        final elapsed = now.difference(generatedAt).inMilliseconds;
        remainingSeconds = (15 - (elapsed / 1000).ceil()).clamp(0, 15);
      });
    });
  }

  void endSession() {
    qrSessionService.endSession();
    displayTimer?.cancel();

    setState(() {
      isSessionActive = false;
      qrData = null;
      remainingSeconds = 15;
      sessionDuration = Duration.zero;
    });
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return hours == '00' ? '$minutes:$seconds' : '$hours:$minutes:$seconds';
  }

  @override
  void dispose() {
    displayTimer?.cancel();
    qrSessionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Attendance'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code_2, size: 55, color: Colors.blue),
              const SizedBox(height: 12),
              const Text(
                'Teacher Session',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),

              if (isSessionActive && qrData != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    children: [
                      QrImageView(
                        data: qrData!,
                        version: QrVersions.auto,
                        size: 220,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Scan this QR code to register attendance',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'New QR code in: $remainingSeconds seconds',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Text(
                  'Session duration: ${formatDuration(sessionDuration)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: endSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Text('End Session'),
                  ),
                ),
              ] else ...[
                const Text('No active session', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: startSession,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Session'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
