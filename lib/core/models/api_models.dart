class UserModel {
  const UserModel({
    required this.id,
    this.name,
    this.phone,
    this.email,
    this.isVerified = false,
    this.roles = const [],
  });

  final String id;
  final String? name;
  final String? phone;
  final String? email;
  final bool isVerified;
  final List<String> roles;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      roles: (json['roles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class AuthResult {
  const AuthResult({required this.user, required this.accessToken, required this.refreshToken});

  final UserModel user;
  final String accessToken;
  final String refreshToken;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
    );
  }
}

class EventSummary {
  const EventSummary({
    required this.id,
    required this.title,
    this.status,
    this.description,
    this.startAt,
    this.endAt,
    this.coverImageKey,
    this.coverImageUrl,
    this.venue,
    this.rsvpStatus,
    this.inviteToken,
    this.minPrice,
    this.currency = 'INR',
    this.isFree,
    this.category,
    this.offerText,
    this.multipleDates = false,
    this.artists = const [],
  });

  final String id;
  final String title;
  final String? status;
  final String? description;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? coverImageKey;
  final String? coverImageUrl;
  final Map<String, dynamic>? venue;
  final String? rsvpStatus;
  final String? inviteToken;
  final double? minPrice;
  final String currency;
  final bool? isFree;
  final String? category;
  final String? offerText;
  final bool multipleDates;
  final List<String> artists;

  double? get venueLat {
    final v = venue?['lat'] ?? venue?['latitude'];
    if (v is num) return v.toDouble();
    return null;
  }

  double? get venueLng {
    final v = venue?['lng'] ?? venue?['longitude'];
    if (v is num) return v.toDouble();
    return null;
  }

  EventSummary copyWith({
    double? minPrice,
    bool? isFree,
    String? category,
    String? offerText,
    bool? multipleDates,
    List<String>? artists,
    String? rsvpStatus,
  }) {
    return EventSummary(
      id: id,
      title: title,
      status: status,
      description: description,
      startAt: startAt,
      endAt: endAt,
      coverImageKey: coverImageKey,
      coverImageUrl: coverImageUrl,
      venue: venue,
      rsvpStatus: rsvpStatus ?? this.rsvpStatus,
      inviteToken: inviteToken,
      minPrice: minPrice ?? this.minPrice,
      currency: currency,
      isFree: isFree ?? this.isFree,
      category: category ?? this.category,
      offerText: offerText ?? this.offerText,
      multipleDates: multipleDates ?? this.multipleDates,
      artists: artists ?? this.artists,
    );
  }

  factory EventSummary.fromJson(Map<String, dynamic> json) {
    final artistsRaw = json['artists'];
    List<String> artists = const [];
    if (artistsRaw is List) {
      artists = artistsRaw.map((e) {
        if (e is String) return e;
        if (e is Map) return (e['name'] as String?) ?? '';
        return '';
      }).where((s) => s.isNotEmpty).toList();
    }
    final price = json['minPrice'] ?? json['priceFrom'] ?? json['startingPrice'];
    return EventSummary(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Event',
      status: json['status'] as String?,
      description: json['description'] as String?,
      startAt: _parseDate(json['startAt']),
      endAt: _parseDate(json['endAt']),
      coverImageKey: json['coverImageKey'] as String?,
      coverImageUrl: json['coverImageUrl'] as String? ?? json['coverUrl'] as String?,
      venue: json['venue'] as Map<String, dynamic>?,
      rsvpStatus: json['rsvpStatus'] as String?,
      inviteToken: json['inviteToken'] as String?,
      minPrice: price is num ? price.toDouble() : null,
      currency: json['currency'] as String? ?? 'INR',
      isFree: json['isFree'] as bool? ?? (price == 0),
      category: json['category'] as String? ?? json['genre'] as String?,
      offerText: json['offerText'] as String? ?? json['offer'] as String?,
      multipleDates: json['multipleDates'] as bool? ?? json['hasMultipleSlots'] as bool? ?? false,
      artists: artists,
    );
  }

  String get venueLabel {
    if (venue == null) return '';
    final name = venue!['name'] as String?;
    final address = venue!['address'] as String?;
    if (name != null && address != null) return '$name, $address';
    return name ?? address ?? '';
  }
}

class EventsFeed {
  const EventsFeed({
    this.hostEvents = const [],
    this.cohostEvents = const [],
    this.invitedEvents = const [],
  });

  final List<EventSummary> hostEvents;
  final List<EventSummary> cohostEvents;
  final List<EventSummary> invitedEvents;

  List<EventSummary> get allHostSide => [...hostEvents, ...cohostEvents];

