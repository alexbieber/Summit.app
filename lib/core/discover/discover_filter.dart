import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../models/api_models.dart';
import 'event_catalog.dart';

/// Active discover filters for corporate event browse.
class DiscoverFilterState {
  const DiscoverFilterState({
    this.when = DiscoverWhen.all,
    this.genre = 'All',
    this.under10km = false,
    this.sort = DiscoverSort.date,
  });

  final DiscoverWhen when;
  final String genre;
  final bool under10km;
  final DiscoverSort sort;

  DiscoverFilterState copyWith({
    DiscoverWhen? when,
    String? genre,
    bool? under10km,
    DiscoverSort? sort,
  }) {
    return DiscoverFilterState(
      when: when ?? this.when,
      genre: genre ?? this.genre,
      under10km: under10km ?? this.under10km,
      sort: sort ?? this.sort,
    );
  }

  bool get hasActiveFilters =>
      when != DiscoverWhen.all || genre != 'All' || under10km || sort != DiscoverSort.date;
}

enum DiscoverWhen { all, today, tomorrow, thisWeekend }

enum DiscoverSort { date, priceLow, priceHigh }

class DiscoverFilterNotifier extends StateNotifier<DiscoverFilterState> {
  DiscoverFilterNotifier() : super(const DiscoverFilterState());

  void reset() => state = const DiscoverFilterState();

  void setWhen(DiscoverWhen when) => state = state.copyWith(when: when);

  void setGenre(String genre) => state = state.copyWith(genre: genre);

  void setUnder10km(bool value) => state = state.copyWith(under10km: value);

  void setSort(DiscoverSort sort) => state = state.copyWith(sort: sort);
}

final discoverFilterProvider =
    StateNotifierProvider<DiscoverFilterNotifier, DiscoverFilterState>((ref) {
  return DiscoverFilterNotifier();
});

List<EventSummary> applyDiscoverFilters(
  List<EventSummary> events,
  DiscoverFilterState filter, {
  Position? userPosition,
}) {
  var list = events.map(EventCatalog.enrichForDisplay).toList();
  list = EventCatalog.byGenre(list, filter.genre);

  final now = DateTime.now();
  switch (filter.when) {
    case DiscoverWhen.today:
      list = list.where((e) {
        final s = e.startAt;
        return s != null && s.year == now.year && s.month == now.month && s.day == now.day;
      }).toList();
    case DiscoverWhen.tomorrow:
      final t = now.add(const Duration(days: 1));
      list = list.where((e) {
        final s = e.startAt;
        return s != null && s.year == t.year && s.month == t.month && s.day == t.day;
      }).toList();
    case DiscoverWhen.thisWeekend:
      list = list.where((e) {
        final s = e.startAt;
        if (s == null) return false;
        return s.weekday == DateTime.saturday || s.weekday == DateTime.sunday;
      }).toList();
    case DiscoverWhen.all:
      break;
  }

  if (filter.under10km && userPosition != null) {
    list = list.where((e) {
      final lat = e.venueLat;
      final lng = e.venueLng;
      if (lat == null || lng == null) return true;
      final meters = Geolocator.distanceBetween(
        userPosition.latitude,
        userPosition.longitude,
        lat,
        lng,
      );
      return meters <= 10000;
    }).toList();
  }

  switch (filter.sort) {
    case DiscoverSort.priceLow:
      list.sort((a, b) => (EventCatalog.effectiveMinPrice(a) ?? 99999)
          .compareTo(EventCatalog.effectiveMinPrice(b) ?? 99999));
    case DiscoverSort.priceHigh:
      list.sort((a, b) => (EventCatalog.effectiveMinPrice(b) ?? 0)
          .compareTo(EventCatalog.effectiveMinPrice(a) ?? 0));
    case DiscoverSort.date:
      list.sort((a, b) => (a.startAt ?? DateTime(2100)).compareTo(b.startAt ?? DateTime(2100)));
  }

  return list;
}
