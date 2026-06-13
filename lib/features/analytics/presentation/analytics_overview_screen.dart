import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';
import '../../../shared/animations/ef_animations.dart';

class AnalyticsOverviewScreen extends ConsumerWidget {
  const AnalyticsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);
    final eventAsync = ref.watch(selectedEventProvider);
    final eventId = ref.watch(selectedEventIdProvider);

    if (eventId == null || eventId.isEmpty) {
      return Scaffold(
        backgroundColor: EfColors.backgroundBase,
        body: Center(
          child: ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Select an event')),
        ),
      );
    }

    final eventTitle = eventAsync.valueOrNull?.title ?? 'Event';

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfScannerNavBar(
        selectedIndex: 2,
        onTap: (i) => SummitHostNav.scannerNav(context, i),
      ),
      body: SafeArea(
        child: analyticsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$e', style: EfText.bodyMd),
                TextButton(onPressed: () => ref.invalidate(analyticsProvider), child: const Text('Retry')),
              ],
            ),
          ),
          data: (data) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildAppBar(context, eventTitle)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 8, EfSpacing.marginX, 48),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _heroStat(data.totalGuests).efFadeSlide(),
                    const SizedBox(height: 24),
                    _statGrid(data).efFadeSlide(index: 1),
                    const SizedBox(height: 32),
                    _groupSection(data).efFadeSlide(index: 2),
                    const SizedBox(height: 32),
                    _quickLinks(context).efFadeSlide(index: 3),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: EfColors.textSecondary), onPressed: () => context.pop()),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ANALYTICS', style: EfText.headlineSm.copyWith(color: EfColors.accentElectric, fontSize: 14)),
              Text(title, style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.textSecondary), overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(int total) {
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text('$total', style: EfText.cormorantDisplay.copyWith(fontSize: 48, height: 1)),
          const SizedBox(width: 16),
          Text('GUESTS INVITED', style: EfText.labelCaps.copyWith(letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _statGrid(dynamic data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.35,
      children: [
        _statCard('${data.confirmed}', 'Confirmed', color: EfColors.sage),
        _statCard('${data.declined}', 'Declined', color: EfColors.brick),
        _statCard('${data.pending}', 'No Response', neutral: true),
        _statCard('${data.checkedIn}', 'Checked in', highlight: true),
      ],
    );
  }

  Widget _statCard(String value, String label, {bool neutral = false, Color? color, bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: highlight ? EfColors.accentSubtle : EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: EfText.cormorantDisplay.copyWith(
              fontSize: 32,
              color: highlight ? EfColors.accentElectric : EfColors.textPrimary,
            ),
          ),
          Text(
            label.toUpperCase(),
            style: EfText.bodyMd.copyWith(
              fontSize: 12,
              letterSpacing: 1,
              color: highlight ? EfColors.accentElectric : EfColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupSection(dynamic data) {
    final groups = data.groupBreakdown as List<Map<String, dynamic>>;
    if (groups.isEmpty) {
      return Text('No group breakdown yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('RSVP BY GROUP', style: EfText.labelCaps.copyWith(letterSpacing: 2)),
        const SizedBox(height: 24),
        ...groups.map((g) {
          final name = g['name'] as String? ?? g['groupName'] as String? ?? 'Group';
          final total = (g['total'] as num?)?.toInt() ?? 0;
          final confirmed = (g['confirmed'] as num?)?.toInt() ?? 0;
          final pct = total > 0 ? confirmed / total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                    Text('${(pct * 100).toInt()}%', style: EfText.bodyMd.copyWith(color: EfColors.accentElectric, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: EfColors.surfaceContainer,
                    color: EfColors.champagneGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text('$confirmed of $total confirmed', style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _quickLinks(BuildContext context) {
    return Column(
      children: [
        _linkTile(context, 'RSVP Breakdown Detail', '/analytics/rsvp-breakdown', Icons.pie_chart_outline),
        const SizedBox(height: 12),
        _linkTile(context, 'Check-in Timeline Chart', '/analytics/checkin-timeline', Icons.show_chart),
      ],
    );
  }

  Widget _linkTile(BuildContext context, String title, String route, IconData icon) {
    return Material(
      color: EfColors.surfaceCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EfColors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(icon, color: EfColors.champagneGold),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w500))),
              const Icon(Icons.chevron_right, color: EfColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
