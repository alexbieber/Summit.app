import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/utils/map_launcher.dart';
import '../../../shared/widgets/summit/summit_map_picker.dart';
import '../../../shared/widgets/event_cover_image.dart';

class EventDetailHostScreen extends ConsumerStatefulWidget {
  final String eventId;
  const EventDetailHostScreen({super.key, required this.eventId});

  @override
  ConsumerState<EventDetailHostScreen> createState() => _EventDetailHostScreenState();
}

class _EventDetailHostScreenState extends ConsumerState<EventDetailHostScreen> {
  static const _bgColor = SummitColors.background;
  static const _accent = SummitColors.accent;
  static const _cardColor = SummitColors.surfaceCard;
  static const _borderColor = SummitColors.border;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedEventIdProvider.notifier).state = widget.eventId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventDetailProvider(widget.eventId));
    final analyticsAsync = ref.watch(analyticsProvider);
    final event = eventAsync.valueOrNull;
    final status = (event?.status ?? 'DRAFT').toUpperCase();
    final venue = event?.venue;
    final venueName = venue?['name'] as String? ?? 'Venue TBD';
    final venueAddress = venue?['address'] as String? ?? '';
    final startLabel = event?.startAt != null ? DateFormat('EEEE, MMMM d, yyyy').format(event!.startAt!) : 'Date TBD';
    final timeLabel = event?.startAt != null && event?.endAt != null
        ? '${DateFormat('h:mm a').format(event!.startAt!)} - ${DateFormat('h:mm a').format(event.endAt!)}'
        : '';

    final layout = context.summit;
    return Scaffold(
      backgroundColor: _bgColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: layout.eventHeroHeight,
            pinned: true,
            backgroundColor: _bgColor,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.white),
                    onPressed: event == null ? null : () => _showEventMenu(context, event),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (event != null)
                    EventCoverImage(event: event, fit: BoxFit.cover)
                  else
                    Container(color: _cardColor),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          _bgColor.withOpacity(0.8),
                          _bgColor,
                        ],
                        stops: const [0.6, 0.9, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: layout.horizontalMargin + 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status & Category
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5E6DF2).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(status, style: const TextStyle(color: Color(0xFF5E6DF2), fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _borderColor),
                        ),
                        child: const Text('GALA', style: TextStyle(color: Color(0xFF8B8B8B), fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Title
                  Text(
                    eventAsync.valueOrNull?.title ?? 'Event',
                    style: const TextStyle(
                      fontFamily: 'Times New Roman',
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // DateTime & Location
                  _buildInfoRow(Icons.calendar_today_outlined, startLabel, timeLabel.isNotEmpty ? timeLabel : 'Set date in event settings'),
                  const SizedBox(height: 16),
                  _buildInfoRow(Icons.location_on_outlined, venueName, venueAddress.isNotEmpty ? venueAddress : 'Add location'),
                  const SizedBox(height: 16),
                  _VenueMapSection(eventId: widget.eventId),
                  const SizedBox(height: 24),

                  _RsvpStatsCard(analytics: analyticsAsync.valueOrNull),
                  const SizedBox(height: 32),

                  _buildQuickActions(context),
                  const SizedBox(height: 32),

                  // About Section
                  const Text('About the Event', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Text(
                    event?.description?.trim().isNotEmpty == true
                        ? event!.description!
                        : 'Add a description when editing this event.',
                    style: SummitText.body.copyWith(color: SummitColors.textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 100), // Padding for sticky bottom buttons
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _bgColor,
          border: Border(top: BorderSide(color: _borderColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: _borderColor, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                onPressed: () => context.push('/scanner'),
                child: const Text('Open Scanner', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: _accent,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                onPressed: () {
                  ref.read(selectedEventIdProvider.notifier).state = widget.eventId;
                  context.push('/guests');
                },
                child: const Text('Manage Guests', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor),
          ),
          child: Icon(icon, color: _accent, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Color(0xFF8B8B8B), fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = <({IconData icon, String label, VoidCallback onTap})>[
      (icon: Icons.people_outline, label: 'Guests', onTap: () => context.push('/guests')),
      (icon: Icons.qr_code_scanner, label: 'Scanner', onTap: () => context.push('/scanner')),
      (icon: Icons.analytics_outlined, label: 'Analytics', onTap: () => context.push('/analytics')),
      (icon: Icons.how_to_reg, label: 'RSVPs', onTap: () => context.push('/rsvp/monitor')),
      (icon: Icons.description_outlined, label: 'Forms', onTap: () => context.push('/forms')),
      (icon: Icons.checklist, label: 'Tasks', onTap: () => context.push('/tasks')),
      (icon: Icons.photo_library_outlined, label: 'Gallery', onTap: () => context.push('/gallery')),
      (icon: Icons.event_note, label: 'Sub-events', onTap: () => context.push('/sub-events')),
      (icon: Icons.group_add_outlined, label: 'Co-hosts', onTap: () => context.push('/cohosts')),
      (icon: Icons.mail_outline, label: 'Preview invite', onTap: () => _openRsvpInvite(context)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Event Tools', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: actions.map((a) {
            return InkWell(
              onTap: a.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _borderColor),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(a.icon, color: _accent, size: 24),
                    const SizedBox(height: 8),
                    Text(
                      a.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        if (ref.watch(eventDetailProvider(widget.eventId)).valueOrNull?.status == 'DRAFT') ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _publishEvent(context),
              style: ElevatedButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.white),
              child: const Text('Publish event'),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _showEventMenu(BuildContext context, EventSummary event) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _cardColor,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Colors.white),
              title: const Text('Edit event', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Color(0xFFE57373)),
              title: const Text('Delete event', style: TextStyle(color: Color(0xFFE57373))),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'edit') {
      context.push('/events/${widget.eventId}/edit');
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: _cardColor,
          title: const Text('Delete event?', style: TextStyle(color: Colors.white)),
          content: const Text('This cannot be undone.', style: TextStyle(color: Color(0xFF8B8B8B))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Color(0xFFE57373)))),
          ],
        ),
      );
      if (confirm != true || !context.mounted) return;
      try {
        await ref.read(eventsRepositoryProvider).deleteEvent(widget.eventId);
        ref.invalidate(eventsFeedProvider);
        if (context.mounted) context.go('/home');
      } on ApiException catch (e) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _publishEvent(BuildContext context) async {
    try {
      await ref.read(eventsRepositoryProvider).publishEvent(widget.eventId);
      ref.invalidate(eventDetailProvider(widget.eventId));
      ref.invalidate(selectedEventProvider);
      ref.invalidate(eventsFeedProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Event published')));
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _openRsvpInvite(BuildContext context) async {
    try {
      final guests = await ref.read(guestsListProvider.future);
      final guest = guests.where((g) => g.inviteToken != null && g.inviteToken!.isNotEmpty).firstOrNull;
      if (!context.mounted) return;
      if (guest == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add a guest with an invite token first')),
        );
        return;
      }
      context.push('/rsvp/invite/${guest.inviteToken}');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

}

class _VenueMapSection extends ConsumerWidget {
  const _VenueMapSection({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordsAsync = ref.watch(eventCoordinatesProvider(eventId));

    return coordsAsync.when(
      loading: () => const SizedBox(height: 120, child: Center(child: CircularProgressIndicator(color: SummitColors.accent, strokeWidth: 2))),
      error: (_, __) => const SizedBox.shrink(),
      data: (point) {
        if (point == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _EventDetailHostScreenState._cardColor, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.map_outlined, color: SummitColors.textMuted),
                const SizedBox(width: 12),
                Expanded(child: Text('Add venue address to show on map', style: SummitText.caption)),
                TextButton(onPressed: () => context.push('/events/$eventId/edit'), child: const Text('Edit')),
              ],
            ),
          );
        }
        return SummitMapPreview(
          point: point,
          height: 180,
          onDirections: () => openDirections(point),
        );
      },
    );
  }
}

class _RsvpStatsCard extends StatelessWidget {
  const _RsvpStatsCard({this.analytics});

  final AnalyticsData? analytics;

  @override
  Widget build(BuildContext context) {
    final total = analytics?.totalGuests ?? 0;
    final confirmed = analytics?.confirmed ?? 0;
    final pending = analytics?.pending ?? 0;
    final declined = analytics?.declined ?? 0;
    final progress = total > 0 ? confirmed / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SummitColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SummitColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('RSVP Status', style: SummitText.title.copyWith(fontSize: 16)),
              Text('$confirmed / $total', style: SummitText.price.copyWith(color: SummitColors.accent)),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress.clamp(0, 1),
            backgroundColor: SummitColors.border,
            color: SummitColors.accent,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statChip('Attending', '$confirmed', SummitColors.textPrimary),
              _statChip('Pending', '$pending', SummitColors.textSecondary),
              _statChip('Declined', '$declined', SummitColors.accent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, String count, Color color) {
    return Column(
      children: [
        Text(count, style: SummitText.title.copyWith(color: color, fontSize: 20)),
        const SizedBox(height: 4),
        Text(label, style: SummitText.caption),
      ],
    );
  }
}

