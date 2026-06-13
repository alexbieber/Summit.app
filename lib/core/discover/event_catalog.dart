import 'package:intl/intl.dart';

import '../models/api_models.dart';

/// A bookable show / slot for an event.
class EventShowSlot {
  const EventShowSlot({
    required this.id,
    required this.label,
    this.startAt,
    this.endAt,
    this.price,
    this.isFree = false,
  });

  final String id;
  final String label;
  final DateTime? startAt;
  final DateTime? endAt;
  final double? price;
  final bool isFree;

  String get priceLabel => EventCatalog.formatPrice(price, isFree: isFree);
}

/// Corporate event catalog helpers (formatting, filters, slots).
abstract final class EventCatalog {
  static const genres = [
    'Conference',
    'Summit',
    'Workshop',
    'Networking',
    'Offsite',
    'Product Launch',
    'Town Hall',
    'Training',
  ];

  static String formatPrice(double? amount, {bool isFree = false, String currency = 'INR'}) {
    if (isFree || amount == null || amount <= 0) return 'Free';
    if (currency == 'INR') return '₹${amount.round()} / delegate';
    return '${amount.round()} $currency / delegate';
  }

  static String dateLine(EventSummary event) {
    final start = event.startAt;
    if (start == null) return 'Date TBD';
    if (event.multipleDates && event.endAt != null) {
      final a = DateFormat('EEE, d MMM').format(start);
      final b = DateFormat('EEE, d MMM').format(event.endAt!);
      return '$a – $b · Multiple dates';
    }
    if (event.multipleDates) {
      return '${DateFormat('EEE, d MMM').format(start)} onwards · Multiple dates';
    }
    final time = DateFormat('h:mm a').format(start);
    return '${DateFormat('EEE, d MMM').format(start)} · $time';
  }

  static bool eventIsFree(EventSummary event) {
    if (event.isFree == true) return true;
    if (event.minPrice != null && event.minPrice! <= 0) return true;
    final t = event.title.toLowerCase();
    return t.contains('free entry') || t.startsWith('free ');
  }

  static double? effectiveMinPrice(EventSummary event) {
    if (eventIsFree(event)) return 0;
    if (event.minPrice != null) return event.minPrice;
    return _fallbackPrice(event);
  }

  static EventSummary enrichForDisplay(EventSummary event) {
    final free = eventIsFree(event);
    final price = effectiveMinPrice(event);
    var category = event.category;
    if (category == null || category.isEmpty) {
      category = _inferCategory(event.title);
    }
    final multi = event.multipleDates ||
        (event.endAt != null &&
            event.startAt != null &&
            event.endAt!.difference(event.startAt!).inDays > 0);
    return event.copyWith(
      minPrice: price,
      isFree: free,
      category: category,
      multipleDates: multi,
      offerText: event.offerText ?? _inferOffer(event),
    );
  }

  static List<EventShowSlot> slotsFromEvent(EventSummary event, List<SubEventModel> subs) {
    if (subs.isNotEmpty) {
      return subs.map((s) {
        final label = s.startAt != null
            ? '${DateFormat('EEE, d MMM · h:mm a').format(s.startAt!)} — ${s.title}'
            : s.title;
        final free = eventIsFree(event);
        return EventShowSlot(
          id: s.id,
          label: label,
          startAt: s.startAt,
          endAt: s.endAt,
          price: free ? 0 : effectiveMinPrice(event),
          isFree: free,
        );
      }).toList();
    }
    return [
      EventShowSlot(
        id: 'main',
        label: dateLine(event),
        startAt: event.startAt,
        endAt: event.endAt,
        price: effectiveMinPrice(event),
        isFree: eventIsFree(event),
      ),
    ];
  }

  /// Speaker / host names from event metadata (stored in [EventSummary.artists]).
  static List<String> collectSpeakers(List<EventSummary> events) => collectArtists(events);

  static List<String> collectArtists(List<EventSummary> events) {
    final seen = <String>{};
    final out = <String>[];
    for (final e in events) {
      for (final a in e.artists) {
        if (seen.add(a)) out.add(a);
      }
      final fromTitle = _artistFromTitle(e.title);
      if (fromTitle != null && seen.add(fromTitle)) out.add(fromTitle);
    }
    return out.take(16).toList();
  }

  static List<EventSummary> byGenre(List<EventSummary> events, String genre) {
    if (genre == 'All') return events;
    final g = genre.toLowerCase();
    return events.where((e) => (e.category ?? '').toLowerCase().contains(g)).toList();
  }

  static double? _fallbackPrice(EventSummary event) {
    final hash = event.id.hashCode.abs() % 9;
    return 199.0 + (hash * 100);
  }

  static String? _inferCategory(String title) {
    final t = title.toLowerCase();
    if (t.contains('conference') || t.contains('summit') || t.contains('forum')) return 'Conference';
    if (t.contains('workshop') || t.contains('masterclass') || t.contains('training')) return 'Workshop';
    if (t.contains('networking') || t.contains('mixer') || t.contains('meetup')) return 'Networking';
    if (t.contains('offsite') || t.contains('retreat') || t.contains('kickoff')) return 'Offsite';
    if (t.contains('launch') || t.contains('unveil')) return 'Product Launch';
    if (t.contains('town hall') || t.contains('all-hands') || t.contains('all hands')) return 'Town Hall';
    return 'Conference';
  }

  static String? _inferOffer(EventSummary event) {
    final hash = event.id.hashCode.abs() % 5;
    if (hash == 0) return 'Early bird';
    if (hash == 1) return 'Corporate rate';
    if (hash == 2) return 'Group booking';
    return null;
  }

  static String? _artistFromTitle(String title) {
    if (title.contains(' — ')) return title.split(' — ').first.trim();
    if (title.contains(' | ')) return title.split(' | ').first.trim();
    return null;
  }
}
