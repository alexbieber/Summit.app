import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';
import 'invite_landing_screen.dart';

class RsvpFormScreen extends ConsumerStatefulWidget {
  const RsvpFormScreen({super.key, required this.inviteToken});

  final String inviteToken;

  @override
  ConsumerState<RsvpFormScreen> createState() => _RsvpFormScreenState();
}

class _RsvpFormScreenState extends ConsumerState<RsvpFormScreen> {
  bool _attending = true;
  String _diet = 'None';
  int _plusOnes = 0;
  bool _submitting = false;

  Future<void> _submit() async {
    if (widget.inviteToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Missing invite token')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final result = await ref.read(rsvpRepositoryProvider).submitInvite(widget.inviteToken, {
        'status': _attending ? 'CONFIRMED' : 'DECLINED',
        if (_attending && _plusOnes > 0) 'plusCount': _plusOnes,
        if (_attending && _diet != 'None') 'formAnswers': {'meal': _diet},
      });
      final qr = result.qrToken;
      if (!mounted) return;
      if (qr != null && qr.isNotEmpty) {
        context.go('/rsvp/confirmation?qrToken=$qr');
      } else {
        context.go('/rsvp/confirmation');
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inviteToken.isEmpty) {
      return Scaffold(
        backgroundColor: EfColors.backgroundBase,
        body: Center(child: Text('Invalid invite link', style: EfText.headlineSm)),
      );
    }

    final inviteAsync = ref.watch(inviteDataProvider(widget.inviteToken));

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      body: inviteAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: EfColors.champagneGold)),
        error: (e, _) => Center(child: Text('$e', style: EfText.bodyMd)),
        data: (invite) {
          final maxPlus = invite.maxPlusX;
          if (_plusOnes > maxPlus) _plusOnes = maxPlus;
          final eventTitle = invite.event?['title'] as String? ?? 'RSVP';
          final guestName = invite.guest?['name'] as String? ?? 'Guest';

          return Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    _buildAppBar(context),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Your RSVP', style: EfText.cormorantDisplay.copyWith(fontSize: 26, color: Colors.white)).efFadeSlide(),
                            Text('$eventTitle · $guestName', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 13)).efFadeSlide(index: 1),
                            const SizedBox(height: 32),
                            _sectionTitle('Will you attend?').efFadeSlide(index: 2),
                            const SizedBox(height: 16),
                            _radioTile("Yes, I'll be there", true).efFadeSlide(index: 3),
                            const SizedBox(height: 12),
                            _radioTile('No, I cannot attend', false).efFadeSlide(index: 4),
                            if (_attending) ...[
                              const SizedBox(height: 32),
                              _sectionTitle('Dietary Preference').efFadeSlide(index: 5),
                              const SizedBox(height: 16),
                              _dietGrid().efFadeSlide(index: 6),
                              if (maxPlus > 0) ...[
                                const SizedBox(height: 32),
                                _plusOneSection(maxPlus).efFadeSlide(index: 7),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: EfColors.backgroundBase,
                  child: EfGoldButton(
                    label: _submitting ? 'Submitting…' : 'Submit RSVP',
                    onPressed: _submitting ? null : _submit,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: EfColors.textPrimary), onPressed: () => context.pop()),
          Text('RSVP', style: EfText.headlineSm),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(text.toUpperCase(), style: EfText.labelCaps.copyWith(letterSpacing: 2));

  Widget _radioTile(String label, bool value) {
    final selected = _attending == value;
    return Material(
      color: selected ? EfColors.accentSubtle : EfColors.surfaceCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => setState(() => _attending = value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? EfColors.accentElectric : EfColors.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? EfColors.accentElectric : EfColors.textSecondary),
              const SizedBox(width: 12),
              Text(label, style: EfText.bodyMd),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dietGrid() {
    const diets = ['None', 'Veg', 'Vegan', 'GF'];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: diets.map((d) {
        final selected = _diet == d;
        return ChoiceChip(
          label: Text(d),
          selected: selected,
          onSelected: (_) => setState(() => _diet = d),
          selectedColor: EfColors.accentSubtle,
          labelStyle: TextStyle(color: selected ? EfColors.accentElectric : EfColors.textSecondary),
        );
      }).toList(),
    );
  }

  Widget _plusOneSection(int maxPlus) {
    return Row(
      children: [
        Expanded(child: Text('Plus-ones (max $maxPlus)', style: EfText.bodyMd)),
        IconButton(onPressed: _plusOnes > 0 ? () => setState(() => _plusOnes--) : null, icon: const Icon(Icons.remove_circle_outline)),
        Text('$_plusOnes', style: EfText.mono),
        IconButton(onPressed: _plusOnes < maxPlus ? () => setState(() => _plusOnes++) : null, icon: const Icon(Icons.add_circle_outline)),
      ],
    );
  }
}
