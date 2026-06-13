import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/discover/demo_bookings_storage.dart';
import '../../../core/discover/event_catalog.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/user_error.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import 'summit_ticket_pass_sheet.dart';

/// Pick a show / slot and confirm booking (Summit checkout step).
class EventBookingScreen extends ConsumerStatefulWidget {
  const EventBookingScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EventBookingScreen> createState() => _EventBookingScreenState();
}

class _EventBookingScreenState extends ConsumerState<EventBookingScreen> {
  String? _selectedSlotId;
  int _quantity = 1;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final eventAsync = ref.watch(eventDetailProvider(widget.eventId));
    final showsAsync = ref.watch(eventShowsProvider(widget.eventId));

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: const Text('Register'),
        backgroundColor: c.background,
      ),
      body: eventAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => _errorBody(context, c, userFacingError(e), () => ref.invalidate(eventDetailProvider(widget.eventId))),
        data: (event) {
          final display = EventCatalog.enrichForDisplay(event);
          return showsAsync.when(
            loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
            error: (e, _) => _errorBody(context, c, userFacingError(e), () => ref.invalidate(eventShowsProvider(widget.eventId))),
            data: (slots) {
              _selectedSlotId ??= slots.firstOrNull?.id;
              final selected = slots.cast<EventShowSlot?>().firstWhere(
                    (s) => s?.id == _selectedSlotId,
                    orElse: () => slots.firstOrNull,
                  );
              final unit = selected?.isFree == true ? 0.0 : (selected?.price ?? EventCatalog.effectiveMinPrice(display) ?? 0);
              final total = unit * _quantity;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(context.summit.horizontalMargin),
                      children: [
                        Text(display.title, style: SummitText.titleFor(c).copyWith(fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(display.venueLabel, style: SummitText.captionFor(c)),
                        const SizedBox(height: 20),
                        Text('Select show', style: SummitText.titleFor(c).copyWith(fontSize: 16)),
                        const SizedBox(height: 10),
                        ...slots.map((slot) {
                          final sel = slot.id == _selectedSlotId;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Material(
                              color: sel ? c.accentSoft : c.surfaceCard,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () => setState(() => _selectedSlotId = slot.id),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: sel ? c.accent : c.border),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, color: c.accent),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(slot.label, style: SummitText.bodyFor(c)),
                                            Text(slot.priceLabel, style: SummitText.captionFor(c).copyWith(color: c.accent)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 16),
                        Text('Delegates', style: SummitText.titleFor(c).copyWith(fontSize: 16)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('$_quantity', style: SummitText.titleFor(c)),
                            IconButton(
                              onPressed: _quantity < 10 ? () => setState(() => _quantity++) : null,
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      context.summit.horizontalMargin,
                      12,
                      context.summit.horizontalMargin,
                      12 + MediaQuery.paddingOf(context).bottom,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      border: Border(top: BorderSide(color: c.border)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total', style: SummitText.bodyFor(c)),
                            Text(
                              EventCatalog.formatPrice(total, isFree: total <= 0),
                              style: SummitText.titleFor(c).copyWith(color: c.accent),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _submitting ? null : () => _confirm(context, display, _selectedSlotId!),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.accent,
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          child: Text(_submitting ? 'Please wait…' : 'Confirm booking'),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirm(BuildContext context, EventSummary event, String showId) async {
    setState(() => _submitting = true);
    try {
      final storage = ref.read(tokenStorageProvider);
      if (await storage.isDemoMode()) {
        await DemoBookingsStorage.addBooking(widget.eventId);
        ref.invalidate(myBookingsProvider);
        if (!context.mounted) return;
        final pass = event.copyWith(rsvpStatus: 'CONFIRMED');
        await SummitTicketPassSheet.show(context, ref, pass);
        if (!context.mounted) return;
        context.go('/bookings');
        return;
      }

      if (event.inviteToken != null && event.inviteToken!.isNotEmpty) {
        if (!mounted) return;
        context.push('/rsvp/invite/${event.inviteToken}');
        return;
      }

      try {
        final result = await ref.read(eventsRepositoryProvider).bookTickets(
              widget.eventId,
              showId: showId,
              quantity: _quantity,
            );
        final token = result['inviteToken'] as String? ?? result['qrToken'] as String?;
        if (!mounted) return;
        if (token != null && token.isNotEmpty) {
          context.go('/rsvp/confirmation?qrToken=$token');
        } else {
          context.go('/bookings');
        }
        return;
      } on ApiException catch (e) {
        if (e.statusCode != 404 && e.statusCode != 501) rethrow;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checkout API not connected yet — use your Summit invite link if you have one.'),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _errorBody(BuildContext context, SummitPalette c, String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: SummitText.bodyFor(c)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: c.accent),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
