import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/kartora_theme.dart';

class OsmCoord {
  const OsmCoord(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

double kartoraDistanceKm(OsmCoord a, OsmCoord b) {
  const earthRadiusKm = 6371.0;
  final dLat = _degToRad(b.latitude - a.latitude);
  final dLng = _degToRad(b.longitude - a.longitude);
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final h = sinLat * sinLat +
      math.cos(_degToRad(a.latitude)) * math.cos(_degToRad(b.latitude)) * sinLng * sinLng;
  return 2 * earthRadiusKm * math.atan2(math.sqrt(h), math.sqrt(1 - h));
}

double _degToRad(double deg) => deg * (math.pi / 180.0);

class KartoraOsmMap extends StatefulWidget {
  const KartoraOsmMap({
    super.key,
    required this.pickup,
    required this.destination,
    this.rider,
    this.height = 280,
    this.initialZoom = 14,
  });

  final OsmCoord pickup;
  final OsmCoord destination;
  final OsmCoord? rider;
  final double height;
  final int initialZoom;

  @override
  State<KartoraOsmMap> createState() => _KartoraOsmMapState();
}

class _KartoraOsmMapState extends State<KartoraOsmMap> {
  static const double _tileSize = 256.0;

  late int _zoom;
  late double _centerLat;
  late double _centerLng;

  @override
  void initState() {
    super.initState();
    _zoom = widget.initialZoom.clamp(11, 17);
    _resetCenter();
  }

  @override
  void didUpdateWidget(covariant KartoraOsmMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rider?.latitude != widget.rider?.latitude ||
        oldWidget.rider?.longitude != widget.rider?.longitude) {
      final focus = widget.rider ?? widget.destination;
      _centerLat = (focus.latitude + widget.destination.latitude) / 2;
      _centerLng = (focus.longitude + widget.destination.longitude) / 2;
    }
  }

  void _resetCenter() {
    final active = widget.rider ?? widget.pickup;
    _centerLat = (active.latitude + widget.destination.latitude) / 2;
    _centerLng = (active.longitude + widget.destination.longitude) / 2;
  }

  Offset _latLngToWorldPixel(double lat, double lng, int zoom) {
    final n = math.pow(2.0, zoom) * _tileSize;
    final x = ((lng + 180.0) / 360.0) * n;
    final latRad = _degToRad(lat.clamp(-85.0511, 85.0511));
    final y = (1.0 - math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) / 2.0 * n;
    return Offset(x, y);
  }

  void _panByPixels(Offset delta) {
    final n = math.pow(2.0, _zoom) * _tileSize;
    final centerPx = _latLngToWorldPixel(_centerLat, _centerLng, _zoom);
    final nextPx = centerPx - delta;
    final lng = (nextPx.dx / n) * 360.0 - 180.0;
    final mercN = math.pi - (2.0 * math.pi * nextPx.dy) / n;
    final lat = (180.0 / math.pi) * math.atan(0.5 * (math.exp(mercN) - math.exp(-mercN)));
    setState(() {
      _centerLat = lat.clamp(-85.0, 85.0);
      _centerLng = lng.clamp(-180.0, 180.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final focus = widget.rider ?? widget.pickup;
    final kmLeft = kartoraDistanceKm(focus, widget.destination);
    final etaMins = math.max(2, (kmLeft * 3.5).round());

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.subtle,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final centerWorld = _latLngToWorldPixel(_centerLat, _centerLng, _zoom);
              final topLeftWorld = centerWorld - Offset(width / 2, height / 2);

              final maxTile = 1 << _zoom;
              final startTileX = (topLeftWorld.dx / _tileSize).floor();
              final endTileX = ((topLeftWorld.dx + width) / _tileSize).floor();
              final startTileY = (topLeftWorld.dy / _tileSize).floor().clamp(0, maxTile - 1);
              final endTileY = ((topLeftWorld.dy + height) / _tileSize).floor().clamp(0, maxTile - 1);

              Offset toScreen(OsmCoord coord) =>
                  _latLngToWorldPixel(coord.latitude, coord.longitude, _zoom) - topLeftWorld;

              final pickupPos = toScreen(widget.pickup);
              final dropPos = toScreen(widget.destination);
              final riderPos = widget.rider == null ? null : toScreen(widget.rider!);

              final tiles = <Widget>[];
              for (var tx = startTileX; tx <= endTileX; tx++) {
                final wrappedX = ((tx % maxTile) + maxTile) % maxTile;
                for (var ty = startTileY; ty <= endTileY; ty++) {
                  final left = tx * _tileSize - topLeftWorld.dx;
                  final top = ty * _tileSize - topLeftWorld.dy;
                  tiles.add(
                    Positioned(
                      left: left,
                      top: top,
                      width: _tileSize,
                      height: _tileSize,
                      child: Image.network(
                        'https://tile.openstreetmap.org/$_zoom/$wrappedX/$ty.png',
                        width: _tileSize,
                        height: _tileSize,
                        fit: BoxFit.cover,
                        headers: const {'User-Agent': 'KartoraDeliveryTracker/1.2'},
                        errorBuilder: (_, _, _) => DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.subtle,
                            border: Border.all(color: t.line.withValues(alpha: 0.45), width: 0.5),
                          ),
                        ),
                      ),
                    ),
                  );
                }
              }

              return GestureDetector(
                onPanUpdate: (details) => _panByPixels(details.delta),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    ...tiles,
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _OsmRoutePainter(
                          pickup: pickupPos,
                          rider: riderPos,
                          destination: dropPos,
                          routeColor: t.brand,
                          completedColor: t.inkMuted,
                        ),
                      ),
                    ),
                    _markerAt(pickupPos, Icons.storefront, t.ink, 'Hub'),
                    _markerAt(dropPos, Icons.location_on, t.danger, 'Drop'),
                    if (riderPos != null) _markerAt(riderPos, Icons.local_shipping, t.brand, 'Rider'),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: t.surface.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: t.line),
                        ),
                        child: Text(
                          '${kmLeft.toStringAsFixed(1)} km away · ~$etaMins min ETA',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.ink),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Zoom in',
                            onPressed: _zoom < 17 ? () => setState(() => _zoom++) : null,
                            icon: Icon(Icons.add, size: 20, color: t.ink),
                            style: IconButton.styleFrom(backgroundColor: Colors.transparent),
                            visualDensity: VisualDensity.compact,
                          ),
                          IconButton(
                            tooltip: 'Zoom out',
                            onPressed: _zoom > 11 ? () => setState(() => _zoom--) : null,
                            icon: Icon(Icons.remove, size: 20, color: t.ink),
                            style: IconButton.styleFrom(backgroundColor: Colors.transparent),
                            visualDensity: VisualDensity.compact,
                          ),
                          IconButton(
                            tooltip: 'Center route',
                            onPressed: () => setState(_resetCenter),
                            icon: Icon(Icons.my_location, size: 18, color: t.brand),
                            style: IconButton.styleFrom(backgroundColor: Colors.transparent),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.surface.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '© OpenStreetMap contributors',
                          style: TextStyle(fontSize: 10, color: t.inkSecondary),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _markerAt(Offset pos, IconData icon, Color color, String label) {
    return Positioned(
      left: pos.dx - 18,
      top: pos.dy - 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 26),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _OsmRoutePainter extends CustomPainter {
  const _OsmRoutePainter({
    required this.pickup,
    required this.rider,
    required this.destination,
    required this.routeColor,
    required this.completedColor,
  });

  final Offset pickup;
  final Offset? rider;
  final Offset destination;
  final Color routeColor;
  final Color completedColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (rider != null) {
      final donePaint = Paint()
        ..color = completedColor.withValues(alpha: 0.7)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(pickup, rider!, donePaint);

      final remainingPaint = Paint()
        ..color = routeColor
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(rider!, destination, remainingPaint);
    } else {
      final routePaint = Paint()
        ..color = routeColor
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(pickup, destination, routePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OsmRoutePainter oldDelegate) =>
      oldDelegate.pickup != pickup ||
      oldDelegate.rider != rider ||
      oldDelegate.destination != destination;
}
