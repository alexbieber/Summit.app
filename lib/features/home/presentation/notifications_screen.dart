import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

/// Registration updates and event reminders for delegates.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        title: const Text('Updates'),
      ),
      body: SummitResponsiveBody(
        child: bookingsAsync.when(
          loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
          error: (e, _) => Center(child: Text('$e', style: SummitText.bodyFor(c))),
          data: (bookings) {
            if (bookings.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(context.summit.horizontalMargin + 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_none_rounded, size: 64, color: c.textMuted.withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      Text('No updates yet', style: SummitText.titleFor(c)),
                      const SizedBox(height: 8),
                      Text(
                        'Registration confirmations and program reminders will show up here.',
                        textAlign: TextAlign.center,
                        style: SummitText.captionFor(c),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => context.go('/home'),
                        style: FilledButton.styleFrom(backgroundColor: c.accent),
                        child: const Text('Browse programs'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.fromLTRB(
                context.summit.horizontalMargin,
                8,
                context.summit.horizontalMargin,
                32,
              ),
              itemCount: bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final e = bookings[i];
                final status = (e.rsvpStatus ?? 'CONFIRMED').toUpperCase();
                final date = e.startAt != null
                    ? DateFormat('EEE, d MMM').format(e.startAt!)
                    : 'Date TBD';
                return _NoticeTile(
                  icon: status == 'CONFIRMED' ? Icons.confirmation_number : Icons.schedule,
                  title: status == 'CONFIRMED' ? 'Registration confirmed' : 'Complete registration',
                  subtitle: '${e.title} · $date',
                  onTap: () => context.push('/events/${e.id}'),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return Material(
      color: c.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: c.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: c.accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: SummitText.bodyFor(c).copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: SummitText.captionFor(c), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right, color: c.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