  /// Published events for the Summit discover experience.
  List<EventSummary> get discoverCatalog {
    final seen = <String>{};
    final out = <EventSummary>[];
    for (final e in [...invitedEvents, ...hostEvents, ...cohostEvents]) {
      if ((e.status ?? '').toUpperCase() == 'PUBLISHED' && seen.add(e.id)) {
        out.add(e);
      }
    }
    out.sort((a, b) => (a.startAt ?? DateTime(2100)).compareTo(b.startAt ?? DateTime(2100)));
    return out;
  }

  /// Events the user has been invited to (bookings / tickets).
  List<EventSummary> get myBookings {
    return invitedEvents
        .where((e) => (e.status ?? '').toUpperCase() == 'PUBLISHED')
        .toList()
      ..sort((a, b) => (a.startAt ?? DateTime(2100)).compareTo(b.startAt ?? DateTime(2100)));
  }

  factory EventsFeed.fromJson(Map<String, dynamic> json) {
    List<EventSummary> parseList(dynamic raw) =>
        (raw as List<dynamic>? ?? []).map((e) => EventSummary.fromJson(e as Map<String, dynamic>)).toList();

    return EventsFeed(
      hostEvents: parseList(json['hostEvents']),
      cohostEvents: parseList(json['cohostEvents']),
      invitedEvents: parseList(json['invitedEvents']),
    );
  }
}

class GuestModel {
  const GuestModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.inviteToken,
    this.groups = const [],
    this.rsvpStatus,
    this.checkedIn = false,
    this.plusXAllowed,
  });

  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? inviteToken;
  final List<GuestGroupRef> groups;
  final String? rsvpStatus;
  final bool checkedIn;
  final int? plusXAllowed;

  factory GuestModel.fromJson(Map<String, dynamic> json) {
    final rsvp = json['rsvp'] as Map<String, dynamic>?;
    return GuestModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Guest',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      inviteToken: json['inviteToken'] as String?,
      groups: (json['groups'] as List<dynamic>? ?? [])
          .map((e) => GuestGroupRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      rsvpStatus: rsvp?['status'] as String?,
      checkedIn: rsvp?['checkedIn'] as bool? ?? false,
      plusXAllowed: json['plusXAllowed'] as int?,
    );
  }
}

class GuestGroupRef {
  const GuestGroupRef({required this.id, required this.name});

  final String id;
  final String name;

  factory GuestGroupRef.fromJson(Map<String, dynamic> json) {
    return GuestGroupRef(id: json['_id'] as String? ?? '', name: json['name'] as String? ?? '');
  }
}

class GuestGroupModel {
  const GuestGroupModel({
    required this.id,
    required this.name,
    this.plusXDefault,
    this.memberCount = 0,
    this.members = const [],
  });

  final String id;
  final String name;
  final int? plusXDefault;
  final int memberCount;
  final List<String> members;

  factory GuestGroupModel.fromJson(Map<String, dynamic> json) {
    return GuestGroupModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Group',
      plusXDefault: json['plusXDefault'] as int?,
      memberCount: json['memberCount'] as int? ?? 0,
    );
  }
}

class SubEventModel {
  const SubEventModel({
    required this.id,
    required this.title,
    this.description,
    this.imageKey,
    this.venue,
    this.startAt,
    this.endAt,
    this.ticketRequired = false,
    this.groupIds = const [],
  });

  final String id;
  final String title;
  final String? description;
  final String? imageKey;
  final String? venue;
  final DateTime? startAt;
  final DateTime? endAt;
  final bool ticketRequired;
  final List<String> groupIds;

  factory SubEventModel.fromJson(Map<String, dynamic> json) {
    return SubEventModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      imageKey: json['imageKey'] as String?,
      venue: json['venue'] as String?,
      startAt: _parseDate(json['startAt']),
      endAt: _parseDate(json['endAt']),
      ticketRequired: json['ticketRequired'] as bool? ?? false,
      groupIds: (json['groupIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    );
  }
}

class FormModel {
  const FormModel({
    required this.id,
    required this.title,
    this.kind = 'RSVP',
    this.active = true,
    this.fields = const [],
  });

  final String id;
  final String title;
  final String kind;
  final bool active;
  final List<Map<String, dynamic>> fields;

  factory FormModel.fromJson(Map<String, dynamic> json) {
    return FormModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Form',
      kind: json['kind'] as String? ?? 'RSVP',
      active: json['active'] as bool? ?? true,
      fields: (json['fields'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>(),
    );
  }
}

class FormResponseModel {
  const FormResponseModel({required this.id, this.guestName, this.answers = const {}});

  final String id;
  final String? guestName;
  final Map<String, dynamic> answers;

  factory FormResponseModel.fromJson(Map<String, dynamic> json) {
    final guest = json['guestId'];
    String? name;
    if (guest is Map) name = guest['name'] as String?;
    return FormResponseModel(
      id: json['_id'] as String? ?? '',
      guestName: name,
      answers: (json['answers'] as Map<String, dynamic>?) ?? {},
    );
  }
}

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    this.status = 'TODO',
    this.priority,
    this.phase,
    this.dueAt,
    this.assigneeNames = const [],
    this.subEventTitle,
    this.blockedNote,
  });

