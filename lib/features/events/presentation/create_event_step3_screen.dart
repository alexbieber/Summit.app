import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/create_event_provider.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../shared/widgets/summit/summit_map_picker.dart';

class CreateEventStep3Screen extends ConsumerStatefulWidget {
  const CreateEventStep3Screen({super.key});

  @override
  ConsumerState<CreateEventStep3Screen> createState() => _CreateEventStep3ScreenState();
}

class _CreateEventStep3ScreenState extends ConsumerState<CreateEventStep3Screen> {
  late final TextEditingController _venueController;
  LatLng? _pin;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _zipController;

  @override
  void initState() {
    super.initState();
    _venueController = TextEditingController();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _zipController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final d = ref.read(createEventDraftProvider);
      _venueController.text = d.venueName;
      _addressController.text = d.address;
      _cityController.text = d.city;
      _zipController.text = d.zip;
      if (d.latitude != null && d.longitude != null) {
        _pin = LatLng(d.latitude!, d.longitude!);
      }
    });
  }

  Future<void> _geocodeFromFields() async {
    final point = await geocodeVenueAddress(
      venueName: _venueController.text,
      address: _addressController.text,
      city: _cityController.text,
      zip: _zipController.text,
    );
    if (point != null && mounted) {
      setState(() => _pin = point);
      ref.read(createEventDraftProvider.notifier).update(
            (d) => d.copyWith(latitude: point.latitude, longitude: point.longitude),
          );
    }
  }

  @override
  void dispose() {
    _venueController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  void _syncDraft() {
    ref.read(createEventDraftProvider.notifier).update(
          (d) => d.copyWith(
            venueName: _venueController.text,
            address: _addressController.text,
            city: _cityController.text,
            zip: _zipController.text,
            latitude: _pin?.latitude,
            longitude: _pin?.longitude,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(createEventDraftProvider);

    return Scaffold(
      backgroundColor: SummitColors.background,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        title: const Text('Create Event'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const LinearProgressIndicator(value: 0.75, color: SummitColors.accent, backgroundColor: SummitColors.border),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Step 3 of 4', style: SummitText.caption),
                    const SizedBox(height: 8),
                    Text('Venue & map', style: SummitText.display.copyWith(fontSize: 28)),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(child: _modeTab('Physical', draft.isPhysical, () => ref.read(createEventDraftProvider.notifier).update((d) => d.copyWith(isPhysical: true)))),
                        Expanded(child: _modeTab('Virtual', !draft.isPhysical, () => ref.read(createEventDraftProvider.notifier).update((d) => d.copyWith(isPhysical: false)))),
                      ],
                    ),
                    const SizedBox(height: 32),
                    if (draft.isPhysical) ...[
                      const Text('Venue Name', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      _field(_venueController, 'e.g. The Grand Plaza Hotel'),
                      const SizedBox(height: 24),
                      const Text('Address', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      _field(_addressController, 'Street address', icon: Icons.map_outlined),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _field(_cityController, 'City', onEditingComplete: _geocodeFromFields)),
                          const SizedBox(width: 16),
                          Expanded(child: _field(_zipController, 'ZIP / Postal', onEditingComplete: _geocodeFromFields)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: _geocodeFromFields,
                        icon: const Icon(Icons.pin_drop_outlined, size: 18),
                        label: const Text('Find on map from address'),
                        style: TextButton.styleFrom(foregroundColor: SummitColors.accent),
                      ),
                      const SizedBox(height: 12),
                      SummitMapPicker(
                        initial: _pin,
                        height: 220,
                        onChanged: (p) {
                          setState(() => _pin = p);
                          ref.read(createEventDraftProvider.notifier).update(
                                (d) => d.copyWith(latitude: p.latitude, longitude: p.longitude),
                              );
                        },
                      ),
                    ] else
                      const Text('Virtual event — add a meeting link in the description on the next step.', style: TextStyle(color: Color(0xFF8B8B8B))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: FilledButton(
            onPressed: () async {
              _syncDraft();
              if (draft.isPhysical && _venueController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a venue name')));
                return;
              }
              if (draft.isPhysical && _pin == null) {
                await _geocodeFromFields();
              }
              _syncDraft();
              if (context.mounted) context.push('/create-event/step4');
            },
            style: FilledButton.styleFrom(backgroundColor: SummitColors.accent, shape: const StadiumBorder()),
            child: const Text('Next: Details'),
          ),
        ),
      ),
    );
  }

  Widget _modeTab(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? SummitColors.surfaceCard : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? SummitColors.accent : SummitColors.border),
        ),
        child: Center(
          child: Text(
            label,
            style: SummitText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ? SummitColors.textPrimary : SummitColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, {IconData? icon, VoidCallback? onEditingComplete}) {
    return TextFormField(
      controller: controller,
      onChanged: (_) => _syncDraft(),
      onEditingComplete: onEditingComplete,
      style: SummitText.body,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: SummitColors.accent, size: 20) : null,
      ),
    );
  }
}
