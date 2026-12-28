import '../../../backend.dart';
import 'location_service.dart';

class QrSessionService {
  Future<String> startSession(String course, int? minutes, int? radius) async {
    final position = await LocationService().getCurrentLocation();
    final result = await api('start', {
      'id': course,
      'minutes': minutes,
      'radius': radius,
      'accuracy': position.accuracy,
      'lat': position.latitude,
      'lng': position.longitude,
    });
    return result['id'];
  }

  Future<Data> refresh(String id) => api('qr', {'id': id});
  Future<void> endSession(String id) async {
    await api('stop', {'id': id});
  }
}
