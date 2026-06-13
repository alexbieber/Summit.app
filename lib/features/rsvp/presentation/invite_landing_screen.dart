import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/models/api_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';

final inviteDataProvider = FutureProvider.family<RsvpInviteData, String>((ref, token) {
  return ref.watch(rsvpRepositoryProvider).getInvite(token);
});

class InviteLandingScreen extends ConsumerWidget {
  const InviteLandingScreen({super.key, required this.inviteToken});

  final String inviteToken;

  static const _mapUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBHhTJtLneZEMznrLTAyHWzG-9icnQd_olyqMpNbM8MGjb9KL-zZ-WMGPmZNV1KEa_5iULe3hOetriqu0mJEpAxROEBSK8g0RLTZPik57ajWgOnh0Wxz0k5qi_p_do-6IHUypAY_gI1KLie4j56nE3-J4lYvh9y4UcYP2pJX0zRbYXorlXLF69ExUlhjl6aey0Jp1saqKkSlqLoEOCIhhC8L_5_owvjFMQjlwrL7p4XCs-O35nHNMaeJ8zAxSKpXjzh7CHGT_QhHp5E';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inviteAsync = ref.watch(inviteDataProvider(inviteToken));

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      body: inviteAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: EfColors.champagneGold)),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Invite unavailable', style: EfText.headlineSm),
                const SizedBox(height: 8),
                Text('$e', textAlign: TextAlign.center, style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)),
              ],
            ),
          ),
        ),
        data: (invite) => SingleChildScrollView(
          child: Column(
            children: [
              _buildHero().animate().fadeIn(duration: 600.ms),
              Transform.translate(
                offset: const Offset(0, -64),
                child: _buildContent(context, invite),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [EfColors.backgroundBase, EfColors.accentSubtle],
          ),
        ),
        child: const Center(child: Icon(Icons.celebration, size: 80, color: EfColors.champagneGold)),
      ),
    );
  }

  Widget _buildContent(BuildContext context, RsvpInviteData invite) {
    final guestName = invite.guest?['name'] as String? ?? 'Guest';
    final eventTitle = invite.event?['title'] as String? ?? 'Event';
    final venue = invite.event?['venue'] as Map<String, dynamic>?;
    final venueName = venue?['name'] as String? ?? '';
    final venueAddress = venue?['address'] as String? ?? '';
    final startAt = invite.event?['startAt'];
    String dateLine = '';
    if (startAt != null) {
      final dt = DateTime.tryParse(startAt.toString());
      if (dt != null) dateLine = DateFormat('EEEE, MMM d, yyyy').format(dt);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: EfColors.champagneGold.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: EfColors.champagneGold.withValues(alpha: 0.3)),
            ),
            child: Text("YOU'RE INVITED", style: EfText.labelCaps.copyWith(color: EfColors.champagneGold, fontSize: 13)),
          ).efFadeSlide(index: 1),
          const SizedBox(height: 24),
          Text(
            eventTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.cormorantGaramond(fontSize: 32, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, color: Colors.white, height: 1.2),
          ).efFadeSlide(index: 2),
          const SizedBox(height: 8),
          Text('Hello, $guestName', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 13)).efFadeSlide(index: 3),
          const SizedBox(height: 32),
          if (dateLine.isNotEmpty) ...[
            _detailRow(Icons.calendar_today, dateLine, '').efFadeSlide(index: 4),
            const SizedBox(height: 20),
          ],
          if (venueName.isNotEmpty)
            _detailRow(Icons.location_on, venueName, venueAddress).efFadeSlide(index: 5),
          const SizedBox(height: 32),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: EfColors.borderSubtle),
                image: DecorationImage(image: NetworkImage(_mapUrl), fit: BoxFit.cover, colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation), opacity: 0.7),
              ),
            ),
          ).efFadeSlide(index: 6),
          const SizedBox(height: 32),
          _rsvpButton(context).efFadeSlide(index: 7),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, color: EfColors.champagneGold, size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: EfText.bodyMd.copyWith(fontSize: 16, color: Colors.white)),
              if (subtitle.isNotEmpty) Text(subtitle, style: EfText.bodyMd.copyWith(fontSize: 14, color: EfColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rsvpButton(BuildContext context) {
    return Material(
      color: EfColors.champagneGold,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => context.push('/rsvp/form?token=$inviteToken'),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 52,
          width: double.infinity,
          alignment: Alignment.center,
          child: Text('RSVP Now', style: EfText.bodyLg.copyWith(color: EfColors.backgroundBase, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
