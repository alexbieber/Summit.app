import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Live device location + permission state for Summit.
class UserLocationState {
  const UserLocationState({
    this.position,
    this.localityLabel,
    this.tracking = false,
    this.loading = false,
    this.serviceEnabled = true,
    this.permission = LocationPermission.denied,
    this.errorMessage,
  });

  const UserLocationState.initial()
      : position = null,
        localityLabel = null,
        tracking = false,
        loading = false,
        serviceEnabled = true,
        permission = LocationPermission.denied,
        errorMessage = null;

  final Position? position;
  final String? localityLabel;
  final bool tracking;
  final bool loading;
  final bool serviceEnabled;
  final LocationPermission permission;
  final String? errorMessage;

  bool get hasFix => position != null;

  UserLocationState copyWith({
    Position? position,
    String? localityLabel,
    bool? tracking,
    bool? loading,
    bool? serviceEnabled,
    LocationPermission? permission,
    String? errorMessage,
    bool clearError = false,
    bool clearLocality = false,
  }) {
    return UserLocationState(
      position: position ?? this.position,
      localityLabel: clearLocality ? null : (localityLabel ?? this.localityLabel),
      tracking: tracking ?? this.tracking,
      loading: loading ?? this.loading,
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      permission: permission ?? this.permission,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class UserLocationNotifier extends StateNotifier<UserLocationState> {
  UserLocationNotifier() : super(const UserLocationState.initial());

  StreamSubscription<Position>? _subscription;
  Timer? _geocodeDebounce;
  Position? _lastGeocoded;
  bool _disposed = false;

  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 12,
  );

  /// Starts permission flow, initial fix, then live position stream.
  Future<void> start() async {
    if (state.tracking) return;
    state = state.copyWith(loading: true, clearError: true);

    final ready = await _ensurePermission();
    if (!ready) {
      state = state.copyWith(loading: false, tracking: false);
      return;
    }

    try {
      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _applyPosition(current);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        errorMessage: 'Could not get your location. Check GPS and try again.',
      );
    }

    await _subscription?.cancel();
    _subscription = Geolocator.getPositionStream(locationSettings: _settings).listen(
      _applyPosition,
      onError: (_) {
        state = state.copyWith(
          errorMessage: 'Location updates paused. Tap locate to retry.',
        );
      },
    );

    state = state.copyWith(tracking: true, loading: false);
  }

  /// One-shot refresh (map locate button, city picker).
  Future<void> refreshOnce() async {
    state = state.copyWith(loading: true, clearError: true);
    final ready = await _ensurePermission();
    if (!ready) {
      state = state.copyWith(loading: false);
      return;
    }
    try {
      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _applyPosition(current);
      if (!state.tracking) await start();
    } catch (e) {
      state = state.copyWith(
        loading: false,
        errorMessage: 'Could not get your location.',
      );
      return;
    }
    state = state.copyWith(loading: false);
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> _ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      state = state.copyWith(
        serviceEnabled: false,
        errorMessage: 'Turn on Location Services to see events near you.',
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    state = state.copyWith(serviceEnabled: true, permission: permission);

    if (permission == LocationPermission.denied) {
      state = state.copyWith(errorMessage: 'Location permission is required for nearby events.');
      return false;
    }
    if (permission == LocationPermission.deniedForever) {
      state = state.copyWith(
        errorMessage: 'Enable location for Summit in Settings.',
      );
      return false;
    }
    return true;
  }

  void _applyPosition(Position position) {
    state = state.copyWith(position: position, loading: false, clearError: true);
    _scheduleReverseGeocode(position);
  }

  void _scheduleReverseGeocode(Position position) {
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(const Duration(milliseconds: 800), () {
      _reverseGeocode(position);
    });
  }

  Future<void> _reverseGeocode(Position position) async {
    if (_lastGeocoded != null &&
        Geolocator.distanceBetween(
              _lastGeocoded!.latitude,
              _lastGeocoded!.longitude,
              position.latitude,
              position.longitude,
            ) <
            200) {
      return;
    }
    _lastGeocoded = position;

    try {
      final places = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (places.isEmpty || _disposed) return;
      final pm = places.first;
      final label = pm.locality?.trim().isNotEmpty == true
          ? pm.locality!
          : pm.subAdministrativeArea?.trim().isNotEmpty == true
              ? pm.subAdministrativeArea!
              : pm.administrativeArea;
      if (label != null && label.isNotEmpty) {
        state = state.copyWith(localityLabel: label);
      }
    } catch (_) {
      // Geocoding unavailable offline — keep last label.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _geocodeDebounce?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}

final userLocationProvider = StateNotifierProvider<UserLocationNotifier, UserLocationState>((ref) {
  final notifier = UserLocationNotifier();
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Backward-compatible async view of the latest fix (updates live).
final userPositionProvider = Provider<AsyncValue<Position?>>((ref) {
  final loc = ref.watch(userLocationProvider);
  if (loc.loading && loc.position == null) {
    return const AsyncValue.loading();
  }
  return AsyncValue.data(loc.position);
});
