import 'package:flutter/material.dart';

import '../../../../core/discover/event_catalog.dart';
import '../../../../core/layout/summit_responsive.dart';
import '../../../../core/models/api_models.dart';
import '../../../../core/theme/summit_palette.dart';
import '../../../../core/theme/summit_theme.dart';
import '../../event_cover_image.dart';

/// Full-width Summit hero carousel for top picks.
class SummitDiscoverHeroCarousel extends StatefulWidget {
  const SummitDiscoverHeroCarousel({
    super.key,
    required this.events,
    required this.onTap,
  });

  final List<EventSummary> events;
  final void Function(EventSummary event) onTap;

  @override
  State<SummitDiscoverHeroCarousel> createState() => _SummitDiscoverHeroCarouselState();
}

class _SummitDiscoverHeroCarouselState extends State<SummitDiscoverHeroCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.92);
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.events.isEmpty) return const SizedBox.shrink();

    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    final height = (context.summit.width - h * 2) * 0.52;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(h, 8, h, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'SPOTLIGHT',
                  style: SummitText.labelFor(c).copyWith(color: Colors.white, fontSize: 9),
                ),
              ),
              const SizedBox(width: 10),
              Text('Top picks for you', style: SummitText.titleFor(c).copyWith(fontSize: 18)),
            ],
          ),
        ),
        SizedBox(
          height: height.clamp(200.0, 280.0),
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.events.length.clamp(0, 6),
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) {
              final pad = i == 0 ? EdgeInsets.only(left: h, right: 6) : const EdgeInsets.symmetric(horizontal: 6);
              return Padding(
                padding: pad,
                child: _HeroCard(
                  event: widget.events[i],
                  onTap: () => widget.onTap(widget.events[i]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.events.length.clamp(0, 6),
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _index == i ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _index == i ? c.accent : c.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.event, required this.onTap});

  final EventSummary event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final display = EventCatalog.enrichForDisplay(event);
    final price = EventCatalog.formatPrice(
      EventCatalog.effectiveMinPrice(display),
      isFree: EventCatalog.eventIsFree(display),
    );

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventCoverImage(
              event: event,
              fit: BoxFit.cover,
              fallback: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.accent.withValues(alpha: 0.5), c.surfaceCard],
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.75),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (display.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        display.category!.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    display.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SummitText.displayFor(c).copyWith(
                      fontSize: 20,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    EventCatalog.dateLine(display),
                    style: SummitText.captionFor(c).copyWith(color: Colors.white70),
                  ),
                  if (display.venueLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      display.venueLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SummitText.captionFor(c).copyWith(color: Colors.white60, fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Register',
                          style: SummitText.labelFor(c).copyWith(color: Colors.white, fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(price, style: SummitText.titleFor(c).copyWith(color: Colors.white, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
