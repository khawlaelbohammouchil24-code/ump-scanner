import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/location_service.dart';
import '../services/qr_validation_service.dart';
import '../services/qr_session_manager.dart';
import '../../attendance/services/attendance_service.dart';
import '../services/classroom_location_config.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  final MobileScannerController scannerController = MobileScannerController();

  final LocationService locationService = LocationService();

  final QrValidationService qrValidationService = QrValidationService(
    QrSessionManager.instance,
  );

  final AttendanceService attendanceService = AttendanceService();

  bool isProcessing = false;
  bool hasScanned = false;
  bool attendanceRegistered = false;

  String message = 'Scan your teacher’s QR code';

  // Temporary ID until authentication is integrated.
  static const String studentId = 'student_001';

  Future<void> scanQr(String? qrData) async {
    if (qrData == null || isProcessing || hasScanned) return;

    setState(() {
      isProcessing = true;
      hasScanned = true;
      message = 'Validating QR code...';
    });

    try {
      await scannerController.stop();

      // 1. Validate the QR code.
      final isQrValid = qrValidationService.isQrValid(qrData);

      if (!isQrValid) {
        _showMessage('QR code expired or invalid. Scan again.');
        return;
      }

      // 2. Extract the session ID.
      final sessionId = qrData.split(':').first;

      if (sessionId.isEmpty) {
        _showMessage('Invalid session ID. Scan again.');
        return;
      }

      if (!mounted) return;

      setState(() {
        message = 'Checking your location...';
      });

      // 3. Get the student's location.
      final position = await locationService.getCurrentLocation();

      // 4. Check the classroom distance.
      final isNearby = locationService.isWithinClassroom(
        studentPosition: position,
        classroomLatitude: ClassroomLocationConfig.latitude,
        classroomLongitude: ClassroomLocationConfig.longitude,
        allowedRadius: ClassroomLocationConfig.allowedRadius,
      );
      if (!isNearby) {
        _showMessage('You are too far from the classroom.');
        return;
      }

      // 5. Register attendance.
      final registered = attendanceService.registerAttendance(
        studentId: studentId,
        sessionId: sessionId,
      );

      if (registered) {
        if (!mounted) return;

        setState(() {
          isProcessing = false;
          attendanceRegistered = true;
          message = 'Attendance registered successfully!';
        });

        // Keep the scanner stopped after successful registration.
        return;
      }

      _showMessage('You have already registered attendance.');
    } catch (e) {
      _showMessage('Error: $e');
    }
  }

  void _showMessage(String newMessage) {
    if (!mounted) return;

    setState(() {
      isProcessing = false;
      hasScanned = false;
      message = newMessage;
    });

    scannerController.start();
  }

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code'), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: MobileScanner(
              controller: scannerController,
              onDetect: (capture) {
                if (capture.barcodes.isEmpty) return;

                final value = capture.barcodes.first.rawValue;
                scanQr(value);
              },
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
