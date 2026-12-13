import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/observer_location.dart';
import '../state/location_controller.dart';

/// Opens the frosted-glass Interactive Map & Observer Location Picker sheet.
Future<void> showLocationMapPickerSheet(BuildContext context) {
  final c = context.skykid;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Theme(
      data: Theme.of(context),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: c.glassFillStrong,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: c.glassBorder),
          ),
          child: const _LocationMapPickerContent(),
        ),
      ),
    ),
  );
}

class _LocationMapPickerContent extends StatefulWidget {
  const _LocationMapPickerContent();

  @override
  State<_LocationMapPickerContent> createState() =>
      _LocationMapPickerContentState();
}

class _LocationMapPickerContentState extends State<_LocationMapPickerContent> {
  late double _pickedLat;
  late double _pickedLon;
  late TextEditingController _latCtrl;
  late TextEditingController _lonCtrl;
  bool _egyptZoom = false;

  @override
  void initState() {
    super.initState();
    final loc = context.read<LocationController>();
    _pickedLat = loc.latitudeDeg;
    _pickedLon = loc.longitudeDeg;
    _latCtrl = TextEditingController(text: _pickedLat.toStringAsFixed(4));
    _lonCtrl = TextEditingController(text: _pickedLon.toStringAsFixed(4));
  }

  @override
  void dispose() {
    _latCtrl.dispose();
    _lonCtrl.dispose();
    super.dispose();
  }

