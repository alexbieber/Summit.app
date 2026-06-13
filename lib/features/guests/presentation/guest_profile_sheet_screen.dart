import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/invite_link.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';

class GuestProfileSheetScreen extends ConsumerWidget {
  const GuestProfileSheetScreen({super.key, required this.guestId});

  final String guestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guestAsync = ref.watch(guestByIdProvider(guestId));

    return Scaffold(
      backgroundColor: EfColors.scrim,
      body: Stack(
        children: [
          GestureDetector(onTap: () => context.pop(), child: Container(color: EfColors.scrim)),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: context.summit.sheetHeight(),
              decoration: const BoxDecoration(
                color: EfColors.surfaceModal,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                border: Border(top: BorderSide(color: EfColors.borderSubtle)),
              ),
              child: guestAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
                error: (e, _) => Center(child: Text('$e', style: EfText.bodyMd)),
                data: (guest) {
                  if (guest == null) {
                    return Center(child: Text('Guest not found', style: EfText.headlineSm));
                  }
                  return _ProfileBody(guest: guest);
                },
              ),
            ).animate().slideY(begin: 1, end: 0, duration: 450.ms, curve: Curves.easeOutCubic),
          ),
        ],
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.guest});

  final GuestModel guest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = guest;
    final groupLabel = g.groups.isNotEmpty ? g.groups.first.name : 'General';
    final status = g.rsvpStatus ?? 'PENDING';
    final initials = g.name.split(' ').map((String p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase();

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(width: 48, height: 6, decoration: BoxDecoration(color: EfColors.surfaceVariant, borderRadius: BorderRadius.circular(999))),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
            child: Column(
              children: [
                const SizedBox(height: 24),
                CircleAvatar(radius: 36, backgroundColor: EfColors.accentSubtle, child: Text(initials, style: EfText.headlineSm.copyWith(color: EfColors.accentElectric))),
                const SizedBox(height: 16),
                Text(g.name, style: EfText.cormorantTitle.copyWith(fontSize: 22)).efFadeSlide(),
                const SizedBox(height: 8),
                Text(groupLabel.toUpperCase(), style: EfText.labelCaps.copyWith(color: EfColors.accentElectric)).efFadeSlide(index: 1),
                const SizedBox(height: 24),
                if (g.phone != null) _contactRow(Icons.phone_iphone, g.phone!).efFadeSlide(index: 2),
                if (g.email != null) ...[
                  const SizedBox(height: 12),
                  _contactRow(Icons.mail, g.email!).efFadeSlide(index: 3),
                ],
                const SizedBox(height: 32),
                _rsvpSection(status, g.checkedIn).efFadeSlide(index: 4),
                const SizedBox(height: 32),
                if (g.inviteToken != null) ...[
                  EfGoldButton(
                    label: 'Share invite link',
                    onPressed: () {
                      final url = guestInviteUrl(g.inviteToken!);
                      Share.share('You\'re invited! RSVP here: $url');
                    },
                  ).efFadeSlide(index: 5),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: guestInviteUrl(g.inviteToken!)));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invite link copied')));
                    },
                    child: const Text('Copy link'),
                  ).efFadeSlide(index: 5),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.push('/rsvp/invite/${g.inviteToken}'),
                    child: const Text('Preview invite'),
                  ).efFadeSlide(index: 5),
                ],
                const SizedBox(height: 24),
                _actions(context, ref, g.id).efFadeSlide(index: 6),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(icon, color: EfColors.accentElectric),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: EfText.bodyMd)),
        ],
      ),
    );
  }

  Widget _rsvpSection(String status, bool checkedIn) {
    final color = status == 'CONFIRMED' ? EfColors.successEmerald : (status == 'DECLINED' ? EfColors.brick : EfColors.warningAmber);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('RSVP STATUS', style: EfText.labelCaps),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(EfSpacing.innerCard),
          decoration: BoxDecoration(
            color: EfColors.surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EfColors.borderSubtle),
          ),
          child: Row(
            children: [
              Expanded(child: Text(status, style: EfText.headlineSm.copyWith(color: color))),
              if (checkedIn) const Icon(Icons.how_to_reg, color: EfColors.successEmerald),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context, WidgetRef ref, String guestId) {
    return Column(
      children: [
        EfGoldButton(
          label: 'Send invite',
          onPressed: () async {
            final eventId = ref.read(selectedEventIdProvider);
            if (eventId == null) return;
            try {
              await ref.read(guestsRepositoryProvider).sendInvite(eventId, guestId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invite sent')));
              }
            } on ApiException catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
              }
            }
          },
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () async {
            final eventId = ref.read(selectedEventIdProvider);
            if (eventId == null) return;
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: EfColors.surfaceModal,
                title: const Text('Remove guest?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
                ],
              ),
            );
            if (confirm != true || !context.mounted) return;
            await ref.read(guestsRepositoryProvider).deleteGuest(eventId, guestId);
            ref.invalidate(guestsListProvider);
            if (context.mounted) context.pop();
          },
          child: Text('Remove Guest', style: EfText.bodyMd.copyWith(color: EfColors.errorSoft, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
