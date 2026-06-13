import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/discover/discover_assets.dart';
import '../../../../core/discover/discover_filter.dart';
import '../../../../core/layout/summit_responsive.dart';
import '../../../../core/theme/summit_palette.dart';
import '../../../../core/theme/summit_theme.dart';
import 'summit_discover_image.dart';

class SummitDiscoverQuickAction {
  const SummitDiscoverQuickAction({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onTap;
}

/// Horizontal quick-access row with Summit illustrated tiles.
class SummitDiscoverQuickActions extends StatelessWidget {
  const SummitDiscoverQuickActions({
    super.key,
    required this.actions,
  });

  final List<SummitDiscoverQuickAction> actions;

  static List<SummitDiscoverQuickAction> defaults(
    BuildContext context, {
    required void Function(String genre) onGenre,
    required void Function(DiscoverWhen when) onWhen,
  }) {
    return [
      SummitDiscoverQuickAction(
        iconAsset: DiscoverAssets.quickAction('map'),
        label: 'Venue map',
        onTap: () => context.push('/map'),
      ),
      SummitDiscoverQuickAction(
        iconAsset: DiscoverAssets.quickAction('conferences'),
        label: 'Conferences',
        onTap: () => onGenre('Conference'),
      ),
      SummitDiscoverQuickAction(
        iconAsset: DiscoverAssets.quickAction('workshops'),
        label: 'Workshops',
        onTap: () => onGenre('Workshop'),
      ),
      SummitDiscoverQuickAction(
        iconAsset: DiscoverAssets.quickAction('calendar'),
        label: 'This week',
        onTap: () => onWhen(DiscoverWhen.thisWeekend),
      ),
      SummitDiscoverQuickAction(
        iconAsset: DiscoverAssets.quickAction('saved'),
        label: 'Saved',
        onTap: () => context.push('/saved'),
      ),
      SummitDiscoverQuickAction(
        iconAsset: DiscoverAssets.quickAction('networking'),
        label: 'Networking',
        onTap: () => onGenre('Networking'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final h = context.summit.horizontalMargin;
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: h),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => _QuickTile(action: actions[i]),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.action});

  final SummitDiscoverQuickAction action;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return GestureDetector(
      onTap: action.onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SummitDiscoverImage(
                source: action.iconAsset,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SummitText.captionFor(c).copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
