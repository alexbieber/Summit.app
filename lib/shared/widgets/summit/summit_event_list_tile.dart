import 'package:flutter/material.dart';

import '../../../core/discover/event_catalog.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/media/summit_stock_media.dart';
import '../../../core/maps/summit_map_categories.dart';
import '../../../core/models/api_models.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../event_cover_image.dart';

/// Premium full-width event row (Summit list style).
class SummitEventListTile extends StatelessWidget {
  const SummitEventListTile({
    super.key,
    required this.event,
    required this.onTap,
    this.bookLabel = 'Register',
  });

  final EventSummary event;
  final VoidCallback onTap;
  final String bookLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final display = EventCatalog.enrichForDisplay(event);
    final thumbW = context.summit.isCompact ? 88.0 : 96.0;
    final thumbH = thumbW / SummitStockMedia.posterAspect;
    final catColor = SummitMapCategories.colorFor(display.category);
    final priceLine = EventCatalog.formatPrice(
      EventCatalog.effectiveMinPrice(display),
      isFree: EventCatalog.eventIsFree(display),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: c.surfaceCard,
        elevation: 0,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: c.border.withValues(alpha: 0.8)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: thumbW,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        EventCoverImage(event: event, height: thumbH, fit: BoxFit.cover),
                        if (display.offerText != null)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: c.success,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                display.offerText!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (display.category != null && display.category!.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                display.category!.toUpperCase(),
                                style: SummitText.labelFor(c).copyWith(color: catColor, fontSize: 9),
                              ),
                            ),
                          Text(
                            display.title,
                            style: SummitText.titleFor(c).copyWith(fontSize: 15, height: 1.2),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.calendar_today_outlined, size: 12, color: c.textMuted),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  EventCatalog.dateLine(display),
                                  style: SummitText.captionFor(c).copyWith(fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.place_outlined, size: 12, color: c.textMuted),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  display.venueLabel,
                                  style: SummitText.captionFor(c).copyWith(fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                priceLine,
                                style: SummitText.titleFor(c).copyWith(
                                  color: c.accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: c.accentSoft,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: c.accent.withValues(alpha: 0.4)),
                                ),
                                child: Text(
                                  bookLabel,
                                  style: SummitText.labelFor(c).copyWith(color: c.accent, fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
