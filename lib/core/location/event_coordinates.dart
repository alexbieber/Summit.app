import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

import '../models/api_models.dart';

/// Reads lat/lng from event venue JSON (supports multiple backend field names).
LatLng? coordinatesFromVenue(Map<String, dynamic>? venue) {
  if (venue == null) return null;
  final lat = _readNum(venue['lat'] ?? venue['latitude']);
  final lng = _readNum(venue['lng'] ?? venue['longitude'] ?? venue['lon']);
  if (lat == null || lng == null) return null;
  if (lat.abs() > 90 || lng.abs() > 180) return null;
  return LatLng(lat, lng);
}

double? _readNum(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

String venueQuery(EventSummary event) {
  final v = event.venue;
  if (v == null) return event.venueLabel;
  final parts = <String>[
    v['name'] as String? ?? '',
    v['address'] as String? ?? '',
    v['city'] as String? ?? '',
  ].where((s) => s.trim().isNotEmpty);
  return parts.join(', ');
}

Future<LatLng?> geocodeEvent(EventSummary event) async {
  final existing = coordinatesFromVenue(event.venue);
  if (existing != null) return existing;

  final query = venueQuery(event);
  if (query.trim().isEmpty) return null;

  try {
    final results = await locationFromAddress(query);
    if (results.isEmpty) return null;
    final loc = results.first;
    return LatLng(loc.latitude, loc.longitude);
  } catch (_) {
    return null;
  }
}

Future<LatLng?> geocodeAddress(String address) async {
  if (address.trim().isEmpty) return null;
  try {
    final results = await locationFromAddress(address);
    if (results.isEmpty) return null;
    final loc = results.first;
    return LatLng(loc.latitude, loc.longitude);
  } catch (_) {
    return null;
  }
}

Future<String?> reverseGeocodeCity(LatLng point) async {
  try {
    final places = await placemarkFromCoordinates(point.latitude, point.longitude);
    if (places.isEmpty) return null;
    final p = places.first;
    return p.locality ?? p.subAdministrativeArea ?? p.administrativeArea;
  } catch (_) {
    return null;
  }
}
