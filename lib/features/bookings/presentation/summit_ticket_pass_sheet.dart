import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/discover/event_catalog.dart';
import '../../../core/models/api_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/utils/map_launcher.dart';
import 'package:latlong2/latlong.dart';

/// Shows entry pass / ticket for a booked event (QR when available).
class SummitTicketPassSheet {
  SummitTicketPassSheet._();

  static Future<void> show(BuildContext context, WidgetRef ref, EventSummary event) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _TicketPassBody(event: event),
    );
  }
}

class _TicketPassBody extends ConsumerWidget {
  const _TicketPassBody({required this.event});

  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final display = EventCatalog.enrichForDisplay(event);
    final token = event.inviteToken;
    final qrAsync = (token != null && token.isNotEmpty)
        ? ref.watch(_qrDataProvider(token))
        : const AsyncValue.data(null);

    final date = display.startAt != null
        ? DateFormat('EEE, d MMM yyyy · h:mm a').format(display.startAt!)
        : 'Date & time TBD';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.border),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.accentSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.confirmation_number, color: c.accent, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Delegate pass', style: SummitText.titleFor(c)),
                        Text('Show at check-in', style: SummitText.captionFor(c)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: c.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(display.title, style: SummitText.titleFor(c).copyWith(fontSize: 18)),
              const SizedBox(height: 6),
              Text(date, style: SummitText.captionFor(c)),
              if (display.venueLabel.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(display.venueLabel, style: SummitText.captionFor(c)),
              ],
              const SizedBox(height: 8),
              Text(
                'Registration ref · ${display.id.length > 12 ? display.id.substring(0, 12) : display.id}',
                style: SummitText.labelFor(c).copyWith(color: c.textMuted, fontSize: 10),
              ),
              const SizedBox(height: 20),
              qrAsync.when(
                loading: () => SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator(color: c.accent)),
                ),
                error: (_, __) => _qrPlaceholder(c, demo: true),
                data: (data) {
                  if (data == null) return _qrPlaceholder(c, demo: true);
                  final url = data['qrDataUrl'] as String?;
                  if (url != null && url.startsWith('data:image')) {
                    try {
                      final bytes = base64Decode(url.split(',').last);
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.border),
                        ),
                        child: Center(
                          child: Image.memory(bytes, width: 200, height: 200, fit: BoxFit.contain),
                        ),
                      );
                    } catch (_) {
                      return _qrPlaceholder(c, demo: true);
                    }
                  }
                  return _qrPlaceholder(c, demo: true);
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Screenshot this pass or open it anytime from Registrations.',
                textAlign: TextAlign.center,
                style: SummitText.captionFor(c),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (display.venueLat != null && display.venueLng != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => openDirections(
                          LatLng(display.venueLat!, display.venueLng!),
                          label: display.title,
                        ),
                        icon: const Icon(Icons.directions_outlined, size: 18),
                        label: const Text('Directions'),
                      ),
                    ),
                  if (display.venueLat != null && display.venueLng != null) const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/events/${display.id}');
                      },
                      style: FilledButton.styleFrom(backgroundColor: c.accent),
                      child: const Text('Event details'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _qrPlaceholder(SummitPalette c, {required bool demo}) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2_rounded, size: 100, color: c.textMuted.withValues(alpha: 0.6)),
          const SizedBox(height: 8),
          Text(
            demo ? 'Demo pass — scan simulated at venue' : 'QR loading unavailable',
            style: SummitText.captionFor(c),
          ),
        ],
      ),
    );
  }
}

final _qrDataProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, token) async {
  try {
    return await ref.read(rsvpRepositoryProvider).getQr(token);
  } catch (_) {
    return null;
  }
});
