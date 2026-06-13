import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/models/api_models.dart';
import '../../../core/navigation/summit_host_nav.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/animations/ef_animations.dart';
import '../../../shared/widgets/summit_host/ef_scanner_nav_bar.dart';

class ScannerHomeScreen extends ConsumerStatefulWidget {
  const ScannerHomeScreen({super.key});

  @override
  ConsumerState<ScannerHomeScreen> createState() => _ScannerHomeScreenState();
}

class _ScannerHomeScreenState extends ConsumerState<ScannerHomeScreen> {
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _entryGate = true;
  String? _selectedSubEventId;
  bool _processing = false;
  DateTime? _lastScanAt;

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;

    setState(() => _processing = true);
    try {
      final result = await ref.read(scanRepositoryProvider).scan(
            token: code.trim(),
            subEventId: _entryGate ? null : _selectedSubEventId,
          );
      if (!mounted) return;
      setState(() => _lastScanAt = DateTime.now());
      _navigateForResult(context, result);
    } on ApiException catch (e) {
      if (!mounted) return;
      context.push(
        '/scanner/error?message=${Uri.encodeComponent(e.message)}',
      );
    } catch (e) {
      if (!mounted) return;
      context.push(
        '/scanner/error?message=${Uri.encodeComponent('Scan failed')}&detail=${Uri.encodeComponent('$e')}',
      );
    } finally {
      if (mounted) {
        await Future<void>.delayed(const Duration(seconds: 2));
        if (mounted) setState(() => _processing = false);
      }
    }
  }

  void _navigateForResult(BuildContext context, ScanResult result) {
    final name = Uri.encodeComponent(result.guestName);
    if (result.alreadyCheckedIn) {
      final at = Uri.encodeComponent(result.checkedInAt ?? '');
      context.push('/scanner/warning?name=$name&at=$at');
      return;
    }
    if (result.success) {
      final sub = result.subEvent?['title'] as String? ?? 'Checked in successfully';
      context.push('/scanner/success?name=$name&subtitle=${Uri.encodeComponent(sub)}');
      return;
    }
    context.push(
      '/scanner/error?message=${Uri.encodeComponent(result.message ?? 'Invalid QR code')}',
    );
  }

  Future<void> _manualEntry() async {
    final token = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController();
        return AlertDialog(
          backgroundColor: EfColors.surfaceModal,
          title: Text('Enter QR token', style: EfText.headlineSm),
          content: TextField(
            controller: controller,
            style: EfText.bodyMd,
            decoration: const InputDecoration(hintText: 'Paste token'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Scan')),
          ],
        );
      },
    );
    if (token == null || token.isEmpty || !mounted) return;
    setState(() => _processing = true);
    try {
      final result = await ref.read(scanRepositoryProvider).scan(
            token: token,
            subEventId: _entryGate ? null : _selectedSubEventId,
          );
      if (!mounted) return;
      _navigateForResult(context, result);
    } on ApiException catch (e) {
      if (!mounted) return;
      context.push('/scanner/error?message=${Uri.encodeComponent(e.message)}');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventId = ref.watch(selectedEventIdProvider);
    final initAsync = ref.watch(scannerInitProvider);
    final analyticsAsync = ref.watch(analyticsProvider);

    if (eventId == null || eventId.isEmpty) {
      return Scaffold(
        backgroundColor: EfColors.backgroundBase,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Select an event to scan', style: EfText.headlineSm),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Choose event')),
            ],
          ),
        ),
      );
    }

    final checkedIn = analyticsAsync.valueOrNull?.checkedIn ?? 0;
    final lastScanLabel = _lastScanAt == null
        ? '—'
        : '${DateTime.now().difference(_lastScanAt!).inMinutes.clamp(0, 999)}m ago';

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      bottomNavigationBar: EfScannerNavBar(onTap: (i) => SummitHostNav.scannerNav(context, i)),
      body: Column(
        children: [
          _buildAppBar(context),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _cameraController,
                  onDetect: _onDetect,
                ),
                Center(child: _viewfinderOverlay()),
                if (_processing)
                  Container(
                    color: Colors.black54,
                    child: const Center(child: CircularProgressIndicator(color: EfColors.champagneGold)),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 120,
                  child: Column(
                    children: [
                      Text(
                        'POINT AT GUEST QR CODE',
                        style: EfText.labelCaps.copyWith(letterSpacing: 2, color: Colors.white70),
                      ),
                      const SizedBox(height: 24),
                      _gateToggle(initAsync),
                      if (!_entryGate) ...[
                        const SizedBox(height: 12),
                        _subEventDropdown(initAsync),
                      ],
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: _processing ? null : _manualEntry,
                        icon: const Icon(Icons.keyboard, size: 16, color: EfColors.champagneGold),
                        label: Text(
                          'ENTER CODE MANUALLY',
                          style: EfText.labelCaps.copyWith(color: EfColors.champagneGold, letterSpacing: 2),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _statsRow(checkedIn, lastScanLabel),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final title = ref.watch(scannerInitProvider).valueOrNull?.event.title ?? 'Scanner';
    return Container(
      height: EfSpacing.navHeight,
      padding: const EdgeInsets.symmetric(horizontal: EfSpacing.marginX),
      decoration: const BoxDecoration(
        color: EfColors.backgroundBase,
        border: Border(bottom: BorderSide(color: EfColors.borderSubtle)),
      ),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.close, color: EfColors.textPrimary), onPressed: () => context.pop()),
          Expanded(
            child: Text(title, style: EfText.headlineSm.copyWith(color: EfColors.ivoryLight), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 48),
        ],
      ),
    ).efFadeSlide();
  }

  Widget _viewfinderOverlay() {
    final size = context.summit.scannerFrameSize;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: EfColors.champagneGold, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _gateToggle(AsyncValue<ScannerInitData?> initAsync) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _toggleChip('Entry gate', _entryGate, () => setState(() => _entryGate = true)),
        const SizedBox(width: 12),
        _toggleChip('Sub-event', !_entryGate, () => setState(() => _entryGate = false)),
      ],
    );
  }

  Widget _toggleChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? EfColors.champagneGold : EfColors.surfaceContainer.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: EfText.labelCaps.copyWith(color: selected ? EfColors.backgroundBase : EfColors.textPrimary, fontSize: 11),
        ),
      ),
    );
  }

  Widget _subEventDropdown(AsyncValue<ScannerInitData?> initAsync) {
    final subs = initAsync.valueOrNull?.subEvents ?? [];
    if (subs.isEmpty) {
      return Text('No sub-events', style: EfText.bodyMd.copyWith(color: Colors.white70, fontSize: 12));
    }
    _selectedSubEventId ??= subs.first.id;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: EfColors.surfaceContainer.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSubEventId,
          dropdownColor: EfColors.surfaceModal,
          style: EfText.bodyMd.copyWith(color: EfColors.textPrimary),
          items: subs.map((s) => DropdownMenuItem(value: s.id, child: Text(s.title))).toList(),
          onChanged: (v) => setState(() => _selectedSubEventId = v),
        ),
      ),
    );
  }

  Widget _statsRow(int checkedIn, String lastScan) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EfSpacing.marginX, 12, EfSpacing.marginX, 16),
      child: Row(
        children: [
          Expanded(child: _statCard('CHECKED IN', '$checkedIn', highlight: true)),
          const SizedBox(width: 12),
          Expanded(child: _statCard('LAST SCAN', lastScan)),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.all(EfSpacing.innerCard),
      decoration: BoxDecoration(
        color: EfColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EfColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: EfText.labelCaps.copyWith(fontSize: 10)),
          const SizedBox(height: 8),
          Text(
            value,
            style: EfText.headlineMd.copyWith(
              color: highlight ? EfColors.champagneGold : EfColors.textPrimary,
              fontSize: highlight ? 28 : 20,
            ),
          ),
        ],
      ),
    );
  }
}
