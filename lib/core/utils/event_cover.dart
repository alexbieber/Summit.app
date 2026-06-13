import '../media/summit_stock_media.dart';
import '../models/api_models.dart';

/// Resolves a display URL for an event cover from API fields.
String? eventCoverDisplayUrl(EventSummary event, {String? resolvedFromGallery}) {
  if (resolvedFromGallery != null && resolvedFromGallery.isNotEmpty) {
    return resolvedFromGallery;
  }
  if (event.coverImageUrl != null && event.coverImageUrl!.isNotEmpty) {
    return event.coverImageUrl;
  }
  final key = event.coverImageKey;
  if (key != null && key.isNotEmpty) {
    if (key.startsWith('http://') || key.startsWith('https://')) return key;
    if (key.startsWith('assets/')) return key;
  }
  return SummitStockMedia.coverUrlFor(event);
}

/// Finds cover URL in gallery items by matching [coverImageKey].
String? coverUrlFromGallery(String? coverImageKey, List<GalleryMediaModel> media) {
  if (coverImageKey == null || coverImageKey.isEmpty) return null;
  for (final m in media) {
    if (m.key == coverImageKey && m.url != null && m.url!.isNotEmpty) {
      return m.url;
    }
  }
  final approved = media.where((m) => m.status == 'APPROVED' && m.url != null).toList();
  if (approved.isNotEmpty) return approved.first.url;
  return null;
}
