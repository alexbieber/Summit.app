import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';

class RsvpMonitorScreen extends ConsumerWidget {
  const RsvpMonitorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rsvpsAsync = ref.watch(eventRsvpsProvider);
    final guestsAsync = ref.watch(guestsListProvider);

    return EfEventScaffold(
      title: 'RSVP monitor',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(EfSpacing.marginX),
            child: EfGoldButton(
              label: 'Send bulk invites',
              onPressed: () => _bulkInvite(context, ref, guestsAsync),
            ),
          ),
          Expanded(
            child: rsvpsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
              error: (e, _) => Center(child: Text('$e')),
              data: (rsvps) {
                if (rsvps.isEmpty) {
                  return Center(child: Text('No RSVPs yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
                  itemCount: rsvps.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _RsvpRow(record: rsvps[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _bulkInvite(BuildContext context, WidgetRef ref, AsyncValue<List<GuestModel>> guestsAsync) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final guests = guestsAsync.valueOrNull ?? [];
    if (guests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add guests first')));
      return;
    }
    final ids = guests.map((g) => g.id).toList();
    try {
      final result = await ref.read(rsvpRepositoryProvider).bulkInvites(eventId, ids);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sent ${result['sent'] ?? ids.length} invites')),
        );
      }
      ref.invalidate(guestsListProvider);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _RsvpRow extends StatelessWidget {
  const _RsvpRow({required this.record});
  final RsvpRecordModel record;

  Color _color(String status) {
    switch (status) {
      case 'CONFIRMED':
        return EfColors.successEmerald;
      case 'DECLINED':
        return EfColors.brick;
      default:
        return EfColors.warningAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.guestName, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                if (record.plusCount != null && record.plusCount! > 0)
                  Text('+${record.plusCount} guests', style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
              ],
            ),
          ),
          Text(record.status, style: EfText.labelCaps.copyWith(fontSize: 10, color: _color(record.status))),
          if (record.checkedIn) ...[
            const SizedBox(width: 8),
            const Icon(Icons.how_to_reg, size: 18, color: EfColors.successEmerald),
          ],
        ],
      ),
    );
  }
}
