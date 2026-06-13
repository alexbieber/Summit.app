import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';

class ScanResultErrorScreen extends StatelessWidget {
  const ScanResultErrorScreen({super.key, this.message, this.detail});

  final String? message;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfScannerNavBar(
        onTap: (i) => SummitHostNav.scannerNav(context, i),
      ),
      body: Column(
        children: [
          _appBar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: EfColors.brick, width: 2),
                      boxShadow: [
                        BoxShadow(color: EfColors.brick.withValues(alpha: 0.25), blurRadius: 24),
                      ],
                    ),
                    child: const Icon(Icons.close, color: EfColors.brick, size: 48),
                  ).animate().shake(hz: 3, duration: 500.ms).fadeIn(),
                  const SizedBox(height: 32),
                  Text(message ?? 'Scan failed', style: EfText.cormorantTitle.copyWith(color: EfColors.brick)).efFadeSlide(index: 1),
                  if (detail != null && detail!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(detail!, textAlign: TextAlign.center, style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.textSecondary)).efFadeSlide(index: 2),
                  ],
                  const SizedBox(height: 32),
                  _errorStrip().efFadeSlide(index: 4),
                  const SizedBox(height: 32),
                  _sessionCard().efFadeSlide(index: 5),
                  const SizedBox(height: 40),
                  EfElectricButton(
                    label: 'Scan Next',
                    icon: Icons.qr_code_scanner,
                    onPressed: () => context.go('/scanner'),
                  ).efFadeSlide(index: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _appBar() {
    return Container(
      height: EfSpacing.navHeight,
      padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
      decoration: const BoxDecoration(
        color: EfColors.backgroundBase,
        border: Border(bottom: BorderSide(color: EfColors.borderSubtle)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.menu, color: EfColors.textSecondary),
              const SizedBox(width: 16),
              Text('EVENT SCANNER', style: EfText.labelCaps.copyWith(color: EfColors.champagneGold, letterSpacing: 2)),
            ],
          ),
          const Icon(Icons.settings_outlined, color: EfColors.textSecondary),
        ],
      ),
    );
  }

  Widget _errorStrip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: const Color(0x14A84848),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x33A84848)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.info_outline, color: EfColors.brick, size: 20),
          const SizedBox(width: 12),
          Text('One-time tickets cannot be reused.', style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.brick)),
        ],
      ),
    );
  }

  Widget _sessionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SESSION ID', style: EfText.labelCaps.copyWith(fontSize: 10, letterSpacing: 2)),
              Text('#WS-2024-089', style: EfText.mono.copyWith(fontSize: 12, color: EfColors.accentElectric)),
            ],
          ),
          const Divider(color: EfColors.borderSubtle, height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LOCATION', style: EfText.labelCaps.copyWith(fontSize: 10, letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text('Pavilion C, L2', style: EfText.bodyMd.copyWith(fontSize: 13)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ORGANIZER', style: EfText.labelCaps.copyWith(fontSize: 10, letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text('Nexus Global', style: EfText.bodyMd.copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
