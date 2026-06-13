import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';

class SubEventsScreen extends ConsumerWidget {
  const SubEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subsAsync = ref.watch(subEventsListProvider);

    return EfEventScaffold(
      title: 'Sub-events',
      floatingActionButton: FloatingActionButton(
        backgroundColor: EfColors.champagneGold,
        onPressed: () => _createSubEvent(context, ref),
        child: const Icon(Icons.add, color: EfColors.backgroundBase),
      ),
      child: subsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
        error: (e, _) => Center(child: Text('$e')),
        data: (subs) {
          if (subs.isEmpty) {
            return Center(child: Text('No sub-events', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(EfSpacing.marginX),
            itemCount: subs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _SubEventTile(sub: subs[i]),
          );
        },
      ),
    );
  }

  Future<void> _createSubEvent(BuildContext context, WidgetRef ref) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final titleController = TextEditingController();
    final imageKeyController = TextEditingController(text: 'events/$eventId/gallery/placeholder.jpg');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EfColors.surfaceModal,
        title: Text('New sub-event', style: EfText.headlineSm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Title'), style: EfText.bodyMd),
            TextField(controller: imageKeyController, decoration: const InputDecoration(hintText: 'Image key (required)'), style: EfText.bodyMd),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok != true || titleController.text.trim().isEmpty) return;
    try {
      await ref.read(subEventsRepositoryProvider).create(eventId, {
        'title': titleController.text.trim(),
        'imageKey': imageKeyController.text.trim(),
        'ticketRequired': false,
      });
      ref.invalidate(subEventsListProvider);
      ref.invalidate(scannerInitProvider);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _SubEventTile extends ConsumerWidget {
  const _SubEventTile({required this.sub});
  final SubEventModel sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fmt = DateFormat('MMM d, h:mm a');
    final timeLabel = sub.startAt != null ? fmt.format(sub.startAt!) : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          const Icon(Icons.event, color: EfColors.champagneGold),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sub.title, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                if (timeLabel.isNotEmpty) Text(timeLabel, style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
                if (sub.venue != null) Text(sub.venue!, style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: EfColors.errorSoft),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EfColors.surfaceModal,
        title: const Text('Delete sub-event?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(subEventsRepositoryProvider).delete(eventId, sub.id);
    ref.invalidate(subEventsListProvider);
    ref.invalidate(scannerInitProvider);
  }
}
