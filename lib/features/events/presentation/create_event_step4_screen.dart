import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/create_event_provider.dart';
import 'create_event_submit.dart';

class CreateEventStep4Screen extends ConsumerStatefulWidget {
  const CreateEventStep4Screen({super.key});

  @override
  ConsumerState<CreateEventStep4Screen> createState() => _CreateEventStep4ScreenState();
}

class _CreateEventStep4ScreenState extends ConsumerState<CreateEventStep4Screen> {
  final Color _bgColor = const Color(0xFF0F0F0F);
  final Color _bronzeColor = const Color(0xFFC29C76);
  final Color _cardColor = const Color(0xFF161616);
  final Color _borderColor = const Color(0xFF2A2A2A);

  late final TextEditingController _descController;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _descController.text = ref.read(createEventDraftProvider).description;
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool publish}) async {
    if (_submitting) return;
    ref.read(createEventDraftProvider.notifier).update(
          (d) => d.copyWith(description: _descController.text),
        );
    final draft = ref.read(createEventDraftProvider);

    if (publish && draft.coverBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a cover photo in Step 1 before publishing')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final event = await submitCreateEvent(ref, draft: draft, publish: publish);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(publish ? 'Event published!' : 'Event saved as draft')),
      );
      context.go('/events/${event.id}');
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (mounted) {
        final msg = e.toString();
        final friendly = msg.contains('status code of 400')
            ? 'Could not save event. Check date, time, and venue details.'
            : msg;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendly)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(createEventDraftProvider);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: const Text('Create Event', style: TextStyle(color: Colors.white, fontSize: 16)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: 1, backgroundColor: _borderColor, valueColor: AlwaysStoppedAnimation<Color>(_bronzeColor)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Step 4 of 4', style: TextStyle(color: Color(0xFF8B8B8B), fontSize: 14)),
                    const SizedBox(height: 8),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontFamily: 'Times New Roman', fontSize: 32),
                        children: [
                          TextSpan(text: 'Additional ', style: TextStyle(color: Colors.white)),
                          TextSpan(text: 'Details', style: TextStyle(color: Color(0xFFE2CBB4))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text('Description', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descController,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'Tell your guests what the event is about...',
                        hintStyle: const TextStyle(color: Color(0xFF4A4A4A)),
                        filled: true,
                        fillColor: _cardColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: _bronzeColor, width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Plus Ones Allowed', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                                SizedBox(height: 4),
                                Text('Guests can bring additional people', style: TextStyle(color: Color(0xFF8B8B8B), fontSize: 12)),
                              ],
                            ),
                          ),
                          Switch(
                            value: draft.plusOnesAllowed,
                            onChanged: (v) => ref.read(createEventDraftProvider.notifier).update(
                                  (d) => d.copyWith(plusOnesAllowed: v, plusXGlobal: v ? (d.plusXGlobal == 0 ? 1 : d.plusXGlobal) : 0),
                                ),
                            activeTrackColor: _bronzeColor,
                          ),
                        ],
                      ),
                    ),
                    if (draft.plusOnesAllowed) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text('Max plus-ones:', style: TextStyle(color: Colors.white)),
                          const SizedBox(width: 16),
                          IconButton(
                            onPressed: () => ref.read(createEventDraftProvider.notifier).update(
                                  (d) => d.copyWith(plusXGlobal: (d.plusXGlobal - 1).clamp(1, 10)),
                                ),
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.white),
                          ),
                          Text('${draft.plusXGlobal}', style: const TextStyle(color: Colors.white, fontSize: 18)),
                          IconButton(
                            onPressed: () => ref.read(createEventDraftProvider.notifier).update(
                                  (d) => d.copyWith(plusXGlobal: (d.plusXGlobal + 1).clamp(1, 10)),
                                ),
                            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: _bgColor, border: Border(top: BorderSide(color: _borderColor))),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: BorderSide(color: _borderColor), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                onPressed: _submitting ? null : () => _submit(publish: false),
                child: Text(_submitting ? 'Saving…' : 'Save as Draft', style: const TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: _bronzeColor, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                onPressed: _submitting ? null : () => _submit(publish: true),
                child: Text(_submitting ? 'Publishing…' : 'Publish Event', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
