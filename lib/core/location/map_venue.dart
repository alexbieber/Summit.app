import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../discover/event_catalog.dart';
import '../models/api_models.dart';
import 'event_coordinates.dart';

/// A physical venue on the map — may host one or more corporate programs.
class SummitMapVenue {
  const SummitMapVenue({
    required this.id,
    required this.name,
    required this.address,
    required this.point,
    required this.events,
    this.city,
    this.area,
  });

  final String id;
  final String name;
  final String address;
  final String? city;
  final String? area;
  final LatLng point;
  final List<EventSummary> events;

  int get programCount => events.length;

  String? get coverImageUrl {
    for (final e in events) {
      final u = e.coverImageUrl;
      if (u != null && u.trim().isNotEmpty) return u;
    }
    return null;
  }

  String get primaryCategory {
    final counts = <String, int>{};
    for (final e in events) {
      final c = e.category;
      if (c != null && c.isNotEmpty) counts[c] = (counts[c] ?? 0) + 1;
    }
    if (counts.isEmpty) return 'Corporate';
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  String get fullAddress {
    final parts = <String>[];
    if (address.trim().isNotEmpty) parts.add(address);
    if (city != null && city!.trim().isNotEmpty) parts.add(city!);
    if (area != null && area!.trim().isNotEmpty) parts.add(area!);
    return parts.join(' · ');
  }

  String? distanceLabel(Position? user) {
    if (user == null) return null;
    final meters = Geolocator.distanceBetween(
      user.latitude,
      user.longitude,
      point.latitude,
      point.longitude,
    );
    if (meters < 1000) return '${meters.round()} m away';
    return '${(meters / 1000).toStringAsFixed(1)} km away';
  }

  EventSummary get flagshipEvent {
    final sorted = [...events]..sort((a, b) => (a.startAt ?? DateTime(2100)).compareTo(b.startAt ?? DateTime(2100)));
    return EventCatalog.enrichForDisplay(sorted.first);
  }
}

/// Builds map venues from events — **coordinates only** (no network geocoding).
abstract final class SummitMapVenueBuilder {
  static List<SummitMapVenue> fromEvents(List<EventSummary> events) {
    final buckets = <String, _VenueBucket>{};

    for (final raw in events) {
      final event = EventCatalog.enrichForDisplay(raw);
      final point = _pointFor(event);
      if (point == null) continue;

      final key = _venueKey(event, point);
      buckets.putIfAbsent(key, () => _VenueBucket(event, point)).events.add(event);
    }

    final venues = buckets.values.map((b) => b.toVenue()).toList();
    venues.sort((a, b) => a.name.compareTo(b.name));
    return venues;
  }

  static LatLng? _pointFor(EventSummary event) {
    final fromVenue = coordinatesFromVenue(event.venue);
    if (fromVenue != null) return fromVenue;
    final lat = event.venueLat;
    final lng = event.venueLng;
    if (lat != null && lng != null) return LatLng(lat, lng);
    return null;
  }

  static String _venueKey(EventSummary event, LatLng point) {
    final v = event.venue;
    final name = (v?['name'] as String? ?? event.venueLabel.split(',').first).trim().toLowerCase();
    if (name.isNotEmpty) return '${name}_${point.latitude.toStringAsFixed(4)}';
    return '${point.latitude.toStringAsFixed(4)}_${point.longitude.toStringAsFixed(4)}';
  }
}

class _VenueBucket {
  _VenueBucket(EventSummary seed, this.point) : events = [seed];

  final LatLng point;
  final List<EventSummary> events;

  SummitMapVenue toVenue() {
    final seed = events.first;
    final v = seed.venue;
    final name = (v?['name'] as String?)?.trim();
    final address = (v?['address'] as String?)?.trim() ?? '';
    final city = (v?['city'] as String?)?.trim();
    final area = (v?['area'] as String?)?.trim();

    return SummitMapVenue(
      id: SummitMapVenueBuilder._venueKey(seed, point),
      name: name?.isNotEmpty == true ? name! : seed.venueLabel.split(',').first.trim(),
      address: address.isNotEmpty ? address : seed.venueLabel,
      city: city,
      area: area,
      point: point,
      events: List.unmodifiable(events),
    );
  }
}
