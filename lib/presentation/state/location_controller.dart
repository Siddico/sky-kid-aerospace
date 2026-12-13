import 'package:flutter/foundation.dart';

import '../../data/repositories/location_repository.dart';
import '../../domain/entities/observer_location.dart';

class LocationController extends ChangeNotifier {
  LocationController({LocationRepository? repository})
      : _repository = repository ?? LocationRepository();

  final LocationRepository _repository;

  ObserverLocation _location = ObserverLocation.defaultCairo;
  bool _isFetchingGps = false;
  String? _errorMessage;

  ObserverLocation get location => _location;
  double get latitudeDeg => _location.latitudeDeg;
  double get longitudeDeg => _location.longitudeDeg;
  String get locationLabel => _location.label;
  bool get isFetchingGps => _isFetchingGps;
  String? get errorMessage => _errorMessage;

  void setManualLocation(double lat, double lon, {String? label}) {
    final clampedLat = lat.clamp(-90.0, 90.0);
    final clampedLon = lon.clamp(-180.0, 180.0);
    _location = ObserverLocation(
      latitudeDeg: clampedLat,
      longitudeDeg: clampedLon,
      label: label ??
          'Pinned Site (${clampedLat.toStringAsFixed(2)}°, ${clampedLon.toStringAsFixed(2)}°)',
    );
    _errorMessage = null;
    notifyListeners();
  }

  void applyPreset(ObserverLocation preset) {
    _location = preset;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> detectGpsLocation() async {
    _isFetchingGps = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _repository.fetchCurrentGps();
    if (res.location != null) {
      _location = res.location!;
    } else {
      _errorMessage = res.errorMessage;
    }

    _isFetchingGps = false;
    notifyListeners();
  }
}