  void _updateCoords(double lat, double lon) {
    setState(() {
      _pickedLat = lat.clamp(-85.0, 85.0);
      _pickedLon = lon.clamp(-180.0, 180.0);
      _latCtrl.text = _pickedLat.toStringAsFixed(4);
      _lonCtrl.text = _pickedLon.toStringAsFixed(4);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skykid;
    final locCtrl = context.watch<LocationController>();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        14,
        18,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: c.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Observer Location Map',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      'Your ground site on Earth — determines which stars & planets are above your horizon.',
                      style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Toggle World vs Egypt/MENA zoom
              InkWell(
                onTap: () => setState(() => _egyptZoom = !_egyptZoom),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _egyptZoom ? c.accentSoft : c.glassFill,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _egyptZoom ? c.accent : c.glassBorder,
                    ),
                  ),
                  child: Text(
                    _egyptZoom ? 'Egypt View' : 'World View',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _egyptZoom ? c.accent : c.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Interactive Vector Map Canvas (100% offline-safe)
          LayoutBuilder(
            builder: (context, constraints) {
              const mapHeight = 200.0;
              final mapWidth = constraints.maxWidth;
              return GestureDetector(
                onTapDown: (details) =>
                    _handleMapTap(details.localPosition, Size(mapWidth, mapHeight)),
                onPanUpdate: (details) =>
                    _handleMapTap(details.localPosition, Size(mapWidth, mapHeight)),
                child: Container(
                  height: mapHeight,
                  width: mapWidth,
                  decoration: BoxDecoration(
                    color: c.background.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.glassBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CustomPaint(
                    painter: _VectorMapPainter(
                      pickedLat: _pickedLat,
                      pickedLon: _pickedLon,
                      egyptZoom: _egyptZoom,
                      colors: c,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // Presets + GPS row
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: locCtrl.isFetchingGps
                    ? null
                    : () async {
                        await locCtrl.detectGpsLocation();
                        if (mounted) {
                          _updateCoords(
                            locCtrl.latitudeDeg,
                            locCtrl.longitudeDeg,
                          );
                        }
                      },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: c.glassBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(Icons.gps_fixed, size: 16, color: c.accent),
                label: Text(
                  locCtrl.isFetchingGps ? 'Locating…' : 'Use GPS',
                  style: TextStyle(fontSize: 12, color: c.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final p in ObserverLocation.presets) ...[
                        ActionChip(
                          label: Text(p.label, style: const TextStyle(fontSize: 11.5)),
                          onPressed: () {
                            _updateCoords(p.latitudeDeg, p.longitudeDeg);
                          },
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (locCtrl.errorMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              locCtrl.errorMessage!,
              style: TextStyle(fontSize: 11.5, color: c.warning),
            ),
          ],

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _latCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: true, decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Latitude (°)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null) {
                      setState(() => _pickedLat = parsed.clamp(-85.0, 85.0));
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _lonCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: true, decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Longitude (°)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null) {
                      setState(() => _pickedLon = parsed.clamp(-180.0, 180.0));
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: () {
                locCtrl.setManualLocation(_pickedLat, _pickedLon);
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.isDark ? const Color(0xFF070B14) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text(
                'Apply Map Location',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleMapTap(Offset pos, Size size) {
    final double minLon = _egyptZoom ? 22.0 : -180.0;
    final double maxLon = _egyptZoom ? 38.0 : 180.0;
    final double minLat = _egyptZoom ? 20.0 : -75.0;
    final double maxLat = _egyptZoom ? 34.0 : 80.0;

    final nx = (pos.dx / size.width).clamp(0.0, 1.0);
    final ny = (pos.dy / size.height).clamp(0.0, 1.0);

    final lon = minLon + nx * (maxLon - minLon);
    final lat = maxLat - ny * (maxLat - minLat);
    _updateCoords(lat, lon);
  }
}

class _VectorMapPainter extends CustomPainter {
  _VectorMapPainter({
    required this.pickedLat,
    required this.pickedLon,
    required this.egyptZoom,
    required this.colors,
  });

  final double pickedLat;
  final double pickedLon;
  final bool egyptZoom;
  final SkykidColors colors;

  double get _minLon => egyptZoom ? 22.0 : -180.0;
  double get _maxLon => egyptZoom ? 38.0 : 180.0;
  double get _minLat => egyptZoom ? 20.0 : -75.0;
  double get _maxLat => egyptZoom ? 34.0 : 80.0;

  Offset _toScreen(double lat, double lon, Size size) {
    final x = ((lon - _minLon) / (_maxLon - _minLon)) * size.width;
    final y = ((_maxLat - lat) / (_maxLat - _minLat)) * size.height;
    return Offset(x, y);
  }

  // Simplified continental & Egypt/Nile polygons in (lat, lon)
  static const List<List<List<double>>> _landPolygons = [
    // North America
    [[68,-165],[70,-130],[60,-95],[50,-55],[30,-81],[25,-80],[20,-90],[15,-85],[10,-78],[20,-105],[32,-117],[48,-125],[60,-150]],
    // South America
    [[11,-74],[10,-62],[0,-50],[-10,-35],[-23,-42],[-35,-58],[-55,-68],[-45,-75],[-18,-70],[-5,-81]],
    // Europe
    [[36,-9],[43,-9],[48,-4],[55,8],[60,5],[70,25],[65,40],[55,40],[45,35],[40,25],[38,15],[43,5],[37,-2]],
    // Africa
    [[35,-6],[37,10],[32,15],[31,32],[22,36],[12,44],[10,51],[0,42],[-15,40],[-34,20],[-20,13],[-5,12],[5,2],[5,-10],[15,-17],[28,-13]],
    // Asia
    [[42,28],[55,40],[70,65],[72,110],[66,170],[55,160],[40,140],[35,128],[22,114],[10,105],[2,103],[10,98],[20,90],[8,77],[22,69],[25,56],[30,48],[34,36]],
    // Australia
    [[-12,130],[-14,142],[-25,153],[-38,147],[-35,137],[-32,115],[-22,114]],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Graticule grid
    final gridPaint = Paint()
      ..color = colors.glassBorder.withValues(alpha: 0.45)
      ..strokeWidth = 0.7;

    final lonStep = egyptZoom ? 4.0 : 30.0;
    final latStep = egyptZoom ? 4.0 : 30.0;

    for (var lon = _minLon; lon <= _maxLon; lon += lonStep) {
      final p1 = _toScreen(_minLat, lon, size);
      final p2 = _toScreen(_maxLat, lon, size);
      canvas.drawLine(p1, p2, gridPaint);
    }
    for (var lat = _minLat; lat <= _maxLat; lat += latStep) {
      final p1 = _toScreen(lat, _minLon, size);
      final p2 = _toScreen(lat, _maxLon, size);
      canvas.drawLine(p1, p2, gridPaint);
    }

    // 2. Landmasses
    final landFill = Paint()
      ..color = colors.accent.withValues(alpha: colors.isDark ? 0.16 : 0.22);
    final landStroke = Paint()
      ..color = colors.accent.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final poly in _landPolygons) {
      final path = Path();
      for (var i = 0; i < poly.length; i++) {
        final pt = _toScreen(poly[i][0], poly[i][1], size);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, landFill);
      canvas.drawPath(path, landStroke);
    }

    // 3. Preset City Dots
    for (final p in ObserverLocation.presets) {
      if (p.longitudeDeg >= _minLon &&
          p.longitudeDeg <= _maxLon &&
          p.latitudeDeg >= _minLat &&
          p.latitudeDeg <= _maxLat) {
        final pt = _toScreen(p.latitudeDeg, p.longitudeDeg, size);
        canvas.drawCircle(
          pt,
          2.6,
          Paint()..color = colors.textSecondary.withValues(alpha: 0.7),
        );
      }
    }

    // 4. Picked Pin Crosshair
    final pin = _toScreen(pickedLat, pickedLon, size);
    canvas.drawLine(
      Offset(pin.dx, 0),
      Offset(pin.dx, size.height),
      Paint()..color = colors.accent.withValues(alpha: 0.35)..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(0, pin.dy),
      Offset(size.width, pin.dy),
      Paint()..color = colors.accent.withValues(alpha: 0.35)..strokeWidth = 1,
    );
    canvas.drawCircle(
      pin,
      11,
      Paint()..color = colors.accent.withValues(alpha: 0.24),
    );
    canvas.drawCircle(
      pin,
      4.8,
      Paint()..color = colors.accent,
    );
  }

  @override
  bool shouldRepaint(covariant _VectorMapPainter oldDelegate) {
    return oldDelegate.pickedLat != pickedLat ||
        oldDelegate.pickedLon != pickedLon ||
        oldDelegate.egyptZoom != egyptZoom ||
        oldDelegate.colors != colors;
  }
}
