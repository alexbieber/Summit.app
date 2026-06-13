import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';

class AddGuestScreen extends ConsumerStatefulWidget {
  const AddGuestScreen({super.key});

  @override
  ConsumerState<AddGuestScreen> createState() => _AddGuestScreenState();
}

class _AddGuestScreenState extends ConsumerState<AddGuestScreen> {
  bool _singleTab = true;
  int _plusOnes = 0;
  final Set<String> _selectedGroupIds = {};
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _bulkController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _bulkController.dispose();
    super.dispose();
  }

  Future<void> _bulkSubmit() async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null || eventId.isEmpty) {
      _showSnack('Select an event first');
      return;
    }
    final lines = _bulkController.text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty);
    final guests = <Map<String, dynamic>>[];
    for (final line in lines) {
      final parts = line.split(',').map((p) => p.trim()).toList();
      if (parts.isEmpty || parts[0].isEmpty) continue;
      guests.add({
        'name': parts[0],
        if (parts.length > 1 && parts[1].isNotEmpty) 'phone': normalizePhone(parts[1]),
        if (parts.length > 2 && parts[2].isNotEmpty) 'email': parts[2],
      });
    }
    if (guests.isEmpty) {
      _showSnack('Add lines: Name, Phone, Email');
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(guestsRepositoryProvider).bulkGuests(eventId, guests);
      ref.invalidate(guestsListProvider);
      ref.invalidate(guestGroupsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Imported ${guests.length} guests')));
        context.pop();
      }
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (_) {
      _showSnack('Bulk import failed');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submit() async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null || eventId.isEmpty) {
      _showSnack('Select an event first');
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Name is required');
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(guestsRepositoryProvider).addGuest(eventId, {
        'name': name,
        if (_phoneController.text.trim().isNotEmpty) 'phone': normalizePhone(_phoneController.text.trim()),
        if (_emailController.text.trim().isNotEmpty) 'email': _emailController.text.trim(),
        'plusXAllowed': _plusOnes,
        if (_selectedGroupIds.isNotEmpty) 'groupIds': _selectedGroupIds.toList(),
      });
      ref.invalidate(guestsListProvider);
      ref.invalidate(guestGroupsProvider);
      if (mounted) context.pop();
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack('Failed to add guest');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(guestGroupsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          _buildBackdrop(context),
          _buildSheet(context, groupsAsync),
        ],
      ),
    );
  }

  Widget _buildBackdrop(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pop(),
      child: Container(
        color: EfColors.scrim,
        child: const SafeArea(child: SizedBox.shrink()),
      ),
    );
  }

  Widget _buildSheet(BuildContext context, AsyncValue<List<GuestGroupModel>> groupsAsync) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.88,
        decoration: const BoxDecoration(
          color: EfColors.surfaceModal,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          border: Border(top: BorderSide(color: EfColors.borderSubtle)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 48,
              height: 6,
              decoration: BoxDecoration(color: EfColors.surfaceVariant, borderRadius: BorderRadius.circular(999)),
            ),
            const SizedBox(height: 24),
            Text('Add Guests', style: EfText.headlineSm).efFadeSlide(),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
              child: _buildTabs(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 24, EfSpacing.marginX, 120),
                child: _singleTab ? _buildSingleForm(groupsAsync) : _buildBulkForm(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 0, EfSpacing.marginX, 32),
              child: EfGoldButton(
                label: _submitting ? 'Adding…' : 'Add Guest(s)',
                onPressed: _submitting ? null : (_singleTab ? _submit : _bulkSubmit),
              ),
            ),
          ],
        ),
      ).animate().slideY(begin: 1, end: 0, duration: 500.ms, curve: Curves.easeOutCubic),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          _tabButton('Single', _singleTab, () => setState(() => _singleTab = true)),
          _tabButton('Bulk Import', !_singleTab, () => setState(() => _singleTab = false)),
        ],
      ),
    );
  }

  Widget _tabButton(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? EfColors.statsStrip : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: EfText.bodyMd.copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? EfColors.backgroundBase : EfColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSingleForm(AsyncValue<List<GuestGroupModel>> groupsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('FULL NAME'),
        _textField(_nameController, 'e.g. Alexander Sterling', Icons.person),
        const SizedBox(height: 24),
        _fieldLabel('PHONE NUMBER'),
        _textField(_phoneController, '+91 98765 43210', Icons.phone, keyboardType: TextInputType.phone),
        const SizedBox(height: 24),
        _fieldLabel('EMAIL'),
        _textField(_emailController, 'guest@example.com', Icons.mail, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 24),
        _fieldLabel('GUEST GROUP'),
        const SizedBox(height: 12),
        groupsAsync.when(
          loading: () => const SizedBox(height: 32, child: CircularProgressIndicator(strokeWidth: 2)),
          error: (_, __) => const Text('Could not load groups'),
          data: (groups) => _groupChips(groups),
        ),
        const SizedBox(height: 24),
        _plusOneStepper(),
      ],
    );
  }

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: EfText.labelCaps),
      );

  Widget _textField(TextEditingController controller, String hint, IconData icon, {TextInputType? keyboardType}) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(icon, color: EfColors.textSecondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: EfText.bodyMd,
              decoration: InputDecoration(hintText: hint, border: InputBorder.none, hintStyle: EfText.bodyMd.copyWith(color: EfColors.textSecondary.withValues(alpha: 0.5))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupChips(List<GuestGroupModel> groups) {
    if (groups.isEmpty) {
      return Text('No groups — create one from Guest Groups', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 12));
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: groups.map((g) {
        final selected = _selectedGroupIds.contains(g.id);
        return GestureDetector(
          onTap: () => setState(() {
            if (selected) {
              _selectedGroupIds.remove(g.id);
            } else {
              _selectedGroupIds.add(g.id);
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? EfColors.accentSubtle : EfColors.surfaceCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: selected ? EfColors.accentElectric.withValues(alpha: 0.3) : EfColors.borderSubtle),
            ),
            child: Text(g.name.toUpperCase(), style: EfText.labelCaps.copyWith(color: selected ? EfColors.accentElectric : EfColors.textSecondary)),
          ),
        );
      }).toList(),
    );
  }

  Widget _plusOneStepper() {
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Plus-One Allowance', style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w500)),
                Text('Maximum additional guests', style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
              ],
            ),
          ),
          Row(
            children: [
              _stepBtn(Icons.remove, () => setState(() => _plusOnes = (_plusOnes - 1).clamp(0, 10))),
              SizedBox(width: 24, child: Text('$_plusOnes', textAlign: TextAlign.center, style: EfText.mono.copyWith(fontWeight: FontWeight.bold))),
              _stepBtn(Icons.add, () => setState(() => _plusOnes = (_plusOnes + 1).clamp(0, 10)), accent: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap, {bool accent = false}) {
    return Material(
      color: accent ? EfColors.accentElectric : EfColors.surfaceVariant,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(width: 32, height: 32, child: Icon(icon, size: 20, color: accent ? Colors.white : EfColors.textPrimary)),
      ),
    );
  }

  Widget _buildBulkForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bulk import', style: EfText.headlineSm),
        const SizedBox(height: 8),
        Text(
          'One guest per line: Name, Phone, Email',
          style: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _bulkController,
          maxLines: 12,
          style: EfText.bodyMd,
          decoration: InputDecoration(
            hintText: 'Priya Sharma, +919876543210, priya@email.com\nRahul Verma, +919812345678',
            hintStyle: EfText.bodyMd.copyWith(color: EfColors.textSecondary, fontSize: 12),
            filled: true,
            fillColor: EfColors.surfaceCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: EfColors.borderSubtle)),
          ),
        ),
      ],
    ).efFadeSlide();
  }
}
