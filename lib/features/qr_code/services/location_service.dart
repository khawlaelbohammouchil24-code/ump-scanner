import 'package:geolocator/geolocator.dart';

class LocationService {
  // Maximum acceptable GPS accuracy in meters.
  static const double maximumAccuracy = 50;

  // Maximum age of an accepted GPS location.
  static const int maximumLocationAgeSeconds = 30;

  // Get the student's current location.
  Future<Position> getCurrentLocation() async {
    // 1. Check whether GPS is enabled.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Please enable your GPS.');
    }

    // 2. Check location permission.
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission permanently denied. '
        'Please enable it in settings.',
      );
    }

    // 3. Request a high-accuracy location with a timeout.
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    // 4. Check whether the location reading is recent.
    final locationAge = DateTime.now().difference(position.timestamp);

    if (locationAge.isNegative ||
        locationAge.inSeconds > maximumLocationAgeSeconds) {
      throw Exception('Your GPS location is outdated. Please try again.');
    }

    // 5. Check GPS accuracy.
    if (position.accuracy > maximumAccuracy) {
      throw Exception(
        'GPS signal is not accurate enough. '
        'Please try again in an open area.',
      );
    }

    return position;
  }

  // Calculate distance from the classroom.
  double calculateDistance({
    required Position studentPosition,
    required double classroomLatitude,
    required double classroomLongitude,
  }) {
    return Geolocator.distanceBetween(
      studentPosition.latitude,
      studentPosition.longitude,
      classroomLatitude,
      classroomLongitude,
    );
  }

  // Check whether the student is within the classroom radius.
  bool isWithinClassroom({
    required Position studentPosition,
    required double classroomLatitude,
    required double classroomLongitude,
    double allowedRadius = 100,
  }) {
    final distance = calculateDistance(
      studentPosition: studentPosition,
      classroomLatitude: classroomLatitude,
      classroomLongitude: classroomLongitude,
    );

    return distance <= allowedRadius;
  }
}
