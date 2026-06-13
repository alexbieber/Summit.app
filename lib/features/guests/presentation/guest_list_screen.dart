import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_guest_nav_bar.dart';
import '../../../shared/widgets/summit_host/ef_rsvp_badge.dart';

class GuestListScreen extends ConsumerStatefulWidget {
  const GuestListScreen({super.key});

  @override
  ConsumerState<GuestListScreen> createState() => _GuestListScreenState();
}

class _GuestListScreenState extends ConsumerState<GuestListScreen> {
  int _tabIndex = 0;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(guestsListProvider);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  EfRsvpStatus _status(String? s) {
    switch (s?.toUpperCase()) {
      case 'CONFIRMED':
        return EfRsvpStatus.confirmed;
      case 'DECLINED':
        return EfRsvpStatus.declined;
      default:
        return EfRsvpStatus.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final guestsAsync = ref.watch(guestsListProvider);
    final eventId = ref.watch(selectedEventIdProvider);

    if (eventId == null || eventId.isEmpty) {
      return Scaffold(
        backgroundColor: EfColors.backgroundBase,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select an event first', style: TextStyle(color: EfColors.textPrimary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Go to Events')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfGuestNavBar(
        selectedIndex: 1,
        onTap: (i) => SummitHostNav.guestNav(context, i),
      ),
      floatingActionButton: _buildFab(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            _buildSearch().efFadeSlide(index: 1),
            guestsAsync.when(
              loading: () => const Expanded(child: Center(child: CircularProgressIndicator(color: EfColors.accentElectric))),
              error: (e, _) => Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$e', textAlign: TextAlign.center, style: EfText.bodyMd.copyWith(color: EfColors.errorSoft)),
                      TextButton(onPressed: () => ref.invalidate(guestsListProvider), child: const Text('Retry')),
                    ],
                  ),
                ),
              ),
              data: (guests) {
                final filtered = _filterGuests(guests);
                return Expanded(
                  child: Column(
                    children: [
                      _buildStatsStrip(guests).efFadeSlide(index: 2),
                      _buildTabs(),
                      Expanded(child: _buildList(context, filtered)),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<GuestModel> _filterGuests(List<GuestModel> guests) {
    final q = _searchController.text.trim().toLowerCase();
    var list = guests;
    if (_tabIndex > 0) {
      final tab = guestGroupFilters[_tabIndex];
      list = list.where((g) => g.groups.any((gr) => gr.name.toLowerCase().contains(tab.toLowerCase()))).toList();
    }
    if (q.isNotEmpty) {
      list = list.where((g) => g.name.toLowerCase().contains(q) || (g.phone?.contains(q) ?? false)).toList();
    }
    return list;
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 16, EfSpacing.marginX, 0),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: EfColors.textPrimary), onPressed: () => context.pop()),
          Expanded(child: Text('Guests', style: EfText.headlineSm, textAlign: TextAlign.center)),
          IconButton(
            icon: const Icon(Icons.filter_list, color: EfColors.textPrimary),
            onPressed: () => context.push('/guests/groups'),
          ),
        ],
      ),
    ).efFadeSlide();
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 16, EfSpacing.marginX, 0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: EfColors.borderSubtle),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.search, color: EfColors.outline, size: 22),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: EfText.bodyMd.copyWith(color: EfColors.backgroundBase),
                decoration: InputDecoration(
                  hintText: 'Search guests...',
                  hintStyle: EfText.bodyMd.copyWith(color: EfColors.outline),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsStrip(List<GuestModel> guests) {
    final confirmed = guests.where((g) => g.rsvpStatus == 'CONFIRMED').length;
    final declined = guests.where((g) => g.rsvpStatus == 'DECLINED').length;
    final pending = guests.length - confirmed - declined;
    final stats = [
      '${guests.length} Invited',
      '$confirmed Confirmed',
      '$declined Declined',
      '$pending Pending',
    ];
    return Container(
      margin: const EdgeInsets.only(top: 24),
      color: EfColors.statsStrip,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: EfSpacing.marginX),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0) const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('·')),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDBC7).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(stats[i], style: EfText.bodyMd.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: EfColors.onTertiaryFixed)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static const guestGroupFilters = ['All', 'VIP', 'Speakers', 'Executives'];

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.fromLTRB(EfSpacing.marginX, 24, EfSpacing.marginX, 0),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: EfColors.borderSubtle))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(guestGroupFilters.length, (i) {
            final selected = _tabIndex == i;
            return GestureDetector(
              onTap: () => setState(() => _tabIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                margin: EdgeInsets.only(right: i < guestGroupFilters.length - 1 ? 32 : 0),
                padding: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: selected ? EfColors.champagneGold : Colors.transparent, width: 2)),
                ),
                child: Text(
                  guestGroupFilters[i],
                  style: EfText.bodyMd.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? EfColors.textPrimary : EfColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<GuestModel> guests) {
    if (guests.isEmpty) {
      return Center(child: Text('No guests yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: guests.length,
      itemBuilder: (context, index) {
        final guest = guests[index];
        return _GuestRow(
          guest: guest,
          status: _status(guest.rsvpStatus),
          onTap: () => context.push('/guests/profile?guestId=${guest.id}'),
        ).efFadeSlide(index: index + 4);
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 72, right: 4),
      child: FloatingActionButton(
        onPressed: () => context.push('/guests/add'),
        backgroundColor: EfColors.champagneGold,
        child: const Icon(Icons.add, color: EfColors.backgroundBase, size: 32),
      ),
    );
  }
}

class _GuestRow extends StatelessWidget {
  const _GuestRow({required this.guest, required this.status, this.onTap});

  final GuestModel guest;
  final EfRsvpStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initials = guest.name.isNotEmpty
        ? guest.name.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase()
        : '?';
    final groupLabel = guest.groups.isNotEmpty ? guest.groups.first.name : 'General';
    final isVip = groupLabel.toLowerCase().contains('vip');

    return Material(
      color: EfColors.backgroundBase,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX, vertical: 20),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: EfColors.borderSubtle))),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isVip ? EfColors.accentElectric : EfColors.surfaceVariant,
                radius: 20,
                child: Text(initials, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(guest.name, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        _GroupTag(label: groupLabel, isVip: isVip),
                      ],
                    ),
                    const SizedBox(height: 4),
                    EfRsvpBadge(status: status),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: EfColors.outline, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupTag extends StatelessWidget {
  const _GroupTag({required this.label, this.isVip = false});
  final String label;
  final bool isVip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isVip ? EfColors.accentSubtle : const Color(0xFFFFDBC7).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label.toUpperCase(),
        style: EfText.labelCaps.copyWith(fontSize: 10, color: isVip ? EfColors.accentElectric : EfColors.onTertiaryFixed),
      ),
    );
  }
}
