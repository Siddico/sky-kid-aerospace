import 'package:aerospace/app/skykid_app.dart';
import 'package:aerospace/core/constants/ble_protocol.dart';
import 'package:aerospace/domain/entities/celestial_target.dart';
import 'package:aerospace/domain/entities/coordinates.dart';
import 'package:aerospace/domain/services/astronomy_engine.dart';
import 'package:aerospace/presentation/state/mount_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AstronomyEngine', () {
    test('normalizeDeg wraps negative and >=360 angles', () {
      expect(AstronomyEngine.normalizeDeg(-10), 350.0);
      expect(AstronomyEngine.normalizeDeg(370), 10.0);
      expect(AstronomyEngine.normalizeDeg(0), 0.0);
    });

    test('shortestAngleDelta finds shortest path across 0/360', () {
      expect(AstronomyEngine.shortestAngleDelta(350, 10), closeTo(20, 1e-6));
      expect(AstronomyEngine.shortestAngleDelta(10, 350), closeTo(-20, 1e-6));
    });

    test('equatorialToHorizontal returns valid bounded Alt/Az', () {
      final utc = DateTime.utc(2026, 12, 13, 20, 0, 0);
      const polaris = EquatorialCoords(raDeg: 37.95, decDeg: 89.264);
      final hz = AstronomyEngine.equatorialToHorizontal(
        eq: polaris,
        latitudeDeg: 30.0444,
        longitudeDeg: 31.2357,
        utcTime: utc,
      );
      expect(hz.altitudeDeg, inInclusiveRange(28.0, 32.0));
      expect(hz.azimuthDeg, inInclusiveRange(0.0, 360.0));
    });

    test('planetRaDec and moonRaDec return finite values', () {
      final utc = DateTime.utc(2026, 12, 13, 20, 0, 0);
      for (final key in ['ven', 'mar', 'jup', 'sat']) {
        final eq = AstronomyEngine.planetRaDec(key, utc);
        expect(eq.raDeg.isFinite, isTrue);
        expect(eq.decDeg.isFinite, isTrue);
      }
      final moon = AstronomyEngine.moonRaDec(utc);
      expect(moon.raDeg.isFinite, isTrue);
      expect(moon.decDeg.isFinite, isTrue);
    });
  });

  group('MountController corner cases', () {
    test('allows manual nudge after selecting a target and releases tracking', () async {
      final mount = MountController();
      addTearDown(mount.dispose);

      // Polaris is always visible from Cairo (lat ~30°)
      const polaris = CelestialTarget(
        id: 'polaris',
        name: 'Polaris',
        subtitle: 'North Star',
        category: TargetCategory.stars,
        magnitude: 1.98,
        fixedRaDeg: 37.95,
        fixedDecDeg: 89.264,
      );

      await mount.goToTarget(polaris);
      expect(mount.activeTarget?.id, 'polaris');

      final azBefore = mount.currentAzDeg;
      mount.nudge(10.0, 5.0);
      expect(mount.activeTarget, isNull); // Switched cleanly to manual
      expect(mount.currentAzDeg, closeTo((azBefore + 10.0) % 360, 1e-6));
    });
  });

  group('BleProtocol', () {
    test('buildTrackCommand formats exact ESP32 RX string', () {
      final utc = DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true);
      final cmd = BleProtocol.buildTrackCommand(
        raDeg: 83.82,
        decDeg: -5.39,
        latDeg: 30.0444,
        lonDeg: 31.2357,
        utcTime: utc,
      );
      expect(cmd, 'T,83.8200,-5.3900,30.0444,31.2357,1700000000');
    });
  });

  testWidgets('SkykidApp renders 2-tab glassy UI and opens Map picker', (tester) async {
    await tester.pumpWidget(const SkykidApp());
    await tester.pump();

    expect(find.text('SKYKID'), findsOneWidget);
    expect(find.text('Targets'), findsOneWidget);
    expect(find.text('3D Mount'), findsNWidgets(2));

    await tester.tap(find.text('Targets'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Moon'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);

    // Open interactive Map picker
    await tester.tap(find.text('Map'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Observer Location Map'), findsOneWidget);
    expect(find.text('Apply Map Location'), findsOneWidget);
  });
}
