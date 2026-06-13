import 'package:flutter/material.dart';
import '../../../core/discover/event_catalog.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/media/summit_stock_media.dart';
import '../../../core/models/api_models.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../event_cover_image.dart';

/// Horizontal Summit-style event card (image + meta + price line).
class SummitEventCard extends StatelessWidget {
  const SummitEventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.width = 260,
    this.badge,
    this.bookLabel = 'Book',
  });

  final EventSummary event;
  final VoidCallback onTap;
  final double width;
  final String? badge;
  final String bookLabel;

  /// Estimated card height for carousel sizing (keep in sync with [build]).
  static double heightForWidth(double cardWidth) {
    final imageH = cardWidth / SummitStockMedia.posterAspect;
    return imageH.clamp(140.0, 220.0) + 108 + 2;
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.summit;
    final c = context.summitPalette;
    final cardWidth = width == 260 ? layout.carouselCardWidth : width;
    var imageHeight = (cardWidth / SummitStockMedia.posterAspect).clamp(140.0, 220.0);
    final display = EventCatalog.enrichForDisplay(event);
    final dateLine = EventCatalog.dateLine(display);
    final priceLine = EventCatalog.formatPrice(
      EventCatalog.effectiveMinPrice(display),
      isFree: EventCatalog.eventIsFree(display),
    );
    final offer = display.offerText;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        if (maxH.isFinite && maxH > 0 && maxH < heightForWidth(cardWidth)) {
          const textMin = 100.0;
          imageHeight = (maxH - textMin - 2).clamp(72.0, imageHeight);
        }
        return SizedBox(
          width: cardWidth,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: c.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border.withValues(alpha: 0.7)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Stack(
                children: [
                  SizedBox(
                    height: imageHeight,
                    width: double.infinity,
                    child: EventCoverImage(event: event, height: imageHeight, fit: BoxFit.cover),
                  ),
                  if (badge != null || offer != null)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: offer != null ? Colors.green.shade700 : c.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          offer ?? badge!,
                          style: SummitText.labelFor(c).copyWith(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLine,
                      style: SummitText.captionFor(c).copyWith(fontSize: 11, height: 1.2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.title,
                      style: SummitText.titleFor(c).copyWith(fontSize: 13, height: 1.15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (event.venueLabel.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        event.venueLabel,
                        style: SummitText.captionFor(c).copyWith(fontSize: 11, height: 1.2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            priceLine,
                            style: SummitText.labelFor(c).copyWith(color: c.textPrimary, fontSize: 11, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(bookLabel, style: SummitText.captionFor(c).copyWith(color: c.accent, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
