import '../auth/token_storage.dart';
import '../demo/demo_auth.dart';
import '../discover/demo_bookings_storage.dart';
import '../models/api_models.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';

class AuthRepository {
  AuthRepository(this._client, this._storage);

  final ApiClient _client;
  final TokenStorage _storage;

  Future<void> signupPhone({
    required String name,
    required String phone,
    required String password,
    String? email,
  }) async {
    await _client.postData<Map<String, dynamic>>(
      '/api/auth/signup/phone',
      body: {
        'name': name,
        'phone': normalizePhone(phone),
        'password': password,
        if (email != null && email.isNotEmpty) 'email': email,
      },
      parser: (raw) => raw as Map<String, dynamic>,
    );
    await _storage.savePhone(normalizePhone(phone));
  }

  Future<AuthResult> verifySignupOtp({required String phone, required String otp}) async {
    final data = await _client.postData<Map<String, dynamic>>(
      '/api/auth/signup/verify-otp',
      body: {'phone': normalizePhone(phone), 'otp': otp},
      parser: (raw) => raw as Map<String, dynamic>,
    );
    final result = AuthResult.fromJson(data);
    await _storage.saveTokens(access: result.accessToken, refresh: result.refreshToken);
    return result;
  }

  Future<void> sendSigninOtp(String phone) async {
    await _client.postData<Map<String, dynamic>>(
      '/api/auth/otp/send',
      body: {'phone': normalizePhone(phone)},
      parser: (raw) => raw as Map<String, dynamic>,
    );
    await _storage.savePhone(normalizePhone(phone));
  }

  Future<AuthResult> verifySigninOtp({required String phone, required String otp}) async {
    final data = await _client.postData<Map<String, dynamic>>(
      '/api/auth/otp/verify',
      body: {'phone': normalizePhone(phone), 'otp': otp},
      parser: (raw) => raw as Map<String, dynamic>,
    );
    final result = AuthResult.fromJson(data);
    await _storage.saveTokens(access: result.accessToken, refresh: result.refreshToken);
    return result;
  }

  Future<AuthResult> signInDemo() async {
    await DemoAuth.signIn(_storage);
    return AuthResult(
      user: DemoAuth.demoUser,
      accessToken: DemoAuth.demoAccessToken,
      refreshToken: DemoAuth.demoRefreshToken,
    );
  }

  Future<AuthResult> signinWithPassword({required String phone, required String password}) async {
    if (DemoAuth.matchesCredentials(phone, password)) {
      return signInDemo();
    }
    final data = await _client.postData<Map<String, dynamic>>(
      '/api/auth/signin/phone',
      body: {'phone': normalizePhone(phone), 'password': password},
      parser: (raw) => raw as Map<String, dynamic>,
    );
    final result = AuthResult.fromJson(data);
    await _storage.saveTokens(access: result.accessToken, refresh: result.refreshToken);
    await _storage.savePhone(normalizePhone(phone));
    return result;
  }

