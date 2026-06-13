import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers/create_event_provider.dart';

class CreateEventStep1Screen extends ConsumerStatefulWidget {
  const CreateEventStep1Screen({super.key});

  @override
  ConsumerState<CreateEventStep1Screen> createState() => _CreateEventStep1ScreenState();
}

class _CreateEventStep1ScreenState extends ConsumerState<CreateEventStep1Screen> {
  final Color _bgColor = const Color(0xFF0F0F0F);
  final Color _bronzeColor = const Color(0xFFC29C76);
  final Color _cardColor = const Color(0xFF161616);
  final Color _borderColor = const Color(0xFF2A2A2A);

  late final TextEditingController _titleController;
  final _categories = ['Gala', 'Conference', 'Meeting', 'Party', 'Wedding', 'Other'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _titleController.text = ref.read(createEventDraftProvider).title;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    ref.read(createEventDraftProvider.notifier).update(
          (d) => d.copyWith(
            coverBytes: bytes,
            coverFileName: file.name,
            coverContentType: file.mimeType ?? 'image/jpeg',
          ),
        );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(createEventDraftProvider);
    final hasCover = draft.coverBytes != null;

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
            LinearProgressIndicator(value: 0.25, backgroundColor: _borderColor, valueColor: AlwaysStoppedAnimation<Color>(_bronzeColor)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Step 1 of 4', style: TextStyle(color: Color(0xFF8B8B8B), fontSize: 14)),
                    const SizedBox(height: 8),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontFamily: 'Times New Roman', fontSize: 32, fontWeight: FontWeight.w400),
                        children: [
                          TextSpan(text: 'The ', style: TextStyle(color: Colors.white)),
                          TextSpan(text: 'Basics', style: TextStyle(color: Color(0xFFE2CBB4))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: _pickCover,
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _bronzeColor, width: hasCover ? 2 : 1),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: hasCover
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(draft.coverBytes!, fit: BoxFit.cover),
                                  Positioned(
                                    right: 8,
                                    top: 8,
                                    child: IconButton(
                                      style: IconButton.styleFrom(backgroundColor: Colors.black54),
                                      icon: const Icon(Icons.edit, color: Colors.white),
                                      onPressed: _pickCover,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined, color: _bronzeColor, size: 32),
                                  const SizedBox(height: 12),
                                  const Text('Tap to upload cover photo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  const Text('Required before publishing', style: TextStyle(color: Color(0xFF8B8B8B), fontSize: 12)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text('Event Title', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      onChanged: (v) => ref.read(createEventDraftProvider.notifier).update((d) => d.copyWith(title: v)),
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'e.g. Annual Tech Gala 2026',
                        hintStyle: const TextStyle(color: Color(0xFF4A4A4A)),
                        filled: true,
                        fillColor: _cardColor,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: _bronzeColor, width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Category', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((category) {
                        final selected = draft.category == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) => ref.read(createEventDraftProvider.notifier).update((d) => d.copyWith(category: category)),
                          backgroundColor: _cardColor,
                          selectedColor: _bronzeColor.withValues(alpha: 0.15),
                          labelStyle: TextStyle(color: selected ? _bronzeColor : const Color(0xFF8B8B8B), fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
                          side: BorderSide(color: selected ? _bronzeColor : _borderColor),
                        );
                      }).toList(),
                    ),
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
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _bronzeColor, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
            onPressed: () {
              final title = _titleController.text.trim();
              if (title.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an event title')));
                return;
              }
              ref.read(createEventDraftProvider.notifier).update((d) => d.copyWith(title: title));
              context.push('/create-event/step2');
            },
            child: const Text('Next: Date & Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
