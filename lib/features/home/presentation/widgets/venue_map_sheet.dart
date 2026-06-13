import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/discover/event_catalog.dart';
import '../../../../core/location/map_venue.dart';
import '../../../../core/maps/summit_map_categories.dart';
import '../../../../core/models/api_models.dart';
import '../../../../core/theme/summit_palette.dart';
import '../../../../core/theme/summit_theme.dart';
import '../../../../shared/widgets/event_cover_image.dart';

/// Summit expandable venue sheet — hero, address, programs at venue.
class VenueMapSheet extends ConsumerWidget {
  const VenueMapSheet({
    super.key,
    required this.venue,
    required this.userPosition,
    required this.onClose,
    required this.onDirections,
  });

  final SummitMapVenue venue;
  final Position? userPosition;
  final VoidCallback onClose;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final catColor = SummitMapCategories.colorFor(venue.primaryCategory);
    final distance = venue.distanceLabel(userPosition);
    final flagship = venue.flagshipEvent;

    return DraggableScrollableSheet(
      initialChildSize: 0.46,
      minChildSize: 0.32,
      maxChildSize: 0.92,
      snap: true,
      snapSizes: const [0.46, 0.92],
      builder: (context, scrollController) {
        return Material(
          elevation: 16,
          shadowColor: Colors.black38,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          color: c.surfaceElevated,
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.zero,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Stack(
                children: [
                  SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: EventCoverImage(
                      event: flagship,
                      height: 160,
                      fit: BoxFit.cover,
                      fallback: _venueImageFallback(c, catColor),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      onPressed: onClose,
                      style: IconButton.styleFrom(backgroundColor: Colors.black45),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            venue.primaryCategory.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          venue.name,
                          style: SummitText.displayFor(c).copyWith(
                            fontSize: 22,
                            color: Colors.white,
                            shadows: const [Shadow(color: Colors.black45, blurRadius: 8)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.place_outlined, size: 20, color: c.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(venue.fullAddress, style: SummitText.bodyFor(c)),
                              if (distance != null) ...[
                                const SizedBox(height: 4),
                                Text(distance, style: SummitText.captionFor(c).copyWith(color: c.accent)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _StatChip(
                          c: c,
                          icon: Icons.event_available_outlined,
                          label: '${venue.programCount} ${venue.programCount == 1 ? 'program' : 'programs'}',
                        ),
                        const SizedBox(width: 8),
                        _StatChip(
                          c: c,
                          icon: SummitMapCategories.iconFor(venue.primaryCategory),
                          label: venue.primaryCategory,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onDirections,
                            icon: const Icon(Icons.directions_rounded, size: 18),
                            label: const Text('Directions'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => context.push('/events/${flagship.id}'),
                            style: FilledButton.styleFrom(backgroundColor: c.accent),
                            icon: const Icon(Icons.open_in_new_rounded, size: 18),
                            label: const Text('Open'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Programs at this venue',
                      style: SummitText.titleFor(c).copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              ...venue.events.map((raw) {
                final e = EventCatalog.enrichForDisplay(raw);
                return _ProgramRow(event: e, c: c, onTap: () => context.push('/events/${e.id}'));
              }),
              SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
            ],
          ),
        );
      },
    );
  }

  Widget _venueImageFallback(SummitPalette c, Color catColor) {
    return Container(
      color: catColor.withValues(alpha: 0.2),
      child: Center(
        child: Icon(Icons.business_rounded, size: 64, color: catColor.withValues(alpha: 0.7)),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.c, required this.icon, required this.label});

  final SummitPalette c;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.chipBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c.textSecondary),
          const SizedBox(width: 6),
          Text(label, style: SummitText.captionFor(c).copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ProgramRow extends StatelessWidget {
  const _ProgramRow({required this.event, required this.c, required this.onTap});

  final EventSummary event;
  final SummitPalette c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final price = EventCatalog.formatPrice(
      EventCatalog.effectiveMinPrice(event),
      isFree: EventCatalog.eventIsFree(event),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: EventCoverImage(
                      event: event,
                      height: 56,
                      fit: BoxFit.cover,
                      fallback: Container(
                        color: c.chipBg,
                        child: Icon(Icons.event, color: c.textMuted),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: SummitText.titleFor(c).copyWith(fontSize: 14), maxLines: 2),
                      const SizedBox(height: 4),
                      Text(EventCatalog.dateLine(event), style: SummitText.captionFor(c)),
                      const SizedBox(height: 4),
                      Text(price, style: SummitText.captionFor(c).copyWith(color: c.accent, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
