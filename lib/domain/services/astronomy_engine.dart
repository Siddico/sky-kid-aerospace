import 'dart:math' as math;

import '../entities/celestial_target.dart';
import '../entities/coordinates.dart';

/// Pure-Dart astronomy engine:
/// Keplerian orbital elements -> Equatorial (RA/Dec) -> Topocentric Horizontal (Alt/Az).
class AstronomyEngine {
  const AstronomyEngine._();

  static const double _deg2Rad = math.pi / 180.0;
  static const double _rad2Deg = 180.0 / math.pi;

  static double normalizeDeg(double angle) {
    final m = angle % 360.0;
    return m < 0 ? m + 360.0 : m;
  }

  /// Shortest signed angular difference in degrees in [-180, +180).
  static double shortestAngleDelta(double fromDeg, double toDeg) {
    return ((toDeg - fromDeg + 540.0) % 360.0) - 180.0;
  }

  static double julianDay(DateTime utcTime) {
    return utcTime.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5;
  }

  static double localSiderealTimeDeg(DateTime utcTime, double longitudeDeg) {
    final jd = julianDay(utcTime);
    return normalizeDeg(
      280.46061837 + 360.98564736629 * (jd - 2451545.0) + longitudeDeg,
    );
  }

  static EquatorialCoords getEquatorial(
    CelestialTarget target,
    DateTime utcTime,
  ) {
    if (target.isMoon) return moonRaDec(utcTime);
    if (target.planetKey != null) return planetRaDec(target.planetKey!, utcTime);
    return EquatorialCoords(
      raDeg: target.fixedRaDeg ?? 0.0,
      decDeg: target.fixedDecDeg ?? 0.0,
    );
  }

  static HorizontalCoords getHorizontal({
    required CelestialTarget target,
    required double latitudeDeg,
    required double longitudeDeg,
    required DateTime utcTime,
  }) {
    return equatorialToHorizontal(
      eq: getEquatorial(target, utcTime),
      latitudeDeg: latitudeDeg,
      longitudeDeg: longitudeDeg,
      utcTime: utcTime,
    );
  }

  static HorizontalCoords equatorialToHorizontal({
    required EquatorialCoords eq,
    required double latitudeDeg,
    required double longitudeDeg,
    required DateTime utcTime,
  }) {
    final lstDeg = localSiderealTimeDeg(utcTime, longitudeDeg);
    final ha = (lstDeg - eq.raDeg) * _deg2Rad;
    final dec = eq.decDeg * _deg2Rad;
    final lat = latitudeDeg.clamp(-89.999, 89.999) * _deg2Rad;

    final sinAlt = (math.sin(dec) * math.sin(lat) +
            math.cos(dec) * math.cos(lat) * math.cos(ha))
        .clamp(-1.0, 1.0);
    final altDeg = math.asin(sinAlt) * _rad2Deg;

    final y = math.sin(ha);
    final x = math.cos(ha) * math.sin(lat) - math.tan(dec) * math.cos(lat);
    final azDeg = normalizeDeg(math.atan2(y, x) * _rad2Deg + 180.0);

    return HorizontalCoords(azimuthDeg: azDeg, altitudeDeg: altDeg);
  }

  static const Map<String, List<double>> _orbitalElements = {
    'sun': [0, 0, 0, 0, 282.9404, 4.70935e-5, 1, 0, 0.016709, -1.151e-9, 356.0470, 0.9856002585],
    'ven': [76.6799, 2.4659e-5, 3.3946, 2.75e-8, 54.8910, 1.38374e-5, 0.72333, 0, 0.006773, -1.302e-9, 48.0052, 1.6021302244],
    'mar': [49.5574, 2.11081e-5, 1.8497, -1.78e-8, 286.5016, 2.92961e-5, 1.523688, 0, 0.093405, 2.516e-9, 18.6021, 0.5240207766],
    'jup': [100.4542, 2.76854e-5, 1.303, -1.557e-7, 273.8777, 1.64505e-5, 5.20256, 0, 0.048498, 4.469e-9, 19.895, 0.0830853001],
    'sat': [113.6634, 2.3898e-5, 2.4886, -1.081e-7, 339.3939, 2.97661e-5, 9.55475, 0, 0.055546, -9.499e-9, 316.967, 0.0334442282],
  };

