import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';

class ScanResultWarningScreen extends StatelessWidget {
  const ScanResultWarningScreen({super.key, this.guestName, this.checkedInAt});

  final String? guestName;
  final String? checkedInAt;

  static const _bgUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuChu9Wi1SSHkFnVTWsWWgeLa84-mHAAqc0NZIu7tILX1T98opYTFLY3j7dpLtzfeQVDGZc1sl0SgNX7GsCyohLFFtMUnzQiIh6lh3xPaM33dmLKYujlC9eHYm-OIkEZFFcAuFwG2KkxAFBXMm5-xS3w4B0u0NnkNjfVAG8RJtKCJJKCYyDxlb4uxOF8lkwZN55jgeW7_Dtm-zPczdcOa_e-4a3eCrW0y_Omp2O4bpz4Sac_cSseQubzOnprbdkvwk8CUdJXmoaup64I';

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
          Image.network(_bgUrl, fit: BoxFit.cover, color: Colors.black.withValues(alpha: 0.6), colorBlendMode: BlendMode.darken),
          Column(
            children: [
              _appBar(),
              const Spacer(),
              _resultSheet(context),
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

  Widget _resultSheet(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      decoration: const BoxDecoration(
        color: EfColors.surfaceModal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: EfColors.borderSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 48, height: 4, decoration: BoxDecoration(color: EfColors.borderSubtle, borderRadius: BorderRadius.circular(999))),
          const SizedBox(height: 32),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EfColors.warningAmber.withValues(alpha: 0.12),
              border: Border.all(color: EfColors.warningAmber.withValues(alpha: 0.13)),
            ),
            child: const Icon(Icons.warning_amber_rounded, color: EfColors.warningAmber, size: 48),
          ).animate().shake(hz: 2, duration: 600.ms).fadeIn(),
          const SizedBox(height: 24),
          Text('Already Checked In', style: EfText.cormorantTitle.copyWith(color: EfColors.warningAmber)).efFadeSlide(index: 1),
          const SizedBox(height: 4),
          Text(guestName ?? 'Guest', style: EfText.headlineSm).efFadeSlide(index: 2),
          const SizedBox(height: 8),
          Text(
            checkedInAt != null && checkedInAt!.isNotEmpty ? 'First checked in at $checkedInAt' : 'Previously checked in',
            style: EfText.bodyMd.copyWith(fontSize: 13, color: EfColors.textSecondary),
          ).efFadeSlide(index: 3),
          const SizedBox(height: 32),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(EfSpacing.innerCard),
            decoration: BoxDecoration(
              color: EfColors.warningAmber.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EfColors.warningAmber.withValues(alpha: 0.09)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: EfColors.warningAmber),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This guest has already entered the event.',
                    style: EfText.bodyMd.copyWith(color: EfColors.textPrimary.withValues(alpha: 0.9)),
                  ),
                ),
              ],
            ),
          ).efFadeSlide(index: 4),
          const SizedBox(height: 40),
          EfElectricButton(label: 'Scan Next', onPressed: () => context.go('/scanner')).efFadeSlide(index: 5),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.push('/guests/profile'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              side: const BorderSide(color: EfColors.borderSubtle),
              foregroundColor: EfColors.textSecondary,
              shape: const StadiumBorder(),
            ),
            child: Text('View Profile', style: EfText.headlineSm.copyWith(color: EfColors.textSecondary, fontSize: 14)),
          ).efFadeSlide(index: 6),
        ],
      ),
    ).animate().slideY(begin: 0.2, end: 0, duration: 450.ms, curve: Curves.easeOutCubic);
  }
}
