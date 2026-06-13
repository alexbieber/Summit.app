import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';

class CohostsScreen extends ConsumerWidget {
  const CohostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cohostsAsync = ref.watch(cohostsListProvider);

    return EfEventScaffold(
      title: 'Co-hosts',
      floatingActionButton: FloatingActionButton(
        backgroundColor: EfColors.champagneGold,
        onPressed: () => _addCohost(context, ref),
        child: const Icon(Icons.person_add, color: EfColors.backgroundBase),
      ),
      child: cohostsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
        error: (e, _) => Center(child: Text('$e')),
        data: (cohosts) {
          if (cohosts.isEmpty) {
            return Center(child: Text('No co-hosts', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(EfSpacing.marginX),
            itemCount: cohosts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final ch = cohosts[i];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: EfColors.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EfColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: EfColors.accentSubtle,
                      child: Text(ch.userName.isNotEmpty ? ch.userName[0] : '?', style: TextStyle(color: EfColors.accentElectric)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ch.userName, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                          Text(_perms(ch), style: EfText.bodyMd.copyWith(fontSize: 11, color: EfColors.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: EfColors.errorSoft),
                      onPressed: () => _remove(context, ref, ch.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _perms(CoHostModel ch) {
    final parts = <String>[];
    if (ch.canEdit) parts.add('Edit');
    if (ch.canManageGuests) parts.add('Guests');
    if (ch.canManageTasks) parts.add('Tasks');
    if (ch.canScan) parts.add('Scan');
    if (ch.canManageGallery) parts.add('Gallery');
    return parts.isEmpty ? 'No permissions' : parts.join(' · ');
  }

  Future<void> _addCohost(BuildContext context, WidgetRef ref) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final emailController = TextEditingController();
    var canEdit = false;
    var canGuests = true;
    var canTasks = true;
    var canScan = true;
    var canGallery = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: EfColors.surfaceModal,
          title: Text('Add co-host', style: EfText.headlineSm),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: emailController, decoration: const InputDecoration(hintText: 'Email'), style: EfText.bodyMd),
                CheckboxListTile(
                  title: const Text('Edit event'),
                  value: canEdit,
                  onChanged: (v) => setDialogState(() => canEdit = v ?? false),
                ),
                CheckboxListTile(
                  title: const Text('Manage guests'),
                  value: canGuests,
                  onChanged: (v) => setDialogState(() => canGuests = v ?? true),
                ),
                CheckboxListTile(
                  title: const Text('Manage tasks'),
                  value: canTasks,
                  onChanged: (v) => setDialogState(() => canTasks = v ?? true),
                ),
                CheckboxListTile(
                  title: const Text('Scan'),
                  value: canScan,
                  onChanged: (v) => setDialogState(() => canScan = v ?? true),
                ),
                CheckboxListTile(
                  title: const Text('Manage gallery'),
                  value: canGallery,
                  onChanged: (v) => setDialogState(() => canGallery = v ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
          ],
        ),
      ),
    );
    if (ok != true || emailController.text.trim().isEmpty) return;
    try {
      await ref.read(eventsRepositoryProvider).addCohost(eventId, {
        'email': emailController.text.trim(),
        'canEdit': canEdit,
        'canManageGuests': canGuests,
        'canManageTasks': canTasks,
        'canScan': canScan,
        'canManageGallery': canGallery,
      });
      ref.invalidate(cohostsListProvider);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, String coHostId) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    await ref.read(eventsRepositoryProvider).removeCohost(eventId, coHostId);
    ref.invalidate(cohostsListProvider);
  }
}