  static List<double> _kepler(List<double> e, double d) {
    final n = (e[0] + e[1] * d) * _deg2Rad;
    final i = (e[2] + e[3] * d) * _deg2Rad;
    final w = (e[4] + e[5] * d) * _deg2Rad;
    final a = e[6];
    final ec = e[8] + e[9] * d;
    final m = (e[10] + e[11] * d) * _deg2Rad;

    var E = m + ec * math.sin(m) * (1.0 + ec * math.cos(m));
    for (var k = 0; k < 6; k++) {
      E -= (E - ec * math.sin(E) - m) / (1.0 - ec * math.cos(E));
    }

    final xv = a * (math.cos(E) - ec);
    final yv = a * math.sqrt(math.max(0.0, 1.0 - ec * ec)) * math.sin(E);
    final v = math.atan2(yv, xv);
    final r = math.sqrt(xv * xv + yv * yv);
    final u = v + w;

    return [
      r * (math.cos(n) * math.cos(u) - math.sin(n) * math.sin(u) * math.cos(i)),
      r * (math.sin(n) * math.cos(u) + math.cos(n) * math.sin(u) * math.cos(i)),
      r * math.sin(u) * math.sin(i),
      r,
      u,
    ];
  }

  static EquatorialCoords planetRaDec(String planetKey, DateTime utcTime) {
    final jd = julianDay(utcTime);
    final d = jd - 2451543.5;
    final s = _kepler(_orbitalElements['sun']!, d);
    final sx = s[3] * math.cos(s[4]);
    final sy = s[3] * math.sin(s[4]);

    final p = _kepler(_orbitalElements[planetKey]!, d);
    final x = p[0] + sx;
    final y = p[1] + sy;
    final z = p[2];
    final ecl = (23.4393 - 3.563e-7 * d) * _deg2Rad;

    final ye = y * math.cos(ecl) - z * math.sin(ecl);
    final ze = y * math.sin(ecl) + z * math.cos(ecl);

    final ra = normalizeDeg(math.atan2(ye, x) * _rad2Deg);
    final dec = math.atan2(ze, math.sqrt(x * x + ye * ye)) * _rad2Deg;
    return EquatorialCoords(raDeg: ra, decDeg: dec);
  }

  static EquatorialCoords moonRaDec(DateTime utcTime) {
    final jd = julianDay(utcTime);
    final d = jd - 2451543.5;

    final n = normalizeDeg(125.1228 - 0.0529538083 * d) * _deg2Rad;
    const i = 5.1454 * _deg2Rad;
    final w = normalizeDeg(318.0634 + 0.1643573223 * d) * _deg2Rad;
    const a = 60.2666;
    const ec = 0.054900;
    final m = normalizeDeg(115.3654 + 13.0649929509 * d) * _deg2Rad;

    var E = m + ec * math.sin(m) * (1.0 + ec * math.cos(m));
    for (var k = 0; k < 6; k++) {
      E -= (E - ec * math.sin(E) - m) / (1.0 - ec * math.cos(E));
    }

    final xv = a * (math.cos(E) - ec);
    final yv = a * math.sqrt(1.0 - ec * ec) * math.sin(E);
    final v = math.atan2(yv, xv);
    final r = math.sqrt(xv * xv + yv * yv);
    final u = v + w;

    final xh = r * (math.cos(n) * math.cos(u) - math.sin(n) * math.sin(u) * math.cos(i));
    final yh = r * (math.sin(n) * math.cos(u) + math.cos(n) * math.sin(u) * math.cos(i));
    final zh = r * math.sin(u) * math.sin(i);

    final ecl = (23.4393 - 3.563e-7 * d) * _deg2Rad;
    final xe = xh;
    final ye = yh * math.cos(ecl) - zh * math.sin(ecl);
    final ze = yh * math.sin(ecl) + zh * math.cos(ecl);

    final ra = normalizeDeg(math.atan2(ye, xe) * _rad2Deg);
    final dec = math.atan2(ze, math.sqrt(xe * xe + ye * ye)) * _rad2Deg;
    return EquatorialCoords(raDeg: ra, decDeg: dec);
  }

  static String formatDeg(double deg, {int decimals = 1}) {
    return '${deg.toStringAsFixed(decimals)}°';
  }

  static String formatRaHms(double raDeg) {
    final totalHours = normalizeDeg(raDeg) / 15.0;
    final h = totalHours.floor();
    final m = ((totalHours - h) * 60.0).floor();
    return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m';
  }

  static String formatDecDms(double decDeg) {
    final sign = decDeg >= 0 ? '+' : '-';
    final abs = decDeg.abs();
    final d = abs.floor();
    final m = ((abs - d) * 60.0).floor();
    return '$sign${d.toString().padLeft(2, '0')}° ${m.toString().padLeft(2, '0')}\'';
  }

  static String cardinalDirection(double azDeg) {
    const dirs = [
      'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW',
    ];
    final idx = ((normalizeDeg(azDeg) + 11.25) / 22.5).floor() % 16;
    return dirs[idx];
  }
}
