import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/event_coordinates.dart';
import '../../../core/maps/summit_map_tiles.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import 'summit_map_view.dart';

/// Tap-to-pin map for picking venue coordinates (Summit-style).
class SummitMapPicker extends StatefulWidget {
  const SummitMapPicker({
    super.key,
    this.initial,
    this.height = 200,
    this.onChanged,
  });

  final LatLng? initial;
  final double height;
  final ValueChanged<LatLng>? onChanged;

  @override
  State<SummitMapPicker> createState() => _SummitMapPickerState();
}

class _SummitMapPickerState extends State<SummitMapPicker> {
  late LatLng _point;
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _point = widget.initial ?? const LatLng(28.6139, 77.2090);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            SummitMapView(
              mapController: _mapController,
              center: _point,
              zoom: 14,
              mode: SummitMapMode.preview,
              showAttribution: false,
              onTap: (_, point) {
                setState(() => _point = point);
                widget.onChanged?.call(point);
              },
              markers: [
                SummitMapMarkerData(
                  point: _point,
                  selected: true,
                  category: 'Music',
                ),
              ],
            ),
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: c.surfaceElevated.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  'Tap map to set venue pin',
                  style: SummitText.captionFor(c).copyWith(fontSize: 11),
                ),
              ),
            ),
            Positioned(
              left: 4,
              bottom: 4,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.85,
                  child: SizedBox(
                    width: 140,
                    height: 24,
                    child: Stack(children: SummitMapTiles.attribution(context, compact: true)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small static map preview with optional directions.
class SummitMapPreview extends StatelessWidget {
  const SummitMapPreview({
    super.key,
    required this.point,
    this.height = 160,
    this.onDirections,
    this.category,
  });

  final LatLng point;
  final double height;
  final VoidCallback? onDirections;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          SizedBox(
            height: height,
            width: double.infinity,
            child: SummitMapView(
              center: point,
              zoom: 15,
              mode: SummitMapMode.preview,
              interactive: false,
              attributionCompact: true,
              markers: [
                SummitMapMarkerData(
                  point: point,
                  selected: true,
                  category: category,
                ),
              ],
            ),
          ),
          if (onDirections != null)
            Positioned(
              right: 12,
              bottom: 12,
              child: FilledButton.icon(
                onPressed: onDirections,
                style: FilledButton.styleFrom(
                  backgroundColor: c.accent,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.directions, size: 18),
                label: const Text('Directions'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Geocode address string and return coordinates.
Future<LatLng?> geocodeVenueAddress({
  required String venueName,
  required String address,
  required String city,
  required String zip,
}) async {
  final parts = [venueName, address, city, zip].where((s) => s.trim().isNotEmpty);
  return geocodeAddress(parts.join(', '));
}
