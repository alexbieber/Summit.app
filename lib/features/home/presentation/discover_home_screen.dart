import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/discover/discover_filter.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/models/api_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/utils/user_error.dart';
import '../../../core/discover/discover_assets.dart';
import '../../../core/media/summit_stock_media.dart';
import '../../../shared/widgets/summit/discover/summit_discover_category_rail.dart';
import '../../../shared/widgets/summit/discover/summit_discover_image.dart';
import '../../../shared/widgets/summit/discover/summit_discover_header.dart';
import '../../../shared/widgets/summit/discover/summit_discover_hero_carousel.dart';
import '../../../shared/widgets/summit/discover/summit_discover_quick_actions.dart';
import '../../../shared/widgets/summit/discover/summit_discover_skeleton.dart';
import '../../../shared/widgets/summit/summit_event_card.dart';
import '../../../shared/widgets/summit/summit_event_list_tile.dart';
import '../../../shared/widgets/summit/summit_filters_sheet.dart';
import '../../../shared/widgets/summit/summit_section_header.dart';
import 'summit_shell.dart';

class DiscoverHomeScreen extends ConsumerStatefulWidget {
  const DiscoverHomeScreen({super.key});

  @override
  ConsumerState<DiscoverHomeScreen> createState() => _DiscoverHomeScreenState();
}

class _DiscoverHomeScreenState extends ConsumerState<DiscoverHomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(discoverEventsProvider).valueOrNull == null) {
        ref.read(discoverEventsProvider.future);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventSummary> _searchFilter(List<EventSummary> events) {
    if (_query.isEmpty) return events;
    final q = _query.toLowerCase();
    return events.where((e) {
      return e.title.toLowerCase().contains(q) ||
          e.venueLabel.toLowerCase().contains(q) ||
          e.artists.any((a) => a.toLowerCase().contains(q)) ||
          (e.category ?? '').toLowerCase().contains(q);
    }).toList();
  }

  void _openEvent(EventSummary event) {
    context.push('/events/${event.id}');
  }

  void _setGenre(String genre) {
    ref.read(discoverFilterProvider.notifier).setGenre(genre);
  }

  void _setWhen(DiscoverWhen when) {
    ref.read(discoverFilterProvider.notifier).setWhen(when);
  }

  @override
  Widget build(BuildContext context) {
    final filteredAsync = ref.watch(filteredDiscoverProvider);
    final filter = ref.watch(discoverFilterProvider);
    final isGuest = ref.watch(authSessionProvider).valueOrNull == null;

    return SummitShell(
      currentIndex: 0,
      child: filteredAsync.when(
        loading: () => const SummitDiscoverSkeleton(),
        error: (e, _) => _errorState(userFacingError(e)),
        data: (events) => _buildDiscover(context, _searchFilter(events), filter, isGuest),
      ),
    );
  }

