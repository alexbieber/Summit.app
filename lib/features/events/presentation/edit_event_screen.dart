import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';

class EditEventScreen extends ConsumerStatefulWidget {
  const EditEventScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends ConsumerState<EditEventScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _venueController = TextEditingController();
  final _addressController = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _venueController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final event = await ref.read(eventsRepositoryProvider).getEvent(widget.eventId);
      _titleController.text = event.title;
      _descController.text = event.description ?? '';
      _venueController.text = event.venue?['name'] as String? ?? '';
      _addressController.text = event.venue?['address'] as String? ?? '';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(eventsRepositoryProvider).updateEvent(widget.eventId, {
        'title': title,
        'description': _descController.text.trim(),
        'venue': {
          'name': _venueController.text.trim(),
          'address': _addressController.text.trim(),
        },
      });
      ref.invalidate(selectedEventProvider);
      ref.invalidate(eventsFeedProvider);
      if (mounted) context.pop();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: EfColors.backgroundBase,
        foregroundColor: EfColors.textPrimary,
        title: Text('Edit event', style: EfText.headlineSm),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save', style: TextStyle(color: EfColors.champagneGold)),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: EfColors.accentElectric))
          : ListView(
              padding: const EdgeInsets.all(EfSpacing.marginX),
              children: [
                TextField(
                  controller: _titleController,
                  style: EfText.bodyMd,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _descController,
                  style: EfText.bodyMd,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _venueController,
                  style: EfText.bodyMd,
                  decoration: const InputDecoration(labelText: 'Venue name'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _addressController,
                  style: EfText.bodyMd,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 24),
                Text(
                  'To change date or cover, use create flow fields in a future update or recreate draft.',
                  style: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
    );
  }
}
