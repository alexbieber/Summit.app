import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/location_providers.dart';
import '../../../core/maps/summit_map_categories.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/utils/map_launcher.dart';
import '../../../shared/widgets/event_cover_image.dart';
import '../../../shared/widgets/summit/summit_map_view.dart';
import 'summit_shell.dart';
import 'widgets/venue_map_sheet.dart';

/// Corporate venues map — fast load, Summit venue carousel & detail sheet.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  SummitMapVenue? _selected;
  bool _didInitialFit = false;

  static const _defaultCenter = LatLng(28.6139, 77.2090);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(discoverEventsProvider).valueOrNull == null) {
        ref.read(discoverEventsProvider.future);
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final venues = ref.watch(mapVenuesProvider);
    final discover = ref.watch(discoverEventsProvider);
    final userLoc = ref.watch(userLocationProvider);
    final userPoint = userLoc.position;
    final c = context.summitPalette;
    final city = ref.watch(selectedCityProvider);
    final isRefreshing = discover.isLoading && venues.isEmpty;

    final center = _mapCenter(venues, userPoint);
    final userLatLng = userPoint != null ? LatLng(userPoint.latitude, userPoint.longitude) : null;

    if (venues.isNotEmpty && !_didInitialFit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _fitVenues(venues, userPoint);
          _didInitialFit = true;
        }
      });
    }

    return SummitShell(
      currentIndex: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SummitMapView(
            mapController: _mapController,
            center: center,
            zoom: 11.5,
            mode: SummitMapMode.discovery,
            attributionCompact: true,
            userLocation: userLatLng,
            onTap: (_, __) => setState(() => _selected = null),
            markers: venues
                .map(
                  (v) => SummitMapMarkerData(
                    point: v.point,
                    category: v.primaryCategory,
                    venueName: v.name,
                    venueProgramCount: v.programCount,
                    selected: _selected?.id == v.id,
                    onTap: () => _selectVenue(v),
                  ),
                )
                .toList(),
          ),
          _MapHeader(
            venueCount: venues.length,
            city: city,
            isLoading: isRefreshing,
          ),
          if (venues.isEmpty && !discover.isLoading)
            _EmptyOverlay(
              onDiscover: () => context.go('/home'),
              onDemo: () async {
                await ref.read(authRepositoryProvider).signInDemo();
                ref.invalidate(discoverEventsProvider);
              },
            ),
          if (venues.isNotEmpty && _selected == null)
            _VenueCarousel(
              venues: venues,
              userPosition: userPoint,
              onVenueTap: (v) => _selectVenue(v, fly: true),
            ),
          SummitMapControls(
            bottomOffset: _selected != null ? 0 : (venues.isNotEmpty ? 146 : 24),
            onZoomIn: () => _zoomBy(1),
            onZoomOut: () => _zoomBy(-1),
            onLocate: () async {
              await ref.read(userLocationProvider.notifier).refreshOnce();
              if (!context.mounted) return;
              _centerOnUser(ref.read(userLocationProvider).position, venues);
            },
            onRefresh: () {
              ref.invalidate(discoverEventsProvider);
              ref.read(userLocationProvider.notifier).refreshOnce();
              setState(() {
                _didInitialFit = false;
                _selected = null;
              });
            },
          ),
          if (isRefreshing)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 72,
              left: 12,
              right: 12,
              child: LinearProgressIndicator(
                color: c.accent,
                backgroundColor: c.border,
                minHeight: 3,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          if (_selected != null)
            VenueMapSheet(
              venue: _selected!,
              userPosition: userPoint,
              onClose: () => setState(() => _selected = null),
              onDirections: () {
                openDirections(_selected!.point, label: _selected!.name);
              },
            ),
        ],
      ),
    );
  }

  void _selectVenue(SummitMapVenue v, {bool fly = false}) {
    setState(() => _selected = v);
    if (fly) {
      _mapController.move(v.point, (_mapController.camera.zoom).clamp(13, 16));
    }
  }

  void _zoomBy(double delta) {
    final z = (_mapController.camera.zoom + delta).clamp(4.0, 18.0);
    _mapController.move(_mapController.camera.center, z);
  }

  LatLng _mapCenter(List<SummitMapVenue> venues, Position? userPoint) {
    if (venues.isNotEmpty) {
      double lat = 0, lng = 0;
      for (final v in venues) {
        lat += v.point.latitude;
        lng += v.point.longitude;
      }
      return LatLng(lat / venues.length, lng / venues.length);
    }
    if (userPoint != null) return LatLng(userPoint.latitude, userPoint.longitude);
    return _defaultCenter;
  }

  void _fitVenues(List<SummitMapVenue> venues, Position? userPoint) {
    final points = venues.map((v) => v.point).toList();
    if (userPoint != null) {
      points.add(LatLng(userPoint.latitude, userPoint.longitude));
    }
    if (points.length == 1) {
      _mapController.move(points.first, 13.5);
      return;
    }
    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.fromLTRB(40, 110, 40, 200)),
    );
  }

  void _centerOnUser(Position? userPoint, List<SummitMapVenue> venues) {
    if (userPoint != null) {
      _mapController.move(LatLng(userPoint.latitude, userPoint.longitude), 14);
    } else {
      _fitVenues(venues, null);
    }
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.venueCount,
    required this.city,
    this.isLoading = false,
  });

  final int venueCount;
  final String city;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final top = MediaQuery.paddingOf(context).top + 8;
    return Positioned(
      top: top,
      left: 12,
      right: 12,
      child: Material(
        elevation: 4,
        shadowColor: Colors.black26,
        color: c.surfaceElevated.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.business_rounded, color: c.accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Venues on Summit', style: SummitText.titleFor(c).copyWith(fontSize: 17)),
                    const SizedBox(height: 2),
                    Text(
                      isLoading
                          ? 'Updating venues…'
                          : '$venueCount ${venueCount == 1 ? 'venue' : 'venues'} · ${city == 'Your city' ? 'Delhi NCR' : city}',
                      style: SummitText.captionFor(c),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal Summit venue cards above the tab bar.
class _VenueCarousel extends StatelessWidget {
  const _VenueCarousel({
    required this.venues,
    required this.userPosition,
    required this.onVenueTap,
  });

  final List<SummitMapVenue> venues;
  final Position? userPosition;
  final void Function(SummitMapVenue) onVenueTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final bottom = MediaQuery.paddingOf(context).bottom + 76;

    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom,
      height: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              'Venues near you',
              style: SummitText.labelFor(c).copyWith(
                color: c.textSecondary,
                fontSize: 11,
                height: 1.1,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: venues.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final v = venues[i];
                return SizedBox(
                  width: 200,
                  child: _VenueCard(
                    venue: v,
                    distance: v.distanceLabel(userPosition),
                    onTap: () => onVenueTap(v),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VenueCard extends ConsumerWidget {
  const _VenueCard({
    required this.venue,
    required this.distance,
    required this.onTap,
  });

  final SummitMapVenue venue;
  final String? distance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final catColor = SummitMapCategories.colorFor(venue.primaryCategory);
    final flagship = venue.flagshipEvent;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: double.infinity,
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              flex: 56,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  EventCoverImage(
                    event: flagship,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    fallback: Container(color: catColor.withValues(alpha: 0.2)),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${venue.programCount} program${venue.programCount == 1 ? '' : 's'}',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 44,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      venue.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SummitText.titleFor(c).copyWith(fontSize: 12, height: 1.1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      distance ?? venue.primaryCategory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SummitText.captionFor(c).copyWith(fontSize: 10, height: 1.1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOverlay extends StatelessWidget {
  const _EmptyOverlay({required this.onDiscover, required this.onDemo});

  final VoidCallback onDiscover;
  final VoidCallback onDemo;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return Center(
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: c.surfaceElevated.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.border),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.business_outlined, size: 52, color: c.textMuted),
            const SizedBox(height: 14),
            Text('No venues to show', style: SummitText.titleFor(c)),
            const SizedBox(height: 8),
            Text(
              'Programs need a venue with a map location. Try Demo mode for sample corporate venues.',
              textAlign: TextAlign.center,
              style: SummitText.captionFor(c),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onDemo,
              style: FilledButton.styleFrom(backgroundColor: c.accent),
              child: const Text('Load demo venues'),
            ),
            TextButton(onPressed: onDiscover, child: const Text('Browse programs')),
          ],
        ),
      ),
    );
  }
}
