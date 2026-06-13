import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/models/api_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';

class RsvpBreakdownScreen extends ConsumerStatefulWidget {
  const RsvpBreakdownScreen({super.key});

  @override
  ConsumerState<RsvpBreakdownScreen> createState() => _RsvpBreakdownScreenState();
}

class _RsvpBreakdownScreenState extends ConsumerState<RsvpBreakdownScreen> {
  bool _byGroup = true;

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(analyticsProvider);
    final rows = analyticsAsync.valueOrNull?.groupBreakdown ?? [];

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfScannerNavBar(
        selectedIndex: 2,
        onTap: (i) => SummitHostNav.scannerNav(context, i),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _appBar(context)),
            SliverPadding(
              padding: const EdgeInsets.all(EfSpacing.marginX),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text('RSVP Breakdown', style: EfText.cormorantTitle).efFadeSlide(),
                  Text('Nexus Summit 2024 Final Statistics', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)).efFadeSlide(index: 1),
                  const SizedBox(height: 24),
                  _donutCard(analyticsAsync.valueOrNull).efFadeSlide(index: 2),
                  const SizedBox(height: 20),
                  _tabs().efFadeSlide(index: 3),
                  const SizedBox(height: 20),
                  _table(rows).efFadeSlide(index: 4),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appBar(BuildContext context) {
    return Container(
      height: EfSpacing.navHeight,
      padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.menu, color: EfColors.textSecondary), onPressed: () => context.pop()),
          Text('EVENT SCANNER', style: EfText.labelCaps.copyWith(color: EfColors.champagneGold, letterSpacing: 2)),
          const Icon(Icons.settings_outlined, color: EfColors.textSecondary),
        ],
      ),
    );
  }

  Widget _donutCard(AnalyticsData? data) {
    final total = data?.totalGuests ?? 0;
    final confirmed = data?.confirmed ?? 0;
    final pending = data?.pending ?? 0;
    final declined = data?.declined ?? 0;
    final pct = total > 0 ? ((confirmed / total) * 100).round() : 0;
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(180, 180),
                  painter: _DonutPainter(),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$pct%', style: EfText.headlineMd),
                    Text('TOTAL RATE', style: EfText.labelCaps.copyWith(fontSize: 10, letterSpacing: 2)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _legendDot(EfColors.champagneGold, 'Confirmed ($confirmed)'),
              _legendDot(const Color(0xFF8B7355), 'Pending ($pending)'),
              _legendDot(EfColors.brick, 'Declined ($declined)'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.textSecondary)),
      ],
    );
  }

  Widget _tabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EfColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          _tab('By Group', _byGroup, () => setState(() => _byGroup = true)),
          _tab('By Response', !_byGroup, () => setState(() => _byGroup = false)),
        ],
      ),
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? EfColors.accentSubtle : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: EfText.headlineSm.copyWith(
              fontSize: 14,
              color: selected ? EfColors.accentElectric : EfColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _table(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) {
      return Text('No group data', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary));
    }
    return Container(
      decoration: BoxDecoration(
        color: EfColors.surfaceCard.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: EfSpacing.innerCard, vertical: 12),
            color: EfColors.surfaceContainerHigh,
            child: Row(
              children: [
                Expanded(child: Text('GROUP', style: EfText.labelCaps.copyWith(fontSize: 10))),
                _hdr('INVITED'),
                _hdr('CONF.'),
                _hdr('RATE'),
              ],
            ),
          ),
          ...rows.asMap().entries.map((e) {
            final g = e.value;
            final name = g['name'] as String? ?? g['groupName'] as String? ?? 'Group';
            final total = (g['total'] as num?)?.toInt() ?? 0;
            final confirmed = (g['confirmed'] as num?)?.toInt() ?? 0;
            final rate = total > 0 ? '${((confirmed / total) * 100).round()}%' : '—';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: EfSpacing.innerCard, vertical: 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: EfColors.borderSubtle.withValues(alpha: 0.5))),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(name, style: EfText.headlineSm.copyWith(fontSize: 14))),
                  _cell('$total'),
                  _cell('$confirmed', primary: true),
                  _cell(rate, accent: true),
                ],
              ),
            ).efFadeSlide(index: e.key + 5);
          }),
        ],
      ),
    );
  }

  Widget _hdr(String t) => SizedBox(
        width: 56,
        child: Text(t, textAlign: TextAlign.right, style: EfText.labelCaps.copyWith(fontSize: 10)),
      );

  Widget _cell(String t, {bool primary = false, bool accent = false}) {
    return SizedBox(
      width: 56,
      child: Text(
        t,
        textAlign: TextAlign.right,
        style: EfText.mono.copyWith(
          fontSize: 13,
          color: accent ? EfColors.accentElectric : (primary ? EfColors.textPrimary : EfColors.textSecondary),
          fontWeight: accent ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const stroke = 12.0;
    final segments = [
      (EfColors.brick, 0.10),
      (const Color(0xFF8B7355), 0.18),
      (EfColors.champagneGold, 0.72),
    ];
    var start = -math.pi / 2;
    for (final (color, pct) in segments) {
      final sweep = 2 * math.pi * pct;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
