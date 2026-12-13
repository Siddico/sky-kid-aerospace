import 'package:geolocator/geolocator.dart';

import '../../domain/entities/observer_location.dart';

class LocationResult {
  const LocationResult({this.location, this.errorMessage});
  final ObserverLocation? location;
  final String? errorMessage;
}

class LocationRepository {
  Future<LocationResult> fetchCurrentGps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationResult(
          errorMessage: 'Location services are disabled on this device.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          errorMessage: 'Location permission denied.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      return LocationResult(
        location: ObserverLocation(
          latitudeDeg: pos.latitude,
          longitudeDeg: pos.longitude,
          label:
              'GPS (${pos.latitude.toStringAsFixed(2)}°, ${pos.longitude.toStringAsFixed(2)}°)',
        ),
      );
    } catch (_) {
      return const LocationResult(
        errorMessage: 'Could not acquire GPS fix indoors. Pick on map or use preset.',
      );
    }
  }
}
