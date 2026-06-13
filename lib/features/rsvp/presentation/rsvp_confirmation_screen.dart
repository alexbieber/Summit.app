import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

final qrDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, token) {
  return ref.watch(rsvpRepositoryProvider).getQr(token);
});

class RsvpConfirmationScreen extends ConsumerWidget {
  const RsvpConfirmationScreen({super.key, this.qrToken});

  final String? qrToken;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;

    if (qrToken == null || qrToken!.isEmpty) {
      return _staticConfirmation(context, c);
    }

    final qrAsync = ref.watch(qrDataProvider(qrToken!));

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: qrAsync.when(
          loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
          error: (e, _) => _staticConfirmation(context, c, error: '$e'),
          data: (data) => _buildBody(context, c, data),
        ),
      ),
    );
  }

  Widget _staticConfirmation(BuildContext context, SummitPalette c, {String? error}) {
    return SummitResponsiveBody(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, color: c.success, size: 72),
              const SizedBox(height: 20),
              Text("You're confirmed", style: SummitText.displayFor(c).copyWith(fontSize: 28)),
              const SizedBox(height: 8),
              Text(
                'Your delegate pass is in Registrations.',
                style: SummitText.bodyFor(c).copyWith(color: c.textSecondary),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error, textAlign: TextAlign.center, style: SummitText.captionFor(c)),
              ],
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => context.go('/bookings'),
                style: FilledButton.styleFrom(
                  backgroundColor: c.accent,
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: const Text('View in Registrations'),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: () => context.go('/home'), child: const Text('Browse more programs')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SummitPalette c, Map<String, dynamic> data) {
    final qrUrl = data['qrDataUrl'] as String?;
    final rsvp = data['rsvp'] as Map<String, dynamic>?;
    final status = rsvp?['status'] as String? ?? 'CONFIRMED';

    Widget? qrWidget;
    if (qrUrl != null && qrUrl.startsWith('data:image')) {
      try {
        final bytes = base64Decode(qrUrl.split(',').last);
        qrWidget = Image.memory(bytes, width: 200, height: 200, fit: BoxFit.contain);
      } catch (_) {
        qrWidget = Icon(Icons.qr_code_2_rounded, size: 120, color: c.textMuted);
      }
    }

    return SummitResponsiveBody(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.summit.horizontalMargin,
          32,
          context.summit.horizontalMargin,
          32,
        ),
        child: Column(
          children: [
            Icon(Icons.check_circle_rounded, color: c.success, size: 64),
            const SizedBox(height: 16),
            Text("You're confirmed", style: SummitText.displayFor(c).copyWith(fontSize: 28)),
            const SizedBox(height: 6),
            Text('Status: $status', style: SummitText.captionFor(c)),
            const SizedBox(height: 28),
            Text('DELEGATE PASS', style: SummitText.labelFor(c).copyWith(letterSpacing: 1.2)),
            const SizedBox(height: 16),
            if (qrWidget != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: qrWidget,
              ),
            const SizedBox(height: 16),
            Text(
              'Show this QR at check-in. You can also open it anytime from Registrations.',
              textAlign: TextAlign.center,
              style: SummitText.captionFor(c),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => context.go('/bookings'),
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                minimumSize: const Size(double.infinity, 52),
              ),
              child: const Text('View in Registrations'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.go('/home'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                foregroundColor: c.textPrimary,
              ),
              child: const Text('Back to Discover'),
            ),
          ],
        ),
      ),
    );
  }
}
