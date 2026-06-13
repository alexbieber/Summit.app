import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../demo/demo_events.dart';
import '../models/api_models.dart';
import '../providers/app_providers.dart';
import 'event_coordinates.dart';
import 'map_venue.dart';

export 'map_venue.dart';
export 'user_location_notifier.dart';

const _cityKey = 'summit_selected_city';

final selectedCityProvider = StateNotifierProvider<SelectedCityNotifier, String>((ref) {
  return SelectedCityNotifier();
});

class SelectedCityNotifier extends StateNotifier<String> {
  SelectedCityNotifier() : super('Your city') {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_cityKey);
    if (saved != null && saved.isNotEmpty) state = saved;
  }

  Future<void> setCity(String city) async {
    state = city;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, city);
  }
}

/// Geocoded coordinates per event id (cached).
final eventCoordinatesProvider = FutureProvider.family<LatLng?, String>((ref, eventId) async {
  if (eventId.isEmpty) return null;
  final event = await ref.watch(eventsRepositoryProvider).getEvent(eventId);
  return geocodeEvent(event);
});

/// Venues on the map (instant — embedded lat/lng only, no network geocoding).
final mapVenuesProvider = Provider<List<SummitMapVenue>>((ref) {
  final discover = ref.watch(discoverEventsProvider);
  return discover.when(
    data: (events) => SummitMapVenueBuilder.fromEvents(events),
    loading: () => const <SummitMapVenue>[],
    error: (_, __) => SummitMapVenueBuilder.fromEvents(DemoEvents.catalog),
  );
});

/// Legacy per-event markers (derived from [mapVenuesProvider]).
final eventsMapMarkersProvider = Provider<List<EventMapMarker>>((ref) {
  final venues = ref.watch(mapVenuesProvider);
  final markers = <EventMapMarker>[];
  for (final venue in venues) {
    for (final event in venue.events) {
      markers.add(EventMapMarker(event: event, point: venue.point, venue: venue));
    }
  }
  return markers;
});

class EventMapMarker {
  const EventMapMarker({required this.event, required this.point, this.venue});

  final EventSummary event;
  final LatLng point;
  final SummitMapVenue? venue;
}
