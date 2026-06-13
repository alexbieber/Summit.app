import '../models/api_models.dart';

/// Curated poster-style imagery (Unsplash) + local demo assets for Summit layouts.
abstract final class SummitStockMedia {
  /// Portrait poster aspect used on cards and list thumbs (width : height).
  static const double posterAspect = 2 / 3;

  static String? coverUrlFor(EventSummary event) {
    if (event.coverImageUrl != null && event.coverImageUrl!.isNotEmpty) {
      return event.coverImageUrl;
    }
    final local = _localDemoAsset(event.id);
    if (local != null) return local;
    return _remoteById[event.id] ?? _remoteByCategory(event.category);
  }

  static String? _localDemoAsset(String id) {
    const ids = {
      'demo-1',
      'demo-2',
      'demo-3',
      'demo-4',
      'demo-5',
      'demo-6',
      'demo-7',
      'demo-8',
    };
    if (ids.contains(id)) return 'assets/images/events/$id.jpg';
    return null;
  }

  static const _remoteById = <String, String>{
    'demo-1':
        'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=900&h=1350&fit=crop&q=80',
    'demo-2':
        'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=900&h=1350&fit=crop&q=80',
    'demo-3':
        'https://images.unsplash.com/photo-1556761175-b413da4baf72?w=900&h=1350&fit=crop&q=80',
    'demo-4':
        'https://images.unsplash.com/photo-1511578314322-379afb476865?w=900&h=1350&fit=crop&q=80',
    'demo-5':
        'https://images.unsplash.com/photo-1515187029135-18ee286d815b?w=900&h=1350&fit=crop&q=80',
    'demo-6':
        'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=900&h=1350&fit=crop&q=80',
    'demo-7':
        'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=900&h=1350&fit=crop&q=80',
    'demo-8':
        'https://images.unsplash.com/photo-1552664730-d307ca884978?w=900&h=1350&fit=crop&q=80',
  };

  static String? _remoteByCategory(String? category) {
    final c = (category ?? '').toLowerCase();
    if (c.contains('conference') || c.contains('summit')) {
      return 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=900&h=1350&fit=crop&q=80';
    }
    if (c.contains('workshop') || c.contains('training')) {
      return 'https://images.unsplash.com/photo-1515187029135-18ee286d815b?w=900&h=1350&fit=crop&q=80';
    }
    if (c.contains('network')) {
      return 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=900&h=1350&fit=crop&q=80';
    }
    if (c.contains('offsite') || c.contains('retreat')) {
      return 'https://images.unsplash.com/photo-1528605248644-20dd835a6f0d?w=900&h=1350&fit=crop&q=80';
    }
    if (c.contains('launch') || c.contains('product')) {
      return 'https://images.unsplash.com/photo-1556761175-5973de0aef25?w=900&h=1350&fit=crop&q=80';
    }
    if (c.contains('town hall')) {
      return 'https://images.unsplash.com/photo-1552664730-d307ca884978?w=900&h=1350&fit=crop&q=80';
    }
    return 'https://images.unsplash.com/photo-1511578314322-379afb476865?w=900&h=1350&fit=crop&q=80';
  }

  static const mapPromoBanner = 'assets/images/discover/map_promo.jpg';
}
