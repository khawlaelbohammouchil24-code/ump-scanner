import 'qr_session_service.dart';

class QrValidationService {
  final QrSessionService qrSessionService;

  QrValidationService(this.qrSessionService);

  bool isQrValid(String? qrData) {
    return qrSessionService.isTokenValid(qrData);
  }
}
