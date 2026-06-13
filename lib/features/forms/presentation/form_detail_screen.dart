import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';

final formDetailProvider = FutureProvider.family<FormModel, String>((ref, formId) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null) throw ApiException('No event selected');
  return ref.watch(formsRepositoryProvider).get(eventId, formId);
});

final formResponsesProvider = FutureProvider.family<List<FormResponseModel>, String>((ref, formId) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null) return [];
  return ref.watch(formsRepositoryProvider).listResponses(eventId, formId);
});

class FormDetailScreen extends ConsumerWidget {
  const FormDetailScreen({super.key, required this.formId});

  final String formId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formAsync = ref.watch(formDetailProvider(formId));
    final responsesAsync = ref.watch(formResponsesProvider(formId));

    return EfEventScaffold(
      title: 'Form detail',
      actions: [
        IconButton(
          icon: const Icon(Icons.download_outlined),
          onPressed: () => _exportCsv(context, ref),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: EfColors.errorSoft),
          onPressed: () => _deleteForm(context, ref),
        ),
      ],
      child: formAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
        error: (e, _) => Center(child: Text('$e')),
        data: (form) => ListView(
          padding: const EdgeInsets.all(EfSpacing.marginX),
          children: [
            Text(form.title, style: EfText.cormorantTitle),
            const SizedBox(height: 8),
            Text('${form.kind} · ${form.active ? "Active" : "Inactive"}', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text('Active', style: EfText.bodyMd),
              value: form.active,
              activeThumbColor: EfColors.accentElectric,
              onChanged: (v) => _toggleActive(context, ref, v),
            ),
            const SizedBox(height: 24),
            Text('FIELDS', style: EfText.labelCaps),
            const SizedBox(height: 12),
            ...form.fields.map((f) => _fieldCard(f)),
            const SizedBox(height: 32),
            Text('RESPONSES', style: EfText.labelCaps),
            const SizedBox(height: 12),
            responsesAsync.when(
              loading: () => const CircularProgressIndicator(strokeWidth: 2),
              error: (e, _) => Text('$e'),
              data: (responses) {
                if (responses.isEmpty) {
                  return Text('No responses yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary));
                }
                return Column(
                  children: responses.map((r) => _responseCard(r)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldCard(Map<String, dynamic> field) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(child: Text(field['label'] as String? ?? field['id'] as String? ?? 'Field', style: EfText.bodyMd)),
          Text(field['type'] as String? ?? '', style: EfText.labelCaps.copyWith(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _responseCard(FormResponseModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.guestName ?? 'Guest', style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(r.answers.entries.map((e) => '${e.key}: ${e.value}').join(' · '), style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
        ],
      ),
    );
  }

  Future<void> _toggleActive(BuildContext context, WidgetRef ref, bool active) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    try {
      await ref.read(formsRepositoryProvider).update(eventId, formId, {'active': active});
      ref.invalidate(formDetailProvider(formId));
      ref.invalidate(formsListProvider);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    try {
      final csv = await ref.read(formsRepositoryProvider).exportResponsesCsv(eventId, formId);
      await Clipboard.setData(ClipboardData(text: csv));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copied to clipboard')));
      }
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteForm(BuildContext context, WidgetRef ref) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EfColors.surfaceModal,
        title: const Text('Delete form?'),
        content: const Text('All responses will be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(formsRepositoryProvider).delete(eventId, formId);
    ref.invalidate(formsListProvider);
    if (context.mounted) Navigator.pop(context);
  }
}
