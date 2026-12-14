import 'package:geolocator/geolocator.dart';
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';

class LocationService {
  Future<Coordinates?> getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return null;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return Coordinates(position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }
}
