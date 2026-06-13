import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/summit_host_tokens.dart';

class EfScannerNavBar extends StatelessWidget {
  const EfScannerNavBar({super.key, this.selectedIndex = 0, this.onTap});

  final int selectedIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: EfSpacing.navHeight,
      decoration: const BoxDecoration(
        color: EfColors.surfaceContainerLow,
        border: Border(top: BorderSide(color: EfColors.borderSubtle)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(0, Icons.qr_code_scanner, 'SCAN'),
          _item(1, Icons.group_outlined, 'GUESTS'),
          _item(2, Icons.analytics_outlined, 'STATS'),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _item(int index, IconData icon, String label) {
    final selected = selectedIndex == index;
    return InkWell(
      onTap: () => onTap?.call(index),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: selected
            ? BoxDecoration(
                color: EfColors.accentSubtle,
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? EfColors.accentElectric : EfColors.textSecondary,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: EfText.labelCaps.copyWith(
                fontSize: 10,
                color: selected ? EfColors.accentElectric : EfColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
