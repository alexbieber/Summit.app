import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';

class FormsListScreen extends ConsumerWidget {
  const FormsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formsAsync = ref.watch(formsListProvider);

    return EfEventScaffold(
      title: 'Forms',
      floatingActionButton: FloatingActionButton(
        backgroundColor: EfColors.champagneGold,
        onPressed: () => _createForm(context, ref),
        child: const Icon(Icons.add, color: EfColors.backgroundBase),
      ),
      child: formsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
        error: (e, _) => _error(ref, '$e'),
        data: (forms) {
          if (forms.isEmpty) {
            return Center(child: Text('No forms yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(EfSpacing.marginX),
            itemCount: forms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _FormTile(form: forms[i]),
          );
        },
      ),
    );
  }

  Widget _error(WidgetRef ref, String msg) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(msg, style: EfText.bodyMd),
          TextButton(onPressed: () => ref.invalidate(formsListProvider), child: const Text('Retry')),
        ],
      ),
    );
  }

  Future<void> _createForm(BuildContext context, WidgetRef ref) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final titleController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EfColors.surfaceModal,
        title: Text('New form', style: EfText.headlineSm),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(hintText: 'Form title'),
          style: EfText.bodyMd,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok != true || titleController.text.trim().isEmpty) return;
    try {
      await ref.read(formsRepositoryProvider).create(eventId, {
        'title': titleController.text.trim(),
        'kind': 'RSVP',
        'active': true,
        'fields': [
          {'id': 'meal', 'type': 'select', 'label': 'Meal', 'required': true, 'options': ['Veg', 'Non-veg']},
        ],
      });
      ref.invalidate(formsListProvider);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _FormTile extends StatelessWidget {
  const _FormTile({required this.form});
  final FormModel form;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EfColors.surfaceCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.push('/forms/${form.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EfColors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(Icons.description_outlined, color: form.active ? EfColors.accentElectric : EfColors.textSecondary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(form.title, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                    Text('${form.kind} · ${form.fields.length} fields', style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: form.active ? EfColors.accentSubtle : EfColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(form.active ? 'ACTIVE' : 'OFF', style: EfText.labelCaps.copyWith(fontSize: 9)),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: EfColors.outline),
            ],
          ),
        ),
      ),
    );
  }
}