  final String id;
  final String title;
  final String? description;
  final String status;
  final String? priority;
  final String? phase;
  final DateTime? dueAt;
  final List<String> assigneeNames;
  final String? subEventTitle;
  final String? blockedNote;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final assignees = json['assigneeIds'] as List<dynamic>? ?? [];
    final names = assignees.map((a) {
      if (a is Map) return a['name'] as String? ?? '';
      return '';
    }).where((n) => n.isNotEmpty).toList();

    final sub = json['subEventId'];
    String? subTitle;
    if (sub is Map) subTitle = sub['title'] as String?;

    return TaskModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Task',
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'TODO',
      priority: json['priority'] as String?,
      phase: json['phase'] as String?,
      dueAt: _parseDate(json['dueAt']),
      assigneeNames: names,
      subEventTitle: subTitle,
      blockedNote: json['blockedNote'] as String?,
    );
  }
}

class TaskCommentModel {
  const TaskCommentModel({required this.id, required this.body, this.authorName});

  final String id;
  final String body;
  final String? authorName;

  factory TaskCommentModel.fromJson(Map<String, dynamic> json) {
    final user = json['userId'];
    return TaskCommentModel(
      id: json['_id'] as String? ?? '',
      body: json['body'] as String? ?? '',
      authorName: user is Map ? user['name'] as String? : null,
    );
  }
}

class GalleryMediaModel {
  const GalleryMediaModel({
    required this.id,
    required this.kind,
    required this.status,
    this.url,
    this.caption,
    this.key,
  });

  final String id;
  final String kind;
  final String status;
  final String? url;
  final String? caption;
  final String? key;

  factory GalleryMediaModel.fromJson(Map<String, dynamic> json) {
    return GalleryMediaModel(
      id: json['_id'] as String? ?? '',
      kind: json['kind'] as String? ?? 'IMAGE',
      status: json['status'] as String? ?? 'PENDING',
      url: json['url'] as String?,
      caption: json['caption'] as String?,
      key: json['key'] as String?,
    );
  }
}

class UploadUrlData {
  const UploadUrlData({required this.uploadUrl, required this.key, required this.mediaId});

  final String uploadUrl;
  final String key;
  final String mediaId;

  factory UploadUrlData.fromJson(Map<String, dynamic> json) {
    return UploadUrlData(
      uploadUrl: json['uploadUrl'] as String? ?? '',
      key: json['key'] as String? ?? '',
      mediaId: json['mediaId'] as String? ?? '',
    );
  }
}

class RsvpRecordModel {
  const RsvpRecordModel({
    required this.id,
    required this.status,
    required this.guestId,
    required this.guestName,
    this.plusCount,
    this.checkedIn = false,
  });

  final String id;
  final String status;
  final String guestId;
  final String guestName;
  final int? plusCount;
  final bool checkedIn;

  factory RsvpRecordModel.fromJson(Map<String, dynamic> json) {
    final guest = json['guestId'];
    return RsvpRecordModel(
      id: json['_id'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      guestId: guest is Map ? guest['_id'] as String? ?? '' : json['guestId'] as String? ?? '',
      guestName: guest is Map ? guest['name'] as String? ?? 'Guest' : 'Guest',
      plusCount: json['plusCount'] as int?,
      checkedIn: json['checkedIn'] as bool? ?? false,
    );
  }
}

class CoHostModel {
  const CoHostModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.canEdit = false,
    this.canManageGuests = false,
    this.canManageTasks = false,
    this.canScan = false,
    this.canManageGallery = false,
  });

  final String id;
  final String userId;
  final String userName;
  final bool canEdit;
  final bool canManageGuests;
  final bool canManageTasks;
  final bool canScan;
  final bool canManageGallery;

  factory CoHostModel.fromJson(Map<String, dynamic> json) {
    final user = json['userId'];
    return CoHostModel(
      id: json['_id'] as String? ?? '',
      userId: user is Map ? user['_id'] as String? ?? '' : json['userId'] as String? ?? '',
      userName: user is Map ? user['name'] as String? ?? 'Co-host' : 'Co-host',
      canEdit: json['canEdit'] as bool? ?? false,
      canManageGuests: json['canManageGuests'] as bool? ?? false,
      canManageTasks: json['canManageTasks'] as bool? ?? false,
      canScan: json['canScan'] as bool? ?? false,
      canManageGallery: json['canManageGallery'] as bool? ?? false,
    );
  }
}

