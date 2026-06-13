import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/create_event_provider.dart';

class CreateEventStep2Screen extends ConsumerWidget {
  const CreateEventStep2Screen({super.key});

  static final _dateFmt = DateFormat('EEE, MMM d, yyyy');
  static final _timeFmt = DateFormat('h:mm a');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(createEventDraftProvider);
    const bg = Color(0xFF0F0F0F);
    const bronze = Color(0xFFC29C76);
    const card = Color(0xFF161616);
    const border = Color(0xFF2A2A2A);

    Future<void> pickDate() async {
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: draft.startDate ?? now.add(const Duration(days: 30)),
        firstDate: now,
        lastDate: now.add(const Duration(days: 365 * 3)),
        builder: (ctx, child) => Theme(data: ThemeData.dark(), child: child!),
      );
      if (picked != null) {
        ref.read(createEventDraftProvider.notifier).update((d) => d.copyWith(startDate: picked));
      }
    }

    Future<void> pickTime({required bool isStart}) async {
      final initial = isStart ? draft.startTime : draft.endTime;
      final picked = await showTimePicker(
        context: context,
        initialTime: initial ?? const TimeOfDay(hour: 19, minute: 0),
        builder: (ctx, child) => Theme(data: ThemeData.dark(), child: child!),
      );
      if (picked != null) {
        ref.read(createEventDraftProvider.notifier).update(
              (d) => isStart ? d.copyWith(startTime: picked) : d.copyWith(endTime: picked),
            );
      }
    }

    String dateLabel = draft.startDate != null ? _dateFmt.format(draft.startDate!) : 'Tap to select date';
    String startLabel = draft.startTime != null ? _timeFmt.format(_timeDate(draft.startDate, draft.startTime!)) : 'Tap to select';
    String endLabel = draft.endTime != null ? _timeFmt.format(_timeDate(draft.startDate, draft.endTime!)) : 'Tap to select';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => context.pop()),
        title: const Text('Create Event', style: TextStyle(color: Colors.white, fontSize: 16)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: 0.5, backgroundColor: border, valueColor: const AlwaysStoppedAnimation(bronze)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Step 2 of 4', style: TextStyle(color: Color(0xFF8B8B8B), fontSize: 14)),
                    const SizedBox(height: 8),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(fontFamily: 'Times New Roman', fontSize: 32),
                        children: [
                          TextSpan(text: 'Date ', style: TextStyle(color: Colors.white)),
                          TextSpan(text: '& ', style: TextStyle(color: Color(0xFF8B8B8B))),
                          TextSpan(text: 'Time', style: TextStyle(color: Color(0xFFE2CBB4))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text('Date', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _PickerBox(icon: Icons.calendar_today_outlined, label: dateLabel, onTap: pickDate, card: card, border: border, bronze: bronze),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Start Time', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              _PickerBox(icon: Icons.access_time, label: startLabel, onTap: () => pickTime(isStart: true), card: card, border: border, bronze: bronze),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('End Time', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              _PickerBox(icon: Icons.access_time, label: endLabel, onTap: () => pickTime(isStart: false), card: card, border: border, bronze: bronze),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: bg, border: Border(top: BorderSide(color: border))),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: bronze, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
            onPressed: () {
              if (draft.startDate == null || draft.startTime == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select date and start time')));
                return;
              }
              final start = DateTime(
                draft.startDate!.year,
                draft.startDate!.month,
                draft.startDate!.day,
                draft.startTime!.hour,
                draft.startTime!.minute,
              );
              if (!start.isAfter(DateTime.now())) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Start time must be in the future')),
                );
                return;
              }
              context.push('/create-event/step3');
            },
            child: const Text('Next: Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }

  static DateTime _timeDate(DateTime? date, TimeOfDay time) {
    final d = date ?? DateTime.now();
    return DateTime(d.year, d.month, d.day, time.hour, time.minute);
  }
}

class _PickerBox extends StatelessWidget {
  const _PickerBox({required this.icon, required this.label, required this.onTap, required this.card, required this.border, required this.bronze});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color card;
  final Color border;
  final Color bronze;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
          child: Row(
            children: [
              Icon(icon, color: bronze, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16))),
              const Icon(Icons.chevron_right, color: Color(0xFF8B8B8B)),
            ],
          ),
        ),
      ),
    );
  }
}
