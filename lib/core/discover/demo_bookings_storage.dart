import 'package:shared_preferences/shared_preferences.dart';

/// Persists demo-mode bookings locally so Bookings reflects what the user booked.
abstract final class DemoBookingsStorage {
  static const _key = 'summit_demo_booking_ids';

  static Future<List<String>> loadIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  static Future<void> addBooking(String eventId) async {
    if (eventId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key) ?? [];
    if (!ids.contains(eventId)) {
      ids.insert(0, eventId);
      await prefs.setStringList(_key, ids);
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
