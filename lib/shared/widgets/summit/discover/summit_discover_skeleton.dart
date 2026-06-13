import 'package:flutter/material.dart';

import '../../../../core/layout/summit_responsive.dart';
import '../../../../core/theme/summit_palette.dart';

/// Shimmer-style loading placeholder for discover feed.
class SummitDiscoverSkeleton extends StatelessWidget {
  const SummitDiscoverSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;

    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _block(c, height: 120, margin: EdgeInsets.fromLTRB(h, 16, h, 0)),
              _block(c, height: 48, margin: EdgeInsets.fromLTRB(h, 16, h, 0)),
              _block(c, height: 88, margin: EdgeInsets.only(top: 16)),
              _block(c, height: 220, margin: EdgeInsets.fromLTRB(h, 20, h, 0)),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(h, 20, h, 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _block(c, height: 100),
              ),
              childCount: 4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _block(SummitPalette c, {required double height, EdgeInsets? margin}) {
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: c.chipBg,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
