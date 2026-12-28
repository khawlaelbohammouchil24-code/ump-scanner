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

  String message = 'Scannez le QR de votre enseignant';

  Future<void> scanQr(String? qrData) async {
    if (qrData == null || isProcessing || hasScanned) return;

    setState(() {
      isProcessing = true;
      hasScanned = true;
      message = 'Validation en cours…';
    });

    try {
      await scannerController.stop();

      await qrValidationService.register(qrData, locationService);
      if (!mounted) return;

      setState(() {
        isProcessing = false;
        attendanceRegistered = true;
        message = 'Présence enregistrée !';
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
      appBar: AppBar(title: const Text('Scanner un QR'), centerTitle: true),
      floatingActionButton: hasScanned && !isProcessing && !attendanceRegistered
          ? FloatingActionButton(
              onPressed: () async {
                setState(() {
                  hasScanned = false;
                  message = "Réessayer";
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
              errorBuilder: (context, error) => const Center(
                child: Text(
                  'Caméra indisponible. Autorisez la caméra dans les paramètres, puis rouvrez le scanner.',
                ),
              ),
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
                    color: Color(0xFF1B2C49),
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
