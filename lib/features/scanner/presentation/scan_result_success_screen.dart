import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';

class ScanResultSuccessScreen extends StatelessWidget {
  const ScanResultSuccessScreen({super.key, this.guestName, this.subtitle});

  final String? guestName;
  final String? subtitle;

  static const _bgUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDrGZ9K25zLtgs-aqJf2BXdMM30sV15dUZG-2_4p0sclFu9vzxZu1marjrXN0kCZ3O58OpXcn9HHk6NGyOqoo2UOnvUCQNaGEikI20YXprFS9tRR7s2gElF6-gRA6knGut3UCgW9osyQpGBa5kL4SnwNpeP2xht52LzMDiJ-SLtnVmSYdjTmgbTuGySOYNpe-c6l67rjdcpHM5MC9nPRwN-qXb6xk6jDlWSGtKKrCEe78YkpPhUQgvxtNQnhZunVhe24hiYXTleuRpq';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfScannerNavBar(
        onTap: (i) => SummitHostNav.scannerNav(context, i),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(_bgUrl, fit: BoxFit.cover, color: Colors.black.withValues(alpha: 0.7), colorBlendMode: BlendMode.darken),
          Column(
            children: [
              _appBar(),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _bottomSheet(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _appBar() {
    return Container(
      height: EfSpacing.navHeight,
      padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
      color: EfColors.backgroundBase,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.menu, color: EfColors.textPrimary),
              const SizedBox(width: 16),
              Text('EVENT SCANNER', style: EfText.labelCaps.copyWith(color: EfColors.champagneGold, letterSpacing: 2)),
            ],
          ),
          const Icon(Icons.settings_outlined, color: EfColors.textPrimary),
        ],
      ),
    );
  }

  Widget _bottomSheet(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: EfColors.surfaceModal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: EfColors.borderSubtle)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(width: 48, height: 4, decoration: BoxDecoration(color: EfColors.outline.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(999))),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 32, EfSpacing.marginX, 120),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: EfColors.successEmerald.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: EfColors.successEmerald.withValues(alpha: 0.2)),
                    ),
                    child: const Icon(Icons.check_circle, color: EfColors.successEmerald, size: 48),
                  ).animate().scale(begin: const Offset(0.6, 0.6), curve: Curves.elasticOut, duration: 600.ms),
                  const SizedBox(height: 24),
                  Text('Welcome, ${guestName ?? 'Guest'}', style: EfText.cormorantTitle).efFadeSlide(index: 1),
                  const SizedBox(height: 8),
                  Text(
                    (subtitle ?? 'CHECK-IN SUCCESSFUL').toUpperCase(),
                    style: EfText.labelCaps.copyWith(letterSpacing: 1.5),
                  ).efFadeSlide(index: 2),
                  const SizedBox(height: 32),
                  _plusGuestsCard().efFadeSlide(index: 3),
                  const SizedBox(height: 32),
                  Align(alignment: Alignment.centerLeft, child: Text('ACCESS & ENTITLEMENTS', style: EfText.labelCaps.copyWith(letterSpacing: 2))).efFadeSlide(index: 4),
                  const SizedBox(height: 16),
                  _entitlement('Main Ballroom Gala', Icons.restaurant, 'Valid', valid: true).efFadeSlide(index: 5),
                  const SizedBox(height: 12),
                  _entitlement('Executive Lounge Access', Icons.workspace_premium, 'Valid', valid: true).efFadeSlide(index: 6),
                  const SizedBox(height: 12),
                  _entitlement('After Hours Reception', Icons.local_bar, 'N/A', valid: false).efFadeSlide(index: 7),
                  const SizedBox(height: 32),
                  const Divider(color: EfColors.borderSubtle),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ENTRY LOG', style: EfText.labelCaps),
                      Text('SCAN_ID: 992-01', style: EfText.mono.copyWith(fontSize: 12, color: EfColors.accentElectric)),
                    ],
                  ).efFadeSlide(index: 8),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.verified_user, size: 18, color: EfColors.textSecondary),
                      const SizedBox(width: 12),
                      Text('Security verified by Alex Rivera', style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.textSecondary)),
                    ],
                  ).efFadeSlide(index: 9),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 0, EfSpacing.marginX, 40),
            child: EfGoldButton(
              label: 'SCAN NEXT GUEST',
              onPressed: () => context.go('/scanner'),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 0.15, end: 0, duration: 500.ms, curve: Curves.easeOutCubic);
  }

  Widget _plusGuestsCard() {
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.accentSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.champagneGold.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.group, color: EfColors.champagneGold),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Arriving with 2 guests', style: EfText.bodyMd.copyWith(color: EfColors.champagneGold, fontWeight: FontWeight.w600)),
                Text('Riya M., Karan T.', style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _entitlement(String title, IconData icon, String badge, {required bool valid}) {
    return Opacity(
      opacity: valid ? 1 : 0.6,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: EfColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EfColors.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: EfColors.surfaceContainer, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: EfColors.textSecondary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: EfText.bodyMd)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: valid ? EfColors.successEmerald.withValues(alpha: 0.1) : EfColors.surfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: valid ? EfColors.successEmerald.withValues(alpha: 0.2) : EfColors.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                badge.toUpperCase(),
                style: EfText.labelCaps.copyWith(
                  fontSize: 11,
                  color: valid ? EfColors.successEmerald : EfColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