  Widget _errorState(String message) {
    final c = context.summitPalette;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SummitDiscoverHeader(
            searchController: _searchController,
            onSearchChanged: (v) => setState(() => _query = v.trim()),
            onFilterTap: () => SummitFiltersSheet.show(context),
          ),
        ),
        SliverFillRemaining(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_rounded, size: 56, color: c.textMuted),
                  const SizedBox(height: 16),
                  Text('Could not load programs', style: SummitText.titleFor(c)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center, style: SummitText.captionFor(c)),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => ref.invalidate(discoverEventsProvider),
                    style: FilledButton.styleFrom(backgroundColor: c.accent),
                    child: const Text('Retry'),
                  ),
                  TextButton(onPressed: _loadDemoCatalog, child: const Text('Try Demo mode')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _loadDemoCatalog() async {
    await ref.read(authRepositoryProvider).signInDemo();
    ref.invalidate(authSessionProvider);
    ref.invalidate(discoverEventsProvider);
    ref.invalidate(eventsMapMarkersProvider);
  }

  Widget _buildDiscover(
    BuildContext context,
    List<EventSummary> events,
    DiscoverFilterState filter,
    bool isGuest,
  ) {
    final layout = context.summit;
    final c = context.summitPalette;
    final h = layout.horizontalMargin;

    final spotlight = events.take(5).toList();
    final conferences = events
        .where((e) {
          final cat = (e.category ?? '').toLowerCase();
          return cat.contains('conference') || cat.contains('summit');
        })
        .take(10)
        .toList();
    final workshops = events
        .where((e) {
          final cat = (e.category ?? '').toLowerCase();
          return cat.contains('workshop') || cat.contains('training');
        })
        .take(10)
        .toList();
    final networking = events
        .where((e) => (e.category ?? '').toLowerCase().contains('network'))
        .take(8)
        .toList();

    final quickActions = SummitDiscoverQuickActions.defaults(
      context,
      onGenre: _setGenre,
      onWhen: _setWhen,
    );

    return RefreshIndicator(
      color: c.accent,
      onRefresh: () async {
        ref.invalidate(discoverEventsProvider);
        ref.invalidate(eventsMapMarkersProvider);
        await ref.read(discoverEventsProvider.future);
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SummitDiscoverHeader(
              searchController: _searchController,
              onSearchChanged: (v) => setState(() => _query = v.trim()),
              onFilterTap: () => SummitFiltersSheet.show(context),
            ),
          ),
          if (isGuest)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(h, 4, h, 0),
                child: _GuestBanner(onSignIn: () => context.push('/login')),
              ),
            ),
          if (filter.hasActiveFilters)
            SliverToBoxAdapter(child: _ActiveFiltersChip(onEdit: () => SummitFiltersSheet.show(context))),
          SliverToBoxAdapter(child: SummitDiscoverQuickActions(actions: quickActions)),
          if (events.isEmpty)
            SliverFillRemaining(child: _emptyState(context))
          else ...[
            if (spotlight.isNotEmpty && _query.isEmpty)
              SliverToBoxAdapter(
                child: SummitDiscoverHeroCarousel(
                  events: spotlight,
                  onTap: _openEvent,
                ),
              ),
            SliverToBoxAdapter(
              child: SummitDiscoverCategoryRail(
                selected: filter.genre,
                onSelected: _setGenre,
              ),
            ),
            if (_query.isEmpty) ...[
              SliverToBoxAdapter(child: _MapPromoBanner(onTap: () => context.go('/map'))),
              if (conferences.isNotEmpty && filter.genre == 'All')
                ..._carouselSection(
                  layout,
                  title: 'Conferences & summits',
                  subtitle: 'Leadership, industry forums & keynotes',
                  events: conferences,
                  seeAll: () => _setGenre('Conference'),
                ),
              if (workshops.isNotEmpty && filter.genre == 'All')
                ..._carouselSection(
                  layout,
                  title: 'Workshops & training',
                  subtitle: 'Upskill your teams',
                  events: workshops,
                  seeAll: () => _setGenre('Workshop'),
                ),
              if (networking.isNotEmpty && filter.genre == 'All')
                ..._carouselSection(
                  layout,
                  title: 'Networking evenings',
                  subtitle: 'CXO mixers & B2B meetups',
                  events: networking,
                  seeAll: () => _setGenre('Networking'),
                ),
            ],
            SliverToBoxAdapter(
              child: SummitSectionHeader(
                title: _query.isEmpty ? 'All programs' : 'Search results',
                subtitle: '${events.length} ${events.length == 1 ? 'event' : 'events'}',
                actionLabel: 'Filters',
                onAction: () => SummitFiltersSheet.show(context),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: h),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => SummitEventListTile(
                    event: events[i],
                    onTap: () => _openEvent(events[i]),
                  ),
                  childCount: events.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ],
      ),
    );
  }

  List<Widget> _carouselSection(
    SummitLayout layout, {
    required String title,
    required String subtitle,
    required List<EventSummary> events,
    required VoidCallback seeAll,
  }) {
    return [
      SliverToBoxAdapter(
        child: SummitSectionHeader(
          title: title,
          subtitle: subtitle,
          actionLabel: 'See all',
          onAction: seeAll,
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: layout.carouselHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: layout.horizontalMargin),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) => SummitEventCard(
              event: events[i],
              width: layout.carouselCardWidth,
              bookLabel: 'Register',
              onTap: () => _openEvent(events[i]),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _emptyState(BuildContext context) {
    final c = context.summitPalette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy_rounded, size: 64, color: c.textMuted.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text('No programs found', style: SummitText.displayFor(c).copyWith(fontSize: 22)),
            const SizedBox(height: 8),
            Text(
              'Try another city, clear filters, or explore in Demo mode.',
              textAlign: TextAlign.center,
              style: SummitText.captionFor(c),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loadDemoCatalog,
              style: FilledButton.styleFrom(backgroundColor: c.accent),
              child: const Text('Load demo programs'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.accent.withValues(alpha: 0.2), c.surfaceCard],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, color: c.accent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sign in for delegate passes', style: SummitText.titleFor(c).copyWith(fontSize: 14)),
                Text('Save programs & register in one tap', style: SummitText.captionFor(c)),
              ],
            ),
          ),
          FilledButton(
            onPressed: onSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
            ),
            child: const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}

class _ActiveFiltersChip extends ConsumerWidget {
  const _ActiveFiltersChip({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    return Padding(
      padding: EdgeInsets.fromLTRB(h, 8, h, 0),
      child: Row(
        children: [
          ActionChip(
            avatar: Icon(Icons.filter_list, size: 18, color: c.accent),
            label: const Text('Filters applied'),
            onPressed: onEdit,
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => ref.read(discoverFilterProvider.notifier).reset(),
            child: Text('Clear', style: TextStyle(color: c.textMuted)),
          ),
        ],
      ),
    );
  }
}

class _MapPromoBanner extends StatelessWidget {
  const _MapPromoBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final h = context.summit.horizontalMargin;
    return Padding(
      padding: EdgeInsets.fromLTRB(h, 8, h, 4),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 96,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                SummitDiscoverImage(
                  source: SummitStockMedia.mapPromoBanner,
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0F172A).withValues(alpha: 0.88),
                        const Color(0xFF1E3A5F).withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
              const SizedBox(width: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SummitDiscoverImage(
                  source: DiscoverAssets.quickAction('map'),
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore on map',
                      style: SummitText.titleFor(c).copyWith(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      'Venues, directions & programs nearby',
                      style: SummitText.captionFor(c).copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
                    const Padding(
                      padding: EdgeInsets.only(right: 16),
                      child: Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
