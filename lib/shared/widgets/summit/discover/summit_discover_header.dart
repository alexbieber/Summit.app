import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/layout/summit_responsive.dart';
import '../../../../core/location/location_providers.dart';
import '../../../../core/theme/summit_palette.dart';
import '../../../../core/theme/summit_theme.dart';
import '../summit_logo.dart';

/// Summit discover header — brand, city, search.
class SummitDiscoverHeader extends ConsumerWidget {
  const SummitDiscoverHeader({
    super.key,
    required this.searchController,
    this.onSearchChanged,
    this.onFilterTap,
  });

  final TextEditingController searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    final city = ref.watch(selectedCityProvider);
    final userLoc = ref.watch(userLocationProvider);
    final liveCity = userLoc.localityLabel;
    final displayCity = (liveCity != null && userLoc.hasFix) ? liveCity : city;
    final cityLabel = displayCity == 'Your city' ? 'Select your city' : displayCity;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            c.accent.withValues(alpha: 0.22),
            c.background,
          ],
          stops: const [0.0, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(h, 8, h * 0.5, 0),
            child: Row(
              children: [
                const SummitLogo(size: 32, borderRadius: 8),
                const SizedBox(width: 10),
                Text(
                  'Summit',
                  style: SummitText.titleFor(c).copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => context.push('/saved'),
                  icon: Icon(Icons.favorite_border_rounded, color: c.textPrimary),
                ),
                IconButton(
                  onPressed: () => context.push('/notifications'),
                  icon: Icon(Icons.notifications_none_rounded, color: c.textPrimary),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(h, 12, h, 0),
            child: GestureDetector(
              onTap: () => _pickCity(context, ref),
              child: Row(
                children: [
                  Icon(Icons.location_on_rounded, color: c.accent, size: 22),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Programs in',
                          style: SummitText.captionFor(c).copyWith(fontSize: 11),
                        ),
                        Text(
                          cityLabel,
                          style: SummitText.displayFor(c).copyWith(fontSize: 22, height: 1.1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down_rounded, color: c.textSecondary, size: 28),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(h, 14, h, 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: c.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      style: SummitText.bodyFor(c),
                      decoration: InputDecoration(
                        hintText: 'Search events, venues, companies…',
                        hintStyle: SummitText.bodyFor(c).copyWith(color: c.textMuted, fontSize: 14),
                        prefixIcon: Icon(Icons.search_rounded, color: c.textMuted, size: 22),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                if (onFilterTap != null) ...[
                  const SizedBox(width: 10),
                  Material(
                    color: c.surfaceElevated,
                    elevation: 2,
                    shadowColor: Colors.black26,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: onFilterTap,
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.tune_rounded, color: c.accent),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCity(BuildContext context, WidgetRef ref) async {
    final cities = ['Delhi NCR', 'Bengaluru', 'Mumbai', 'Hyderabad', 'Pune', 'Chennai', 'Gurugram', 'Singapore'];
    final palette = context.summitPalette;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Choose city', style: SummitText.titleFor(palette)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cities.map((name) {
                return ActionChip(
                  label: Text(name),
                  onPressed: () {
                    ref.read(selectedCityProvider.notifier).setCity(name);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
