import 'package:flutter/material.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

class SummitSearchBar extends StatelessWidget {
  const SummitSearchBar({
    super.key,
    required this.controller,
    this.hint = 'Search conferences, venues, speakers',
    this.onChanged,
    this.onFilterTap,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    final barHeight = context.summit.isCompact ? 44.0 : 48.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(h, 16, h, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: barHeight,
              decoration: BoxDecoration(
                color: c.searchBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: SummitText.bodyFor(c),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: SummitText.bodyFor(c).copyWith(color: c.textMuted, fontSize: 13),
                  prefixIcon: Icon(Icons.search, color: c.textMuted, size: 22),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          if (onFilterTap != null) ...[
            const SizedBox(width: 10),
            Material(
              color: c.searchBg,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onFilterTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: barHeight,
                  height: barHeight,
                  alignment: Alignment.center,
                  child: Icon(Icons.tune_rounded, color: c.textPrimary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
