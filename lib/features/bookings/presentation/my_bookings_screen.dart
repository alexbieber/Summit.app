import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/models/api_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/discover/summit_booking.dart';
import '../../../core/utils/user_error.dart';
import '../../home/presentation/summit_shell.dart';
import 'summit_ticket_pass_sheet.dart';

/// Delegate registrations & RSVP passes for corporate programs.
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final c = context.summitPalette;

    return SummitShell(
      currentIndex: 2,
      child: bookingsAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => _Message(
          title: 'Could not load registrations',
          body: userFacingError(e),
          action: 'Retry',
          onAction: () => ref.invalidate(myBookingsProvider),
        ),
        data: (bookings) => _BookingsList(bookings: bookings),
      ),
    );
  }
}

class _BookingsList extends ConsumerWidget {
  const _BookingsList({required this.bookings});

  final List<EventSummary> bookings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    final upcoming = bookings.where((e) {
      final s = e.startAt;
      return s == null || !s.isBefore(DateTime.now().subtract(const Duration(hours: 6)));
    }).toList();
    final past = bookings.where((e) {
      final s = e.startAt;
      return s != null && s.isBefore(DateTime.now().subtract(const Duration(hours: 6)));
    }).toList();

    if (bookings.isEmpty) {
      return _Message(
        title: 'No registrations yet',
        body: 'Browse corporate programs on Summit and register — they\'ll appear here with your pass.',
        action: 'Browse programs',
        onAction: () => context.go('/home'),
      );
    }

    return RefreshIndicator(
      color: c.accent,
      onRefresh: () async {
        ref.invalidate(myBookingsProvider);
        ref.invalidate(eventsFeedProvider);
        await ref.read(myBookingsProvider.future);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(h, 8, h, 100),
        children: [
          Text('My registrations', style: SummitText.displayFor(c).copyWith(fontSize: 28)),
          const SizedBox(height: 4),
          Text('Delegate passes & RSVPs for your business events', style: SummitText.captionFor(c)),
          const SizedBox(height: 20),
          if (upcoming.isNotEmpty) ...[
            Text('Upcoming', style: SummitText.titleFor(c)),
            const SizedBox(height: 12),
            ...upcoming.map((e) => _BookingTile(event: e)),
          ],
          if (past.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Past', style: SummitText.titleFor(c)),
            const SizedBox(height: 12),
            ...past.map((e) => _BookingTile(event: e, dimmed: true)),
          ],
        ],
      ),
    );
  }
}

class _BookingTile extends ConsumerWidget {
  const _BookingTile({required this.event, this.dimmed = false});

  final EventSummary event;
  final bool dimmed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final status = (event.rsvpStatus ?? 'PENDING').toUpperCase();
    final date = event.startAt != null ? DateFormat('EEE, d MMM · h:mm a').format(event.startAt!) : 'Date TBD';

    return Opacity(
      opacity: dimmed ? 0.65 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: c.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _open(context, ref),
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: c.border), borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event.title, style: SummitText.titleFor(c).copyWith(fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(date, style: SummitText.captionFor(c)),
                        const SizedBox(height: 6),
                        Text(
                          _statusLabel(status),
                          style: SummitText.labelFor(c).copyWith(
                            color: status == 'CONFIRMED' ? c.success : c.accent,
                            fontSize: 10,
                          ),
                        ),
                        if (status == 'CONFIRMED') ...[
                          const SizedBox(height: 10),
                          TextButton.icon(
                            onPressed: () => SummitTicketPassSheet.show(context, ref, event),
                            icon: Icon(Icons.qr_code_2, size: 18, color: c.accent),
                            label: Text('View pass', style: TextStyle(color: c.accent, fontWeight: FontWeight.w600)),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: c.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'CONFIRMED':
        return 'CONFIRMED · View pass';
      case 'DECLINED':
        return 'DECLINED';
      default:
        return 'COMPLETE BOOKING';
    }
  }

  void _open(BuildContext context, WidgetRef ref) {
    final status = (event.rsvpStatus ?? '').toUpperCase();
    if (status == 'CONFIRMED') {
      SummitTicketPassSheet.show(context, ref, event);
      return;
    }
    if (event.inviteToken != null && event.inviteToken!.isNotEmpty) {
      SummitBooking.start(context, ref, event);
    } else {
      context.push('/events/${event.id}');
    }
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.summit.horizontalMargin + 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.confirmation_number_outlined, size: 56, color: c.textMuted.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(title, style: SummitText.titleFor(c), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(body, textAlign: TextAlign.center, style: SummitText.captionFor(c)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(backgroundColor: c.accent),
              child: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}