class HealthStatus {
  const HealthStatus({required this.status, this.env});

  final String status;
  final String? env;

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    return HealthStatus(status: json['status'] as String? ?? 'unknown', env: json['env'] as String?);
  }
}

class ScannerInitData {
  const ScannerInitData({required this.event, this.subEvents = const []});

  final EventSummary event;
  final List<SubEventModel> subEvents;

  factory ScannerInitData.fromJson(Map<String, dynamic> json) {
    return ScannerInitData(
      event: EventSummary.fromJson(json['event'] as Map<String, dynamic>),
      subEvents: (json['subEvents'] as List<dynamic>? ?? [])
          .map((e) => SubEventModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScanResult {
  const ScanResult({
    this.success = false,
    this.alreadyCheckedIn = false,
    this.guest,
    this.subEvent,
    this.checkedInAt,
    this.message,
  });

  final bool success;
  final bool alreadyCheckedIn;
  final Map<String, dynamic>? guest;
  final Map<String, dynamic>? subEvent;
  final String? checkedInAt;
  final String? message;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      success: json['success'] as bool? ?? false,
      alreadyCheckedIn: json['alreadyCheckedIn'] as bool? ?? false,
      guest: json['guest'] as Map<String, dynamic>?,
      subEvent: json['subEvent'] as Map<String, dynamic>?,
      checkedInAt: json['checkedInAt'] as String?,
      message: json['message'] as String?,
    );
  }

  String get guestName => guest?['name'] as String? ?? 'Guest';
}

class AnalyticsData {
  const AnalyticsData({
    this.totalGuests = 0,
    this.confirmed = 0,
    this.declined = 0,
    this.pending = 0,
    this.checkedIn = 0,
    this.checkinTimeline = const [],
    this.groupBreakdown = const [],
  });

  final int totalGuests;
  final int confirmed;
  final int declined;
  final int pending;
  final int checkedIn;
  final List<Map<String, dynamic>> checkinTimeline;
  final List<Map<String, dynamic>> groupBreakdown;

  factory AnalyticsData.fromJson(Map<String, dynamic> json) {
    final rsvp = json['rsvp'] as Map<String, dynamic>? ?? {};
    return AnalyticsData(
      totalGuests: rsvp['totalGuests'] as int? ?? 0,
      confirmed: rsvp['confirmed'] as int? ?? 0,
      declined: rsvp['declined'] as int? ?? 0,
      pending: rsvp['pending'] as int? ?? (rsvp['noResponse'] as int? ?? 0),
      checkedIn: rsvp['checkedIn'] as int? ?? 0,
      checkinTimeline: (json['checkinTimeline'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>(),
      groupBreakdown: (json['groupBreakdown'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>(),
    );
  }
}

class RsvpInviteData {
  const RsvpInviteData({
    this.guest,
    this.event,
    this.maxPlusX = 0,
    this.rsvp,
    this.form,
  });

  final Map<String, dynamic>? guest;
  final Map<String, dynamic>? event;
  final int maxPlusX;
  final Map<String, dynamic>? rsvp;
  final Map<String, dynamic>? form;

  factory RsvpInviteData.fromJson(Map<String, dynamic> json) {
    return RsvpInviteData(
      guest: json['guest'] as Map<String, dynamic>?,
      event: json['event'] as Map<String, dynamic>?,
      maxPlusX: json['maxPlusX'] as int? ?? 0,
      rsvp: json['rsvp'] as Map<String, dynamic>?,
      form: json['form'] as Map<String, dynamic>?,
    );
  }
}

class RsvpSubmitResult {
  const RsvpSubmitResult({this.rsvp, this.guest, this.event});

  final Map<String, dynamic>? rsvp;
  final Map<String, dynamic>? guest;
  final Map<String, dynamic>? event;

  factory RsvpSubmitResult.fromJson(Map<String, dynamic> json) {
    return RsvpSubmitResult(
      rsvp: json['rsvp'] as Map<String, dynamic>?,
      guest: json['guest'] as Map<String, dynamic>?,
      event: json['event'] as Map<String, dynamic>?,
    );
  }

  String? get qrToken => rsvp?['qrToken'] as String?;
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}

String normalizePhone(String input) {
  final trimmed = input.trim();
  if (trimmed.startsWith('+')) return trimmed;
  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 10) return '+91$digits';
  if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
  return '+$digits';
}
