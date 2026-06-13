import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/api_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/event_cover.dart';
import 'summit/discover/summit_discover_image.dart';

/// Event hero/cover image resolved via gallery when only [coverImageKey] exists.
class EventCoverImage extends ConsumerWidget {
  const EventCoverImage({
    super.key,
    required this.event,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallback,
  });

  final EventSummary event;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = eventCoverDisplayUrl(event);
    if (sync != null) {
      return _box(child: _coverImage(sync));
    }

    final urlAsync = ref.watch(eventCoverUrlProvider(event.id));
    return urlAsync.when(
      loading: () => _box(child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
      error: (_, __) => _fallbackWidget(),
      data: (url) {
        final resolved = eventCoverDisplayUrl(event, resolvedFromGallery: url);
        if (resolved != null) return _box(child: _coverImage(resolved));
        return _fallbackWidget();
      },
    );
  }

  Widget _coverImage(String source) {
    return SummitDiscoverImage(
      source: source,
      height: height,
      fit: fit,
    );
  }

  Widget _fallbackWidget() {
    return _box(
      child: fallback ??
          Container(
            color: const Color(0xFF161616),
            alignment: Alignment.center,
            child: const Icon(Icons.event, size: 48, color: Color(0xFF8B8B8B)),
          ),
    );
  }

  Widget _box({required Widget child}) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: child,
      ),
    );
  }
}