  Future<UserModel> me() async {
    return _client.getData<UserModel>(
      '/api/auth/me',
      parser: (raw) => UserModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> logout() async {
    if (await DemoAuth.isDemoSession(_storage)) {
      await DemoAuth.signOut(_storage);
      return;
    }
    final refresh = await _storage.getRefreshToken();
    try {
      await _client.postData<Map<String, dynamic>>(
        '/api/auth/logout',
        body: refresh != null ? {'refreshToken': refresh} : <String, dynamic>{},
        parser: (raw) => raw as Map<String, dynamic>,
      );
    } finally {
      await _storage.clear();
    }
  }

  /// Permanently delete the authenticated account (Apple Guideline 5.1.1(v)).
  Future<void> deleteAccount() async {
    if (await DemoAuth.isDemoSession(_storage)) {
      await DemoAuth.signOut(_storage);
      return;
    }

    Object? lastError;
    for (final path in ['/api/auth/account', '/api/auth/me', '/api/users/me']) {
      try {
        await _client.deleteData<Map<String, dynamic>>(
          path,
          parser: (raw) => raw as Map<String, dynamic>,
        );
        lastError = null;
        break;
      } catch (e) {
        lastError = e;
      }
    }

    await _storage.clear();

    if (lastError != null && lastError is! ApiException) {
      throw lastError;
    }
    if (lastError is ApiException && lastError.statusCode != 404 && lastError.statusCode != 501) {
      throw lastError;
    }
  }
}

class EventsRepository {
  EventsRepository(this._client);

  final ApiClient _client;

  Future<EventsFeed> getFeed() async {
    return _client.getData<EventsFeed>(
      '/api/events',
      parser: (raw) => EventsFeed.fromJson(raw as Map<String, dynamic>),
    );
  }

  /// Public discover catalog (CRM). Falls back to feed, then empty list on failure.
  Future<List<EventSummary>> discover({
    String? city,
    String? category,
    String? query,
  }) async {
    try {
      final list = await _client.getData<List<EventSummary>>(
        '/api/events/discover',
        query: {
          if (city != null && city.isNotEmpty) 'city': city,
          if (category != null && category.isNotEmpty && category != 'All') 'category': category,
          if (query != null && query.isNotEmpty) 'q': query,
        },
        parser: (raw) => (raw as List<dynamic>)
            .map((e) => EventSummary.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      return list;
    } on ApiException catch (e) {
      if (e.statusCode != 404 && e.statusCode != 501) {
        return _discoverFeedFallback();
      }
      return _discoverFeedFallback();
    } catch (_) {
      return _discoverFeedFallback();
    }
  }

  Future<List<EventSummary>> _discoverFeedFallback() async {
    try {
      final feed = await getFeed();
      return feed.discoverCatalog;
    } catch (_) {
      return const [];
    }
  }

  /// Register for a public program (CRM checkout). May not exist yet on all backends.
  Future<Map<String, dynamic>> bookTickets(
    String eventId, {
    required String showId,
    int quantity = 1,
  }) async {
    return _client.postData<Map<String, dynamic>>(
      '/api/events/$eventId/book',
      body: {'showId': showId, 'quantity': quantity},
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<EventSummary> getEvent(String eventId) async {
    return _client.getData<EventSummary>(
      '/api/events/$eventId',
      parser: (raw) => EventSummary.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<EventSummary> createEvent(Map<String, dynamic> body) async {
    return _client.postData<EventSummary>(
      '/api/events',
      body: body,
      parser: (raw) => EventSummary.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<EventSummary> publishEvent(String eventId) async {
    return _client.postData<EventSummary>(
      '/api/events/$eventId/publish',
      body: const <String, dynamic>{},
      parser: (raw) => EventSummary.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<EventSummary> updateEvent(String eventId, Map<String, dynamic> body) async {
    return _client.patchData<EventSummary>(
      '/api/events/$eventId',
      body: body,
      parser: (raw) => EventSummary.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> deleteEvent(String eventId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<List<CoHostModel>> listCohosts(String eventId) async {
    return _client.getData<List<CoHostModel>>(
      '/api/events/$eventId/cohosts',
      parser: (raw) => (raw as List<dynamic>)
          .map((e) => CoHostModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<CoHostModel> addCohost(String eventId, Map<String, dynamic> body) async {
    return _client.postData<CoHostModel>(
      '/api/events/$eventId/cohosts',
      body: body,
      parser: (raw) => CoHostModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> removeCohost(String eventId, String coHostId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/cohosts/$coHostId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }
}

class GuestsRepository {
  GuestsRepository(this._client);

  final ApiClient _client;

  Future<List<GuestModel>> listGuests(String eventId) async {
    return _client.getData<List<GuestModel>>(
      '/api/events/$eventId/guests',
      parser: (raw) => (raw as List<dynamic>)
          .map((e) => GuestModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<GuestModel> addGuest(String eventId, Map<String, dynamic> body) async {
    return _client.postData<GuestModel>(
      '/api/events/$eventId/guests',
      body: body,
      parser: (raw) => GuestModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<Map<String, dynamic>> bulkGuests(String eventId, List<Map<String, dynamic>> guests) async {
    return _client.postData<Map<String, dynamic>>(
      '/api/events/$eventId/guests/bulk',
      body: {'guests': guests},
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<void> deleteGuest(String eventId, String guestId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/guests/$guestId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> sendInvite(String eventId, String guestId) async {
    return _client.postData<Map<String, dynamic>>(
      '/api/events/$eventId/guests/$guestId/invite',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }
}

class GroupsRepository {
  GroupsRepository(this._client);

  final ApiClient _client;

  Future<List<GuestGroupModel>> listGroups(String eventId) async {
    return _client.getData<List<GuestGroupModel>>(
      '/api/events/$eventId/groups',
      parser: (raw) => (raw as List<dynamic>)
          .map((e) => GuestGroupModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<GuestGroupModel> createGroup(String eventId, {required String name, int? plusXDefault}) async {
    return _client.postData<GuestGroupModel>(
      '/api/events/$eventId/groups',
      body: {'name': name, if (plusXDefault != null) 'plusXDefault': plusXDefault},
      parser: (raw) => GuestGroupModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<List<Map<String, dynamic>>> listMembers(String eventId, String groupId) async {
    return _client.getData<List<Map<String, dynamic>>>(
      '/api/events/$eventId/groups/$groupId/members',
      parser: (raw) => (raw as List<dynamic>).cast<Map<String, dynamic>>(),
    );
  }

  Future<GuestGroupModel> updateGroup(String eventId, String groupId, Map<String, dynamic> body) async {
    return _client.patchData<GuestGroupModel>(
      '/api/events/$eventId/groups/$groupId',
      body: body,
      parser: (raw) => GuestGroupModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> deleteGroup(String eventId, String groupId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/groups/$groupId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<int> assignGuests(String eventId, String groupId, List<String> guestIds) async {
    final data = await _client.postData<Map<String, dynamic>>(
      '/api/events/$eventId/groups/$groupId/assign',
      body: {'guestIds': guestIds},
      parser: (raw) => raw as Map<String, dynamic>,
    );
    return data['assigned'] as int? ?? guestIds.length;
  }

  Future<void> removeMember(String eventId, String groupId, String guestId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/groups/$groupId/members/$guestId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }
}

class ScanRepository {
  ScanRepository(this._client);

  final ApiClient _client;

  Future<ScannerInitData> scannerInit(String eventId) async {
    return _client.getData<ScannerInitData>(
      '/api/events/$eventId/scanner-init',
      parser: (raw) => ScannerInitData.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<ScanResult> scan({required String token, String? subEventId}) async {
    return _client.postData<ScanResult>(
      '/api/scan',
      body: {
        'token': token,
        if (subEventId != null && subEventId.isNotEmpty) 'subEventId': subEventId,
      },
      parser: (raw) => ScanResult.fromJson(raw as Map<String, dynamic>),
    );
  }
}

class AnalyticsRepository {
  AnalyticsRepository(this._client);

  final ApiClient _client;

  Future<AnalyticsData> getAnalytics(String eventId) async {
    return _client.getData<AnalyticsData>(
      '/api/events/$eventId/analytics',
      parser: (raw) => AnalyticsData.fromJson(raw as Map<String, dynamic>),
    );
  }
}

class RsvpRepository {
  RsvpRepository(this._client);

  final ApiClient _client;

  Future<List<RsvpRecordModel>> listEventRsvps(String eventId) async {
    return _client.getData<List<RsvpRecordModel>>(
      '/api/events/$eventId/rsvps',
      parser: (raw) => (raw as List<dynamic>)
          .map((e) => RsvpRecordModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Map<String, dynamic>> bulkInvites(String eventId, List<String> guestIds) async {
    return _client.postData<Map<String, dynamic>>(
      '/api/events/$eventId/invites/bulk',
      body: {'guestIds': guestIds},
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<RsvpInviteData> getInvite(String token) async {
    return _client.getData<RsvpInviteData>(
      '/api/rsvp/invite/$token',
      parser: (raw) => RsvpInviteData.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<RsvpSubmitResult> submitInvite(String token, Map<String, dynamic> body) async {
    return _client.postData<RsvpSubmitResult>(
      '/api/rsvp/invite/$token',
      body: body,
      parser: (raw) => RsvpSubmitResult.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<Map<String, dynamic>> getQr(String token) async {
    return _client.getData<Map<String, dynamic>>(
      '/api/rsvp/qr/$token',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }
}

class SubEventsRepository {
  SubEventsRepository(this._client);

  final ApiClient _client;

  Future<List<SubEventModel>> list(String eventId) async {
    return _client.getData<List<SubEventModel>>(
      '/api/events/$eventId/sub-events',
      parser: (raw) => (raw as List<dynamic>)
          .map((e) => SubEventModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<SubEventModel> create(String eventId, Map<String, dynamic> body) async {
    return _client.postData<SubEventModel>(
      '/api/events/$eventId/sub-events',
      body: body,
      parser: (raw) => SubEventModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<SubEventModel> update(String eventId, String subEventId, Map<String, dynamic> body) async {
    return _client.patchData<SubEventModel>(
      '/api/events/$eventId/sub-events/$subEventId',
      body: body,
      parser: (raw) => SubEventModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> delete(String eventId, String subEventId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/sub-events/$subEventId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }
}

class FormsRepository {
  FormsRepository(this._client);

  final ApiClient _client;

  Future<List<FormModel>> list(String eventId) async {
    return _client.getData<List<FormModel>>(
      '/api/events/$eventId/forms',
      parser: (raw) => (raw as List<dynamic>).map((e) => FormModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<FormModel> get(String eventId, String formId) async {
    return _client.getData<FormModel>(
      '/api/events/$eventId/forms/$formId',
      parser: (raw) => FormModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<FormModel> create(String eventId, Map<String, dynamic> body) async {
    return _client.postData<FormModel>(
      '/api/events/$eventId/forms',
      body: body,
      parser: (raw) => FormModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<FormModel> update(String eventId, String formId, Map<String, dynamic> body) async {
    return _client.patchData<FormModel>(
      '/api/events/$eventId/forms/$formId',
      body: body,
      parser: (raw) => FormModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> delete(String eventId, String formId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/forms/$formId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<List<FormResponseModel>> listResponses(String eventId, String formId) async {
    return _client.getData<List<FormResponseModel>>(
      '/api/events/$eventId/forms/$formId/responses',
      parser: (raw) => (raw as List<dynamic>).map((e) => FormResponseModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<String> exportResponsesCsv(String eventId, String formId) async {
    return _client.getPlain('/api/events/$eventId/forms/$formId/responses/export');
  }
}

class TasksRepository {
  TasksRepository(this._client);

  final ApiClient _client;

  Future<List<TaskModel>> listAll(String eventId) async {
    return _client.getData<List<TaskModel>>(
      '/api/events/$eventId/tasks',
      parser: (raw) => (raw as List<dynamic>).map((e) => TaskModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<List<TaskModel>> listMine(String eventId) async {
    return _client.getData<List<TaskModel>>(
      '/api/events/$eventId/tasks/mine',
      parser: (raw) => (raw as List<dynamic>).map((e) => TaskModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<TaskModel> create(String eventId, Map<String, dynamic> body) async {
    return _client.postData<TaskModel>(
      '/api/events/$eventId/tasks',
      body: body,
      parser: (raw) => TaskModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<TaskModel> update(String eventId, String taskId, Map<String, dynamic> body) async {
    return _client.patchData<TaskModel>(
      '/api/events/$eventId/tasks/$taskId',
      body: body,
      parser: (raw) => TaskModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> delete(String eventId, String taskId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/tasks/$taskId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<List<TaskCommentModel>> listComments(String eventId, String taskId) async {
    return _client.getData<List<TaskCommentModel>>(
      '/api/events/$eventId/tasks/$taskId/comments',
      parser: (raw) => (raw as List<dynamic>).map((e) => TaskCommentModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<TaskCommentModel> addComment(String eventId, String taskId, String body) async {
    return _client.postData<TaskCommentModel>(
      '/api/events/$eventId/tasks/$taskId/comments',
      body: {'body': body},
      parser: (raw) => TaskCommentModel.fromJson(raw as Map<String, dynamic>),
    );
  }
}

class GalleryRepository {
  GalleryRepository(this._client);

  final ApiClient _client;

  Future<List<GalleryMediaModel>> list(String eventId, {String? status}) async {
    return _client.getData<List<GalleryMediaModel>>(
      '/api/events/$eventId/gallery',
      query: status != null ? {'status': status} : null,
      parser: (raw) => (raw as List<dynamic>).map((e) => GalleryMediaModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<UploadUrlData> uploadUrl(String eventId, {required String fileName, required String contentType}) async {
    return _client.postData<UploadUrlData>(
      '/api/events/$eventId/gallery/upload-url',
      body: {'fileName': fileName, 'contentType': contentType},
      parser: (raw) => UploadUrlData.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<GalleryMediaModel> confirm(String eventId, Map<String, dynamic> body) async {
    return _client.postData<GalleryMediaModel>(
      '/api/events/$eventId/gallery',
      body: body,
      parser: (raw) => GalleryMediaModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<GalleryMediaModel> approve(String eventId, String mediaId) async {
    return _client.postData<GalleryMediaModel>(
      '/api/events/$eventId/gallery/$mediaId/approve',
      parser: (raw) => GalleryMediaModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<GalleryMediaModel> reject(String eventId, String mediaId) async {
    return _client.postData<GalleryMediaModel>(
      '/api/events/$eventId/gallery/$mediaId/reject',
      parser: (raw) => GalleryMediaModel.fromJson(raw as Map<String, dynamic>),
    );
  }

  Future<void> delete(String eventId, String mediaId) async {
    await _client.deleteData<Map<String, dynamic>>(
      '/api/events/$eventId/gallery/$mediaId',
      parser: (raw) => raw as Map<String, dynamic>,
    );
  }

  Future<void> uploadFile(UploadUrlData data, List<int> bytes, String contentType) async {
    await _client.putBytes(data.uploadUrl, bytes, contentType);
  }
}

class SystemRepository {
  SystemRepository(this._client);

  final ApiClient _client;

  Future<HealthStatus> health() async {
    return _client.getData<HealthStatus>(
      '/healthz',
      parser: (raw) => HealthStatus.fromJson(raw as Map<String, dynamic>),
    );
  }
}
