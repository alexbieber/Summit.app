import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';

class CheckinTimelineScreen extends ConsumerWidget {
  const CheckinTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider).valueOrNull;
    final timeline = analytics?.checkinTimeline ?? [];
    final peak = timeline.isNotEmpty
        ? timeline.map((e) => (e['count'] as num?)?.toInt() ?? 0).reduce((a, b) => a > b ? a : b)
        : 0;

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
                  Text('Arrivals Over Time', style: EfText.cormorantTitle.copyWith(color: EfColors.champagneGold)).efFadeSlide(),
                  Text('Nexus Summit 2024 • Main Hall Check-in', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)).efFadeSlide(index: 1),
                  const SizedBox(height: 32),
                  _chartCard(timeline).efFadeSlide(index: 2),
                  const SizedBox(height: 24),
                  _peakCard(peak).efFadeSlide(index: 3),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.schedule, size: 16, color: EfColors.outline),
                      const SizedBox(width: 8),
                      Text(
                        '8 guests arrived after event start',
                        style: EfText.bodyMd.copyWith(fontSize: 13, fontStyle: FontStyle.italic, color: EfColors.outline),
                      ),
                    ],
                  ).efFadeSlide(index: 4),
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
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: EfColors.accentElectric),
                onPressed: () => context.pop(),
              ),
              Text('EVENT SCANNER', style: EfText.labelCaps.copyWith(color: EfColors.champagneGold, letterSpacing: 2)),
            ],
          ),
          const Icon(Icons.settings_outlined, color: EfColors.textSecondary),
        ],
      ),
    );
  }

  Widget _chartCard(List<Map<String, dynamic>> timeline) {
    if (timeline.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: EfColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EfColors.borderSubtle),
        ),
        child: Text('No check-in timeline data yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)),
      );
    }
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 260,
            child: CustomPaint(
              size: const Size(double.infinity, 260),
              painter: _AreaChartPainter(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['08:00', '08:30', '09:00', '09:30', '10:00', '10:30', '11:00']
                .map((t) => Text(t, style: EfText.mono.copyWith(fontSize: 10, letterSpacing: 1)))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _peakCard(int peak) {
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: EfColors.champagneGold, width: 4),
          top: BorderSide(color: EfColors.borderSubtle),
          right: BorderSide(color: EfColors.borderSubtle),
          bottom: BorderSide(color: EfColors.borderSubtle),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: EfColors.accentSubtle,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.trending_up, color: EfColors.champagneGold, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Peak slot', style: EfText.bodyMd),
                Text('$peak GUESTS IN PEAK SLOT', style: EfText.labelCaps.copyWith(fontSize: 10, letterSpacing: 1)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: EfColors.textSecondary),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 2000.ms, color: EfColors.champagneGold.withValues(alpha: 0.08));
  }
}

class _AreaChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = EfColors.borderSubtle.withValues(alpha: 0.3)
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final y = size.height * (i / 4) * 0.85 + 8;
      canvas.drawLine(Offset(40, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    path.moveTo(40, size.height * 0.95);
    path.cubicTo(size.width * 0.15, size.height * 0.9, size.width * 0.2, size.height * 0.75, size.width * 0.35, size.height * 0.55);
    path.cubicTo(size.width * 0.5, size.height * 0.35, size.width * 0.55, size.height * 0.2, size.width * 0.65, size.height * 0.15);
    path.cubicTo(size.width * 0.75, size.height * 0.12, size.width * 0.85, size.height * 0.1, size.width - 8, size.height * 0.08);

    final fillPath = Path.from(path)
      ..lineTo(size.width - 8, size.height)
      ..lineTo(40, size.height)
      ..close();

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        EfColors.champagneGold.withValues(alpha: 0.4),
        EfColors.champagneGold.withValues(alpha: 0),
      ],
    );
    canvas.drawPath(
      fillPath,
      Paint()..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = EfColors.champagneGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

    final peak = Offset(size.width * 0.65, size.height * 0.15);
    canvas.drawCircle(peak, 4, Paint()..color = EfColors.champagneGold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
