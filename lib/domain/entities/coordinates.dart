/// Equatorial sky coordinates in degrees.
class EquatorialCoords {
  const EquatorialCoords({required this.raDeg, required this.decDeg});

  final double raDeg;
  final double decDeg;
}

/// Topocentric horizontal coordinates in degrees.
class HorizontalCoords {
  const HorizontalCoords({required this.azimuthDeg, required this.altitudeDeg});

  /// 0° = North, 90° = East, 180° = South, 270° = West
  final double azimuthDeg;

  /// -90° to +90° (0° = horizon, 90° = zenith)
  final double altitudeDeg;

  bool get isAboveHorizon => altitudeDeg > 0.0;
}
