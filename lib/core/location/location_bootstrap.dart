import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'location_providers.dart';

/// Starts live location tracking when the app shell mounts.
class LocationBootstrap extends ConsumerStatefulWidget {
  const LocationBootstrap({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LocationBootstrap> createState() => _LocationBootstrapState();
}

class _LocationBootstrapState extends ConsumerState<LocationBootstrap> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userLocationProvider.notifier).start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(userLocationProvider.notifier).refreshOnce();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<UserLocationState>(userLocationProvider, (prev, next) {
      if (next.localityLabel == null || next.localityLabel == prev?.localityLabel) return;
      final city = ref.read(selectedCityProvider);
      if (city == 'Your city' || city.isEmpty) {
        ref.read(selectedCityProvider.notifier).setCity(next.localityLabel!);
      }
    });
    return widget.child;
  }
}
