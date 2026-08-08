// lib/services/location_service.dart
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<bool> isWithinCampus(double latitude, double longitude) async {
    // CUIB approximate coordinates (replace with real ones)
    const double cuibLat = 4.1550;
    const double cuibLng = 9.2900;
    const double radiusInMeters = 500; // 500m radius

    Position position = await getCurrentLocation();

    double distance = Geolocator.distanceBetween(
        cuibLat, cuibLng, position.latitude, position.longitude);

    return distance <= radiusInMeters;
  }
}
