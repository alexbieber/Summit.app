import 'package:flutter/material.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

class SummitSectionHeader extends StatelessWidget {
  const SummitSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    final titleSize = context.summit.responsiveFontSize(20);
    return Padding(
      padding: EdgeInsets.fromLTRB(h, 20, h, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SummitText.titleFor(c).copyWith(fontSize: titleSize)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: SummitText.captionFor(c)),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: c.accent,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!, style: SummitText.captionFor(c).copyWith(color: c.accent, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward_ios, size: 12, color: c.accent),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
