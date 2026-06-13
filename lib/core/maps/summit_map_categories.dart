import 'package:flutter/material.dart';

/// Category styling for corporate event map pins.
abstract final class SummitMapCategories {
  static IconData iconFor(String? category) {
    final c = (category ?? '').toLowerCase();
    if (c.contains('conference') || c.contains('summit')) return Icons.groups_rounded;
    if (c.contains('workshop') || c.contains('training')) return Icons.school_outlined;
    if (c.contains('network')) return Icons.handshake_outlined;
    if (c.contains('offsite') || c.contains('retreat')) return Icons.landscape_outlined;
    if (c.contains('launch')) return Icons.rocket_launch_outlined;
    if (c.contains('town hall')) return Icons.campaign_outlined;
    if (c.contains('product')) return Icons.inventory_2_outlined;
    return Icons.business_center_outlined;
  }

  static Color colorFor(String? category) {
    final c = (category ?? '').toLowerCase();
    if (c.contains('conference') || c.contains('summit')) return const Color(0xFF2563EB);
    if (c.contains('workshop') || c.contains('training')) return const Color(0xFF0EA5E9);
    if (c.contains('network')) return const Color(0xFF8B5CF6);
    if (c.contains('offsite')) return const Color(0xFF059669);
    if (c.contains('launch')) return const Color(0xFFE23744);
    if (c.contains('town hall')) return const Color(0xFFF59E0B);
    return const Color(0xFF64748B);
  }
}
