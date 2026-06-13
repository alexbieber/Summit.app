import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  String _filter = 'ALL';
  bool _uploading = false;

  @override
  Widget build(BuildContext context) {
    final galleryAsync = ref.watch(galleryListProvider);

    return EfEventScaffold(
      title: 'Gallery',
      floatingActionButton: _uploading
          ? null
          : FloatingActionButton(
              backgroundColor: EfColors.champagneGold,
              onPressed: _pickAndUpload,
              child: const Icon(Icons.add_photo_alternate, color: EfColors.backgroundBase),
            ),
      child: Column(
        children: [
          _filterChips(),
          Expanded(
            child: galleryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
              error: (e, _) => Center(child: Text('$e')),
              data: (items) {
                final filtered = _filter == 'ALL' ? items : items.where((m) => m.status == _filter).toList();
                if (filtered.isEmpty) {
                  return Center(child: Text('No media', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(EfSpacing.marginX),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _MediaTile(media: filtered[i], onChanged: () => ref.invalidate(galleryListProvider)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 8, EfSpacing.marginX, 8),
      child: Row(
        children: ['ALL', 'APPROVED', 'PENDING'].map((f) {
          final selected = _filter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f),
              selected: selected,
              onSelected: (_) => setState(() => _filter = f),
              selectedColor: EfColors.accentSubtle,
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _pickAndUpload() async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final name = file.name;
      final contentType = file.mimeType ?? 'image/jpeg';
      final upload = await ref.read(galleryRepositoryProvider).uploadUrl(eventId, fileName: name, contentType: contentType);
      await ref.read(galleryRepositoryProvider).uploadFile(upload, bytes, contentType);
      await ref.read(galleryRepositoryProvider).confirm(eventId, {
        'mediaId': upload.mediaId,
        'key': upload.key,
        'kind': 'IMAGE',
        'contentType': contentType,
        'size': bytes.length,
        if (file.name.isNotEmpty) 'caption': file.name,
      });
      ref.invalidate(galleryListProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload complete')));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }
}

class _MediaTile extends ConsumerWidget {
  const _MediaTile({required this.media, required this.onChanged});

  final GalleryMediaModel media;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (media.url != null && media.url!.isNotEmpty)
            Image.network(media.url!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder())
          else
            _placeholder(),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: Colors.black54,
              child: Text(media.status, style: EfText.labelCaps.copyWith(fontSize: 8, color: Colors.white)),
            ),
          ),
          if (media.status == 'PENDING')
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => _approve(ref, context),
                      style: TextButton.styleFrom(backgroundColor: EfColors.successEmerald),
                      child: const Text('Approve', style: TextStyle(fontSize: 11)),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => _reject(ref, context),
                      style: TextButton.styleFrom(backgroundColor: EfColors.brick),
                      child: const Text('Reject', style: TextStyle(fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(color: EfColors.surfaceCard, child: const Icon(Icons.image, size: 48, color: EfColors.outline));

  Future<void> _approve(WidgetRef ref, BuildContext context) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    await ref.read(galleryRepositoryProvider).approve(eventId, media.id);
    onChanged();
  }

  Future<void> _reject(WidgetRef ref, BuildContext context) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    await ref.read(galleryRepositoryProvider).reject(eventId, media.id);
    onChanged();
  }
}
