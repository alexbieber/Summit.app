import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/env.dart';
import '../../../core/discover/event_catalog.dart';
import '../../../core/discover/saved_events_provider.dart';
import '../../../core/discover/summit_booking.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/models/api_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/utils/map_launcher.dart';
import '../../../core/utils/user_error.dart';
import '../../../shared/widgets/event_cover_image.dart';
import '../../../shared/widgets/summit/summit_map_picker.dart';

/// Summit event detail — browse & register.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final eventAsync = ref.watch(eventDetailProvider(eventId));

    return eventAsync.when(
      loading: () => Scaffold(
        backgroundColor: c.background,
        body: Center(child: CircularProgressIndicator(color: c.accent)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: c.background,
        body: _ErrorBody(message: userFacingError(e), onBack: () => context.pop()),
      ),
      data: (event) => _DetailScaffold(event: event, eventId: eventId),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(context.summit.horizontalMargin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Event unavailable', style: SummitText.titleFor(c)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: SummitText.captionFor(c)),
            const SizedBox(height: 24),
            FilledButton(onPressed: onBack, child: const Text('Go back')),
          ],
        ),
      ),
    );
  }
}

class _DetailScaffold extends ConsumerWidget {
  const _DetailScaffold({required this.event, required this.eventId});

  final EventSummary event;
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final layout = context.summit;
    final display = EventCatalog.enrichForDisplay(event);
    final saved = ref.watch(savedEventIdsProvider).contains(eventId);
    final venue = display.venue;
    final venueName = venue?['name'] as String? ?? 'Venue';
    final venueAddress = venue?['address'] as String? ?? '';
    final dateLine = EventCatalog.dateLine(display);
    final priceLine = EventCatalog.formatPrice(
      EventCatalog.effectiveMinPrice(display),
      isFree: EventCatalog.eventIsFree(display),
    );

    return Scaffold(
      backgroundColor: c.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: layout.eventHeroHeight,
            pinned: true,
            backgroundColor: c.background,
            actions: [
              IconButton(
                icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: Colors.white),
                onPressed: () => ref.read(savedEventIdsProvider.notifier).toggle(eventId),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white),
                onPressed: () {
                  final link = '${Env.inviteBaseUrl}/events/${display.id}';
                  Share.share('${display.title} on Summit\n$link\n${display.venueLabel}');
                },
              ),
            ],
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  EventCoverImage(event: display, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, c.background.withValues(alpha: 0.9)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(layout.horizontalMargin, 0, layout.horizontalMargin, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(display.title, style: SummitText.displayFor(c).copyWith(fontSize: 26)),
                  const SizedBox(height: 8),
                  Text(priceLine, style: SummitText.titleFor(c).copyWith(color: c.accent, fontSize: 18)),
                  if (display.offerText != null) ...[
                    const SizedBox(height: 6),
                    Text(display.offerText!, style: SummitText.captionFor(c).copyWith(color: Colors.green)),
                  ],
                  if (display.artists.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Speakers & hosts', style: SummitText.labelFor(c).copyWith(color: c.textMuted)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: display.artists
                          .map((a) => Chip(
                                label: Text(a, style: SummitText.captionFor(c)),
                                backgroundColor: c.chipBg,
                                side: BorderSide(color: c.border),
                              ))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _InfoTile(c: c, icon: Icons.calendar_today_outlined, title: dateLine, subtitle: ''),
                  const SizedBox(height: 12),
                  _InfoTile(c: c, icon: Icons.location_on_outlined, title: venueName, subtitle: venueAddress),
                  const SizedBox(height: 16),
                  _VenueMap(event: display),
                  const SizedBox(height: 24),
                  Text('About', style: SummitText.titleFor(c)),
                  const SizedBox(height: 8),
                  Text(
                    display.description?.trim().isNotEmpty == true
                        ? display.description!
                        : 'Register on Summit for this corporate program. Your delegate pass appears under Registrations after confirmation.',
                    style: SummitText.bodyFor(c).copyWith(color: c.textSecondary, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BookBar(event: display),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.c,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final SummitPalette c;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: c.accent, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: SummitText.bodyFor(c).copyWith(fontWeight: FontWeight.w600)),
              if (subtitle.isNotEmpty) Text(subtitle, style: SummitText.captionFor(c)),
            ],
          ),
        ),
      ],
    );
  }
}

class _VenueMap extends ConsumerWidget {
  const _VenueMap({required this.event});

  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lat = event.venueLat;
    final lng = event.venueLng;
    if (lat == null || lng == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          'Venue map unavailable for this event.',
          style: SummitText.captionFor(context.summitPalette),
        ),
      );
    }

    final point = LatLng(lat, lng);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SummitMapPreview(
          point: point,
          height: 160,
          category: event.category,
          onDirections: () => openDirections(point, label: event.title),
        ),
      ],
    );
  }
}

class _BookBar extends ConsumerWidget {
  const _BookBar({required this.event});

  final EventSummary event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final rsvp = event.rsvpStatus?.toUpperCase();
    final booked = rsvp == 'CONFIRMED' || rsvp == 'DECLINED';

    return Container(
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (booked)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                rsvp == 'CONFIRMED' ? 'You\'re registered — see Registrations for your pass' : 'You declined this program',
                textAlign: TextAlign.center,
                style: SummitText.captionFor(c),
              ),
            ),
          FilledButton(
            onPressed: booked && rsvp == 'CONFIRMED'
                ? () => context.go('/bookings')
                : () => SummitBooking.start(context, ref, event),
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              booked && rsvp == 'CONFIRMED' ? 'View registration' : 'Register',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
