enum TargetCategory {
  solarSystem('Solar System'),
  stars('Stars'),
  deepSky('Deep Sky');

  const TargetCategory(this.label);
  final String label;
}

class CelestialTarget {
  const CelestialTarget({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.magnitude,
    this.planetKey,
    this.isMoon = false,
    this.fixedRaDeg,
    this.fixedDecDeg,
  });

  final String id;
  final String name;
  final String subtitle;
  final TargetCategory category;
  final double magnitude;
  final String? planetKey;
  final bool isMoon;
  final double? fixedRaDeg;
  final double? fixedDecDeg;
}
