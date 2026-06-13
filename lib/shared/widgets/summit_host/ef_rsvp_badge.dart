import 'package:flutter/material.dart';

import '../../../core/theme/summit_host_tokens.dart';

enum EfRsvpStatus { confirmed, pending, declined }

class EfRsvpBadge extends StatelessWidget {
  const EfRsvpBadge({super.key, required this.status});

  final EfRsvpStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, border) = switch (status) {
      EfRsvpStatus.confirmed => (
          'Confirmed',
          EfColors.successEmerald,
          EfColors.successEmerald.withValues(alpha: 0.1),
          EfColors.successEmerald.withValues(alpha: 0.2),
        ),
      EfRsvpStatus.pending => (
          'Pending',
          const Color(0xFFFBBF24),
          const Color(0xFFFBBF24).withValues(alpha: 0.1),
          const Color(0xFFFBBF24).withValues(alpha: 0.2),
        ),
      EfRsvpStatus.declined => (
          'Declined',
          EfColors.errorSoft,
          EfColors.errorSoft.withValues(alpha: 0.1),
          EfColors.errorSoft.withValues(alpha: 0.2),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: EfText.bodyMd.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}
