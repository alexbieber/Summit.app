import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/discover/event_catalog.dart';
import '../../../core/discover/saved_events_provider.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../shared/widgets/summit/summit_event_card.dart';
import '../../home/presentation/summit_shell.dart';

/// Corporate programs the user saved on Summit.
class SavedEventsScreen extends ConsumerWidget {
  const SavedEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final savedIds = ref.watch(savedEventIdsProvider);
    final discoverAsync = ref.watch(discoverEventsProvider);

    return SummitShell(
      currentIndex: 0,
      child: discoverAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => Center(child: Text('$e', style: SummitText.bodyFor(c))),
        data: (all) {
          final saved = all.where((e) => savedIds.contains(e.id)).toList();
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(context.summit.horizontalMargin, 8, context.summit.horizontalMargin, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: c.textPrimary),
                        onPressed: () => context.pop(),
                      ),
                      Expanded(
                        child: Text('Saved programs', style: SummitText.displayFor(c).copyWith(fontSize: 24)),
                      ),
                    ],
                  ),
                ),
              ),
              if (saved.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.favorite_border, size: 56, color: c.textMuted.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text('No saved programs', style: SummitText.titleFor(c)),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the heart on any program to save it here.',
                            textAlign: TextAlign.center,
                            style: SummitText.captionFor(c),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: () => context.go('/home'),
                            style: FilledButton.styleFrom(backgroundColor: c.accent),
                            child: const Text('Browse programs'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    context.summit.horizontalMargin,
                    12,
                    context.summit.horizontalMargin,
                    100,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final e = EventCatalog.enrichForDisplay(saved[i]);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: SummitEventCard(
                            event: e,
                            width: double.infinity,
                            onTap: () => context.push('/events/${e.id}'),
                          ),
                        );
                      },
                      childCount: saved.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
