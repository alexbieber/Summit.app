import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

class SummitTopBar extends ConsumerWidget {
  const SummitTopBar({
    super.key,
    this.onLocationTap,
    this.showNotifications = true,
  });

  final VoidCallback? onLocationTap;
  final bool showNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(selectedCityProvider);
    final userLoc = ref.watch(userLocationProvider);
    final liveLabel = userLoc.localityLabel;
    final usingLive = userLoc.hasFix && liveLabel != null;
    final displayCity = usingLive ? liveLabel : city;
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;

    return Padding(
      padding: EdgeInsets.fromLTRB(h, 4, h * 0.6, 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onLocationTap ?? () => _pickCity(context, ref),
              child: Row(
                children: [
                  Icon(
                    userLoc.hasFix ? Icons.my_location : Icons.location_on,
                    color: c.accent,
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usingLive ? 'Your location' : 'Select location',
                          style: SummitText.labelFor(c).copyWith(fontSize: 10),
                        ),
                        Text(
                          userLoc.loading && !userLoc.hasFix ? 'Locating…' : displayCity,
                          style: SummitText.titleFor(c).copyWith(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: c.textSecondary, size: 22),
                ],
              ),
            ),
          ),
          if (showNotifications)
            IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: c.textPrimary),
              onPressed: () => context.push('/notifications'),
            ),
        ],
      ),
    );
  }

  Future<void> _pickCity(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: ref.read(selectedCityProvider));
    final cities = ['Delhi NCR', 'Bengaluru', 'Mumbai', 'Hyderabad', 'Pune', 'Chennai', 'Gurugram', 'Singapore'];
    if (!context.mounted) return;

    final palette = context.summitPalette;
    final userLoc = ref.read(userLocationProvider);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surfaceElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Choose your city', style: SummitText.titleFor(palette)),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.my_location_rounded, color: palette.accent),
              title: Text('Use live location', style: SummitText.titleFor(palette).copyWith(fontSize: 15)),
              subtitle: Text(
                userLoc.hasFix
                    ? (userLoc.localityLabel ?? 'GPS active')
                    : 'Allow location to detect your city',
                style: SummitText.captionFor(palette),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(userLocationProvider.notifier).refreshOnce();
                final label = ref.read(userLocationProvider).localityLabel;
                if (label != null && label.isNotEmpty) {
                  await ref.read(selectedCityProvider.notifier).setCity(label);
                }
                if (context.mounted && ref.read(userLocationProvider).errorMessage != null) {
                  _showLocationError(context, ref);
                }
              },
            ),
            const Divider(height: 24),
            TextField(
              controller: controller,
              style: SummitText.bodyFor(palette),
              decoration: const InputDecoration(hintText: 'City name'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cities.map((cityName) {
                return ActionChip(
                  label: Text(cityName),
                  backgroundColor: palette.chipBg,
                  labelStyle: SummitText.captionFor(palette).copyWith(color: palette.textPrimary),
                  onPressed: () {
                    ref.read(selectedCityProvider.notifier).setCity(cityName);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  ref.read(selectedCityProvider.notifier).setCity(controller.text.trim());
                }
                Navigator.pop(ctx);
              },
              style: FilledButton.styleFrom(backgroundColor: palette.accent),
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationError(BuildContext context, WidgetRef ref) {
    final msg = ref.read(userLocationProvider).errorMessage;
    if (msg == null) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Location'),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(userLocationProvider.notifier).openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }
}
