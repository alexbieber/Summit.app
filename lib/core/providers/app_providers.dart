import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/repositories.dart';
import '../demo/demo_auth.dart';
import '../demo/demo_events.dart';
import '../discover/demo_bookings_storage.dart';
import '../discover/discover_filter.dart';
import '../discover/event_catalog.dart';
import '../location/location_providers.dart';
import '../auth/token_storage.dart';
import '../models/api_models.dart';
import '../network/api_client.dart';
import '../utils/event_cover.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(tokenStorageProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider));
});

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(ref.watch(apiClientProvider));
});

final guestsRepositoryProvider = Provider<GuestsRepository>((ref) {
  return GuestsRepository(ref.watch(apiClientProvider));
});

final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  return GroupsRepository(ref.watch(apiClientProvider));
});

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepository(ref.watch(apiClientProvider));
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(ref.watch(apiClientProvider));
});

final rsvpRepositoryProvider = Provider<RsvpRepository>((ref) {
  return RsvpRepository(ref.watch(apiClientProvider));
});

final subEventsRepositoryProvider = Provider<SubEventsRepository>((ref) {
  return SubEventsRepository(ref.watch(apiClientProvider));
});

final formsRepositoryProvider = Provider<FormsRepository>((ref) {
  return FormsRepository(ref.watch(apiClientProvider));
});

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepository(ref.watch(apiClientProvider));
});

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  return GalleryRepository(ref.watch(apiClientProvider));
});

final systemRepositoryProvider = Provider<SystemRepository>((ref) {
  return SystemRepository(ref.watch(apiClientProvider));
});

/// Currently selected event for guest/scanner/analytics flows.
final selectedEventIdProvider = StateProvider<String?>((ref) => null);

final selectedEventProvider = FutureProvider<EventSummary?>((ref) async {
  final id = ref.watch(selectedEventIdProvider);
  if (id == null || id.isEmpty) return null;
  return ref.watch(eventsRepositoryProvider).getEvent(id);
});

final eventDetailProvider = FutureProvider.family<EventSummary, String>((ref, eventId) async {
  if (eventId.isEmpty) throw StateError('Missing event id');
  final storage = ref.watch(tokenStorageProvider);
  if (await storage.isDemoMode()) {
    final demo = DemoEvents.byId(eventId);
    if (demo != null) return demo;
  }
  return ref.watch(eventsRepositoryProvider).getEvent(eventId);
});

final eventsFeedProvider = FutureProvider<EventsFeed>((ref) async {
  return ref.watch(eventsRepositoryProvider).getFeed();
});

/// Summit discover feed (CRM `/api/events/discover` with feed fallback).
final discoverEventsProvider = FutureProvider<List<EventSummary>>((ref) async {
  final storage = ref.watch(tokenStorageProvider);
  if (await storage.isDemoMode()) {
    return DemoEvents.catalog.map(EventCatalog.enrichForDisplay).toList();
  }
  final city = ref.watch(selectedCityProvider);
  final filter = ref.watch(discoverFilterProvider);
  final cityParam = city == 'Your city' ? null : city;
  final repo = ref.watch(eventsRepositoryProvider);
  final raw = await repo.discover(
    city: cityParam,
    category: filter.genre == 'All' ? null : filter.genre,
  );
  return raw.map(EventCatalog.enrichForDisplay).toList();
});

/// Discover list after client filters (date, distance, sort).
final filteredDiscoverProvider = Provider<AsyncValue<List<EventSummary>>>((ref) {
  final eventsAsync = ref.watch(discoverEventsProvider);
  final filter = ref.watch(discoverFilterProvider);
  final userPos = ref.watch(userPositionProvider).valueOrNull;
  return eventsAsync.whenData(
    (events) => applyDiscoverFilters(events, filter, userPosition: userPos),
  );
});

final eventShowsProvider = FutureProvider.family<List<EventShowSlot>, String>((ref, eventId) async {
  final event = await ref.watch(eventDetailProvider(eventId).future);
  List<SubEventModel> subs = const [];
  try {
    subs = await ref.watch(subEventsRepositoryProvider).list(eventId);
  } catch (_) {
    subs = const [];
  }
  return EventCatalog.slotsFromEvent(event, subs);
});

