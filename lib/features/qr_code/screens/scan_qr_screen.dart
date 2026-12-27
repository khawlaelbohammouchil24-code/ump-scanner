import '../../../backend.dart';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/location_service.dart';
import '../services/qr_validation_service.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  final MobileScannerController scannerController = MobileScannerController();

  final LocationService locationService = LocationService();

  final qrValidationService = QrValidationService();
  bool isProcessing = false;
  bool hasScanned = false;
  bool attendanceRegistered = false;

  String message = 'Scan your teacher’s QR code';

  Future<void> scanQr(String? qrData) async {
    if (qrData == null || isProcessing || hasScanned) return;

    setState(() {
      isProcessing = true;
      hasScanned = true;
      message = 'Validating QR code...';
    });

    try {
      await scannerController.stop();

      await qrValidationService.register(qrData, locationService);
      if (!mounted) return;

      setState(() {
        isProcessing = false;
        attendanceRegistered = true;
        message = 'Attendance registered successfully!';
      });
    } catch (e) {
      _showMessage(friendly(e));
    }
  }

  void _showMessage(String newMessage) {
    if (!mounted) return;

    setState(() {
      isProcessing = false;
      hasScanned = true;
      message = newMessage;
    });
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
      floatingActionButton: hasScanned && !isProcessing && !attendanceRegistered
          ? FloatingActionButton(
              onPressed: () async {
                setState(() {
                  hasScanned = false;
                  message = "Scan again";
                });
                try {
                  await scannerController.start();
                } catch (e) {
                  _showMessage(friendly(e));
                }
              },
              child: const Icon(Icons.refresh),
            )
          : null,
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
            flex: 2,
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
