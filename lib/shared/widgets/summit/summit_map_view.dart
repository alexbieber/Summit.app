import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/maps/summit_map_tiles.dart';
import '../../../core/models/api_models.dart';
import '../../../core/theme/summit_palette.dart';
import 'summit_event_map_pin.dart';
import 'summit_venue_map_pin.dart';

enum SummitMapMode { discovery, preview }

/// Reusable Summit map — layered open-source tiles (CARTO / OSM).
class SummitMapView extends StatelessWidget {
  const SummitMapView({
    super.key,
    this.mapController,
    required this.center,
    this.zoom = 12,
    this.markers = const [],
    this.userLocation,
    this.onTap,
    this.onPositionChanged,
    this.interactive = true,
    this.mode = SummitMapMode.discovery,
    this.showAttribution = true,
    this.attributionCompact = false,
  });

  final MapController? mapController;
  final LatLng center;
  final double zoom;
  final List<SummitMapMarkerData> markers;
  final LatLng? userLocation;
  final void Function(TapPosition, LatLng)? onTap;
  final void Function(MapCamera position, bool hasGesture)? onPositionChanged;
  final bool interactive;
  final SummitMapMode mode;
  final bool showAttribution;
  final bool attributionCompact;

  @override
  Widget build(BuildContext context) {
    final flags = interactive ? InteractiveFlag.all : InteractiveFlag.none;
    final tileLayers = mode == SummitMapMode.discovery
        ? SummitMapTiles.discoveryLayers(context)
        : [SummitMapTiles.previewLayer(context)];

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 4,
        maxZoom: 18,
        onTap: onTap,
        onPositionChanged: onPositionChanged,
        interactionOptions: InteractionOptions(flags: flags),
      ),
      children: [
        ...tileLayers,
        if (userLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: userLocation!,
                width: 56,
                height: 56,
                alignment: Alignment.center,
                child: const SummitUserLocationMarker(),
              ),
            ],
          ),
        if (markers.isNotEmpty)
          MarkerLayer(
            markers: markers.map((m) {
              final w = m.isVenuePin ? (m.selected ? 130.0 : 56.0) : (m.selected ? 120.0 : 100.0);
              final h = m.isVenuePin ? (m.selected ? 88.0 : 56.0) : (m.selected ? 72.0 : 62.0);
              return Marker(
                point: m.point,
                width: w,
                height: h,
                alignment: Alignment.topCenter,
                child: m.isVenuePin
                    ? SummitVenueMapPin(
                        selected: m.selected,
                        programCount: m.venueProgramCount ?? 1,
                        category: m.displayCategory,
                        venueName: m.selected ? m.venueName : null,
                        onTap: m.onTap,
                      )
                    : SummitEventMapPin(
                        selected: m.selected,
                        category: m.displayCategory,
                        priceLabel: m.displayPriceLabel,
                        onTap: m.onTap,
                      ),
              );
            }).toList(),
          ),
        if (showAttribution)
          ...SummitMapTiles.attribution(context, compact: attributionCompact),
      ],
    );
  }
}

class SummitMapMarkerData {
  const SummitMapMarkerData({
    required this.point,
    this.event,
    this.category,
    this.priceLabel,
    this.selected = false,
    this.onTap,
    this.venueName,
    this.venueProgramCount,
  });

  final LatLng point;
  final EventSummary? event;
  final String? category;
  final String? priceLabel;
  final bool selected;
  final VoidCallback? onTap;
  /// When set, renders a [SummitVenueMapPin] instead of an event pin.
  final String? venueName;
  final int? venueProgramCount;

  bool get isVenuePin => venueProgramCount != null;

  String? get displayCategory => category ?? event?.category;

  String? get displayPriceLabel {
    if (priceLabel != null) return priceLabel;
    final e = event;
    if (e == null) return null;
    if (e.isFree == true) return 'Free';
    final p = e.minPrice;
    if (p == null || p <= 0) return null;
    return '₹${p.round()}';
  }
}

/// @deprecated Use [SummitMapMarkerData].
typedef SummitMapMarker = SummitMapMarkerData;

/// @deprecated Use [SummitEventMapPin].
typedef SummitMapPin = SummitEventMapPin;

class SummitMapControls extends StatelessWidget {
  const SummitMapControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onLocate,
    this.onRefresh,
    this.bottomOffset = 16,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onLocate;
  final VoidCallback? onRefresh;
  final double bottomOffset;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return Positioned(
      right: 12,
      bottom: bottomOffset,
      child: Column(
        children: [
          _ControlButton(c: c, icon: Icons.add, onTap: onZoomIn),
          const SizedBox(height: 6),
          _ControlButton(c: c, icon: Icons.remove, onTap: onZoomOut),
          const SizedBox(height: 10),
          _ControlButton(c: c, icon: Icons.my_location_rounded, onTap: onLocate, filled: true),
          if (onRefresh != null) ...[
            const SizedBox(height: 6),
            _ControlButton(c: c, icon: Icons.refresh_rounded, onTap: onRefresh!),
          ],
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.c,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final SummitPalette c;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      shadowColor: Colors.black26,
      color: filled ? c.accent : c.surfaceElevated.withValues(alpha: 0.96),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.border.withValues(alpha: 0.8)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 22, color: filled ? Colors.white : c.textPrimary),
        ),
      ),
    );
  }
}
