import 'package:flutter/material.dart';

import '../../../../core/discover/discover_assets.dart';
import '../../../../core/discover/event_catalog.dart';
import '../../../../core/layout/summit_responsive.dart';
import '../../../../core/theme/summit_palette.dart';
import '../../../../core/theme/summit_theme.dart';
import 'summit_discover_image.dart';

/// Scrollable Summit category row with illustrated tiles.
class SummitDiscoverCategoryRail extends StatelessWidget {
  const SummitDiscoverCategoryRail({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    final items = ['All', ...EventCatalog.genres];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(h, 20, h, 10),
          child: Text('Browse by type', style: SummitText.titleFor(c).copyWith(fontSize: 17)),
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: h),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final label = items[i];
              final isSelected = label == selected;
              return _CategoryTile(
                label: label,
                iconAsset: DiscoverAssets.genreIcon(label),
                selected: isSelected,
                onTap: () => onSelected(label),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? c.accent : c.border,
                  width: selected ? 2 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: c.accent.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              clipBehavior: Clip.antiAlias,
              child: SummitDiscoverImage(
                source: iconAsset,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SummitText.captionFor(c).copyWith(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? c.accent : c.textPrimary,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
