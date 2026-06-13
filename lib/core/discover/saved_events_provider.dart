import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _savedKey = 'summit_saved_event_ids';

final savedEventIdsProvider = StateNotifierProvider<SavedEventIdsNotifier, Set<String>>((ref) {
  return SavedEventIdsNotifier();
});

class SavedEventIdsNotifier extends StateNotifier<Set<String>> {
  SavedEventIdsNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_savedKey) ?? [];
    state = ids.toSet();
  }

  Future<void> toggle(String eventId) async {
    final next = Set<String>.from(state);
    if (next.contains(eventId)) {
      next.remove(eventId);
    } else {
      next.add(eventId);
    }
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedKey, next.toList());
  }

  bool isSaved(String eventId) => state.contains(eventId);
}
