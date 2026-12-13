class ObserverLocation {
  const ObserverLocation({
    required this.latitudeDeg,
    required this.longitudeDeg,
    required this.label,
  });

  final double latitudeDeg;
  final double longitudeDeg;
  final String label;

  static const ObserverLocation defaultCairo = ObserverLocation(
    latitudeDeg: 30.0444,
    longitudeDeg: 31.2357,
    label: 'Cairo, Egypt',
  );

  static const List<ObserverLocation> presets = [
    ObserverLocation(latitudeDeg: 30.0444, longitudeDeg: 31.2357, label: 'Cairo, Egypt'),
    ObserverLocation(latitudeDeg: 29.0661, longitudeDeg: 31.0994, label: 'Beni Suef (Nav. Science)'),
    ObserverLocation(latitudeDeg: 31.2001, longitudeDeg: 29.9187, label: 'Alexandria, Egypt'),
    ObserverLocation(latitudeDeg: 51.4769, longitudeDeg: 0.0005, label: 'Greenwich, UK'),
    ObserverLocation(latitudeDeg: 19.8207, longitudeDeg: -155.4681, label: 'Mauna Kea, Hawaii'),
  ];
}
