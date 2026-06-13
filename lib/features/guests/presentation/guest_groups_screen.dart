import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_guest_nav_bar.dart';

class GuestGroupsScreen extends ConsumerWidget {
  const GuestGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(guestGroupsProvider);
    final eventId = ref.watch(selectedEventIdProvider);

    if (eventId == null || eventId.isEmpty) {
      return Scaffold(
        backgroundColor: EfColors.backgroundBase,
        body: Center(
          child: ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Select an event')),
        ),
      );
    }

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfGuestNavBar(
        selectedIndex: 1,
        onTap: (i) => SummitHostNav.guestNav(context, i),
      ),
      body: SafeArea(
        child: groupsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$e', style: EfText.bodyMd.copyWith(color: EfColors.errorSoft)),
                TextButton(onPressed: () => ref.invalidate(guestGroupsProvider), child: const Text('Retry')),
              ],
            ),
          ),
          data: (groups) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context, ref, eventId)),
              if (groups.isEmpty)
                SliverFillRemaining(
                  child: Center(child: Text('No groups yet', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary))),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 16, EfSpacing.marginX, 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _GroupCard(group: groups[index], initiallyExpanded: index == 0).efFadeSlide(index: index),
                      childCount: groups.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, String eventId) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 24, EfSpacing.marginX, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: EfColors.borderSubtle),
              shape: const CircleBorder(),
            ),
            icon: const Icon(Icons.arrow_back, color: EfColors.textPrimary),
          ),
          const SizedBox(width: 8),
          Text('Guest Groups', style: EfText.headlineMd),
          const Spacer(),
          OutlinedButton(
            onPressed: () => _createGroupDialog(context, ref, eventId),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: EfColors.champagneGold),
              foregroundColor: EfColors.champagneGold,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            child: Text('+ NEW GROUP', style: EfText.labelCaps.copyWith(color: EfColors.champagneGold)),
          ),
        ],
      ),
    ).efFadeSlide();
  }

  Future<void> _createGroupDialog(BuildContext context, WidgetRef ref, String eventId) async {
    final nameController = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EfColors.surfaceModal,
        title: Text('New group', style: EfText.headlineSm),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Group name'),
          style: EfText.bodyMd,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              await ref.read(groupsRepositoryProvider).createGroup(eventId, name: name);
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (created == true) ref.invalidate(guestGroupsProvider);
  }
}

class _GroupCard extends ConsumerStatefulWidget {
  const _GroupCard({required this.group, this.initiallyExpanded = false});

  final GuestGroupModel group;
  final bool initiallyExpanded;

  @override
  ConsumerState<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends ConsumerState<_GroupCard> {
  late bool _expanded;
  List<Map<String, dynamic>> _members = [];
  bool _loadingMembers = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    if (_expanded) _loadMembers();
  }

  Future<void> _assignMembers(BuildContext context) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final guests = await ref.read(guestsListProvider.future);
    if (!context.mounted) return;
    final selected = <String>{};
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          backgroundColor: EfColors.surfaceModal,
          title: Text('Assign to ${widget.group.name}', style: EfText.headlineSm),
          content: SizedBox(
            width: double.maxFinite,
            height: 320,
            child: guests.isEmpty
                ? Text('No guests yet', style: EfText.bodyMd)
                : ListView.builder(
                    itemCount: guests.length,
                    itemBuilder: (_, i) {
                      final g = guests[i];
                      return CheckboxListTile(
                        title: Text(g.name, style: EfText.bodyMd),
                        value: selected.contains(g.id),
                        onChanged: (v) {
                          setDialog(() {
                            if (v == true) {
                              selected.add(g.id);
                            } else {
                              selected.remove(g.id);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: selected.isEmpty ? null : () => Navigator.pop(ctx, true),
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || selected.isEmpty) return;
    try {
      await ref.read(groupsRepositoryProvider).assignGuests(eventId, widget.group.id, selected.toList());
      ref.invalidate(guestGroupsProvider);
      ref.invalidate(guestsListProvider);
      await _loadMembers();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Assigned ${selected.length} guests')));
      }
    } on Exception catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _loadMembers() async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    setState(() => _loadingMembers = true);
    try {
      final members = await ref.read(groupsRepositoryProvider).listMembers(eventId, widget.group.id);
      if (mounted) setState(() => _members = members);
    } finally {
      if (mounted) setState(() => _loadingMembers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.group.memberCount;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() => _expanded = !_expanded);
              if (_expanded && _members.isEmpty) _loadMembers();
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(EfSpacing.innerCard),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.group.name, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600, fontSize: 18)),
                        const SizedBox(height: 4),
                        Text('$count member${count == 1 ? '' : 's'}', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.person_add_outlined, color: EfColors.champagneGold, size: 22),
                    onPressed: () => _assignMembers(context),
                    tooltip: 'Assign guests',
                  ),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: EfColors.textSecondary),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: EfColors.borderSubtle),
            if (_loadingMembers)
              const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2))
            else if (_members.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text('No members', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)))
            else
              ..._members.map((m) {
                final name = m['name'] as String? ?? (m['guest'] as Map?)?['name'] as String? ?? 'Guest';
                return ListTile(
                  dense: true,
                  title: Text(name, style: EfText.bodyMd),
                  trailing: const Icon(Icons.chevron_right, size: 18, color: EfColors.outline),
                  onTap: () {
                    final guestId = m['_id'] as String? ?? (m['guest'] as Map?)?['_id'] as String?;
                    if (guestId != null) context.push('/guests/profile?guestId=$guestId');
                  },
                );
              }),
          ],
        ],
      ),
    );
  }
}
