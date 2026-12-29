import '../../../backend.dart';
import 'location_service.dart';

class QrValidationService {
  static bool hasValidFormat(String qr) =>
      RegExp(r'^[A-Za-z0-9]{20}:[a-f0-9]{48}$').hasMatch(qr);
  Future<void> register(String qr, LocationService location) async {
    if (!hasValidFormat(qr)) throw Exception('Invalid QR code.');
    final position = await location.getCurrentLocation();
    final parts = qr.split(':');
    await api('scan', {
      'id': parts.first,
      'value': parts.last,
      'accuracy': position.accuracy,
      'lat': position.latitude,
      'lng': position.longitude,
    });
  }
}
