import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/discover/discover_filter.dart';
import '../../../core/discover/event_catalog.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

class SummitFiltersSheet extends ConsumerWidget {
  const SummitFiltersSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const SummitFiltersSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final filter = ref.watch(discoverFilterProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Filters', style: SummitText.titleFor(c)),
            const SizedBox(height: 20),
            Text('When', style: SummitText.labelFor(c)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(c, 'All', filter.when == DiscoverWhen.all, () {
                  ref.read(discoverFilterProvider.notifier).setWhen(DiscoverWhen.all);
                }),
                _chip(c, 'Today', filter.when == DiscoverWhen.today, () {
                  ref.read(discoverFilterProvider.notifier).setWhen(DiscoverWhen.today);
                }),
                _chip(c, 'Tomorrow', filter.when == DiscoverWhen.tomorrow, () {
                  ref.read(discoverFilterProvider.notifier).setWhen(DiscoverWhen.tomorrow);
                }),
                _chip(c, 'This weekend', filter.when == DiscoverWhen.thisWeekend, () {
                  ref.read(discoverFilterProvider.notifier).setWhen(DiscoverWhen.thisWeekend);
                }),
              ],
            ),
            const SizedBox(height: 16),
            Text('Category', style: SummitText.labelFor(c)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(c, 'All', filter.genre == 'All', () {
                  ref.read(discoverFilterProvider.notifier).setGenre('All');
                }),
                ...EventCatalog.genres.map((g) {
                  return _chip(c, g, filter.genre == g, () {
                    ref.read(discoverFilterProvider.notifier).setGenre(g);
                  });
                }),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Under 10 km', style: SummitText.bodyFor(c)),
              subtitle: Text('Uses your location', style: SummitText.captionFor(c)),
              value: filter.under10km,
              activeThumbColor: c.accent,
              onChanged: (v) {
                ref.read(discoverFilterProvider.notifier).setUnder10km(v);
              },
            ),
            const SizedBox(height: 8),
            Text('Sort by', style: SummitText.labelFor(c)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _chip(c, 'Date', filter.sort == DiscoverSort.date, () {
                  ref.read(discoverFilterProvider.notifier).setSort(DiscoverSort.date);
                }),
                _chip(c, 'Price ↑', filter.sort == DiscoverSort.priceLow, () {
                  ref.read(discoverFilterProvider.notifier).setSort(DiscoverSort.priceLow);
                }),
                _chip(c, 'Price ↓', filter.sort == DiscoverSort.priceHigh, () {
                  ref.read(discoverFilterProvider.notifier).setSort(DiscoverSort.priceHigh);
                }),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(discoverFilterProvider.notifier).reset();
                    },
                    child: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: c.accent),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(SummitPalette c, String label, bool selected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: c.chipBg,
      selectedColor: c.accentSoft,
      checkmarkColor: c.accent,
      labelStyle: SummitText.captionFor(c).copyWith(
        color: selected ? c.accent : c.textPrimary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      side: BorderSide(color: selected ? c.accent : c.border),
    );
  }
}