/// User's invited / booked events.
final myBookingsProvider = FutureProvider<List<EventSummary>>((ref) async {
  final storage = ref.watch(tokenStorageProvider);
  if (await storage.isDemoMode()) {
    final ids = await DemoBookingsStorage.loadIds();
    if (ids.isEmpty) {
      return DemoEvents.catalog
          .take(2)
          .map<EventSummary>((e) => e.copyWith(rsvpStatus: 'CONFIRMED'))
          .toList();
    }
    final byId = {for (final e in DemoEvents.catalog) e.id: e};
    return ids
        .map((id) => byId[id])
        .whereType<EventSummary>()
        .map((e) => e.copyWith(rsvpStatus: 'CONFIRMED'))
        .toList();
  }
  try {
    final feed = await ref.watch(eventsFeedProvider.future);
    return feed.myBookings;
  } catch (_) {
    return const [];
  }
});

final guestsListProvider = FutureProvider<List<GuestModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(guestsRepositoryProvider).listGuests(eventId);
});

final guestByIdProvider = FutureProvider.family<GuestModel?, String>((ref, guestId) async {
  if (guestId.isEmpty) return null;
  final guests = await ref.watch(guestsListProvider.future);
  for (final g in guests) {
    if (g.id == guestId) return g;
  }
  return null;
});

final guestGroupsProvider = FutureProvider<List<GuestGroupModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(groupsRepositoryProvider).listGroups(eventId);
});

final analyticsProvider = FutureProvider<AnalyticsData>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) {
    return const AnalyticsData();
  }
  return ref.watch(analyticsRepositoryProvider).getAnalytics(eventId);
});

final scannerInitProvider = FutureProvider<ScannerInitData?>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return null;
  return ref.watch(scanRepositoryProvider).scannerInit(eventId);
});

final formsListProvider = FutureProvider<List<FormModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(formsRepositoryProvider).list(eventId);
});

final tasksListProvider = FutureProvider<List<TaskModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(tasksRepositoryProvider).listAll(eventId);
});

final myTasksProvider = FutureProvider<List<TaskModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(tasksRepositoryProvider).listMine(eventId);
});

final galleryListProvider = FutureProvider<List<GalleryMediaModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(galleryRepositoryProvider).list(eventId);
});

final subEventsListProvider = FutureProvider<List<SubEventModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(subEventsRepositoryProvider).list(eventId);
});

final eventRsvpsProvider = FutureProvider<List<RsvpRecordModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(rsvpRepositoryProvider).listEventRsvps(eventId);
});

final cohostsListProvider = FutureProvider<List<CoHostModel>>((ref) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null || eventId.isEmpty) return [];
  return ref.watch(eventsRepositoryProvider).listCohosts(eventId);
});

final healthStatusProvider = FutureProvider<HealthStatus>((ref) async {
  return ref.watch(systemRepositoryProvider).health();
});

final authSessionProvider = FutureProvider<UserModel?>((ref) async {
  final storage = ref.watch(tokenStorageProvider);
  if (await storage.isDemoMode()) {
    return DemoAuth.demoUser;
  }
  final token = await storage.getAccessToken();
  if (token == null || token.isEmpty) return null;
  try {
    return await ref.watch(authRepositoryProvider).me();
  } catch (_) {
    if (await DemoAuth.isDemoSession(storage)) return DemoAuth.demoUser;
    final phone = await storage.getPhone();
    if (phone != null && phone.isNotEmpty) {
      return UserModel(
        id: 'local-session',
        name: 'Summit guest',
        phone: phone,
        isVerified: true,
      );
    }
    await storage.clear();
    return null;
  }
});

/// Resolved HTTPS URL for event cover (from API field or gallery list).
final eventCoverUrlProvider = FutureProvider.family<String?, String>((ref, eventId) async {
  if (eventId.isEmpty) return null;
  final event = await ref.watch(eventsRepositoryProvider).getEvent(eventId);
  final direct = eventCoverDisplayUrl(event);
  if (direct != null) return direct;
  if (event.coverImageKey == null || event.coverImageKey!.isEmpty) return null;
  try {
    final media = await ref.watch(galleryRepositoryProvider).list(eventId, status: 'APPROVED');
    return coverUrlFromGallery(event.coverImageKey, media);
  } catch (_) {
    return null;
  }
});
