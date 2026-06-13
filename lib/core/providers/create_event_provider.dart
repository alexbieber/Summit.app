import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateEventDraft {
  const CreateEventDraft({
    this.title = '',
    this.category = 'Gala',
    this.coverBytes,
    this.coverFileName,
    this.coverContentType = 'image/jpeg',
    this.startDate,
    this.startTime,
    this.endTime,
    this.isPhysical = true,
    this.venueName = '',
    this.address = '',
    this.city = '',
    this.zip = '',
    this.latitude,
    this.longitude,
    this.description = '',
    this.plusOnesAllowed = false,
    this.plusXGlobal = 1,
  });

  final String title;
  final String category;
  final Uint8List? coverBytes;
  final String? coverFileName;
  final String coverContentType;
  final DateTime? startDate;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final bool isPhysical;
  final String venueName;
  final String address;
  final String city;
  final String zip;
  final double? latitude;
  final double? longitude;
  final String description;
  final bool plusOnesAllowed;
  final int plusXGlobal;

  CreateEventDraft copyWith({
    String? title,
    String? category,
    Uint8List? coverBytes,
    String? coverFileName,
    String? coverContentType,
    DateTime? startDate,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? isPhysical,
    String? venueName,
    String? address,
    String? city,
    String? zip,
    double? latitude,
    double? longitude,
    String? description,
    bool? plusOnesAllowed,
    int? plusXGlobal,
    bool clearCover = false,
  }) {
    return CreateEventDraft(
      title: title ?? this.title,
      category: category ?? this.category,
      coverBytes: clearCover ? null : (coverBytes ?? this.coverBytes),
      coverFileName: clearCover ? null : (coverFileName ?? this.coverFileName),
      coverContentType: coverContentType ?? this.coverContentType,
      startDate: startDate ?? this.startDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isPhysical: isPhysical ?? this.isPhysical,
      venueName: venueName ?? this.venueName,
      address: address ?? this.address,
      city: city ?? this.city,
      zip: zip ?? this.zip,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      plusOnesAllowed: plusOnesAllowed ?? this.plusOnesAllowed,
      plusXGlobal: plusXGlobal ?? this.plusXGlobal,
    );
  }

  DateTime? get startAt {
    if (startDate == null || startTime == null) return null;
    return DateTime(
      startDate!.year,
      startDate!.month,
      startDate!.day,
      startTime!.hour,
      startTime!.minute,
    );
  }

  DateTime? get endAt {
    final start = startAt;
    if (start == null) return null;

    if (endTime != null) {
      var end = DateTime(
        startDate!.year,
        startDate!.month,
        startDate!.day,
        endTime!.hour,
        endTime!.minute,
      );
      if (!end.isAfter(start)) {
        end = end.add(const Duration(days: 1));
      }
      return end;
    }

    return start.add(const Duration(hours: 4));
  }

  DateTime? get rsvpDeadline {
    final start = startAt;
    if (start == null) return null;

    var deadline = start.subtract(const Duration(days: 7));
    final now = DateTime.now();
    final latestAllowed = start.subtract(const Duration(minutes: 30));

    if (deadline.isBefore(now)) {
      deadline = now.add(const Duration(minutes: 15));
    }
    if (deadline.isAfter(latestAllowed)) {
      deadline = latestAllowed;
    }
    if (!deadline.isBefore(start)) {
      deadline = start.subtract(const Duration(minutes: 30));
    }
    return deadline;
  }

  Map<String, dynamic> toApiBody({String? coverImageKey}) {
    final start = startAt;
    final end = endAt;
    final deadline = rsvpDeadline;

    final body = <String, dynamic>{
      'title': title.trim().isEmpty ? 'Untitled Event' : title.trim(),
    };

    if (plusOnesAllowed) {
      body['plusXGlobal'] = plusXGlobal.clamp(1, 10);
    } else {
      body['plusXGlobal'] = 0;
    }

    if (description.trim().isNotEmpty) {
      body['description'] = description.trim();
    }
    if (coverImageKey != null && coverImageKey.isNotEmpty) {
      body['coverImageKey'] = coverImageKey;
    }

    if (isPhysical) {
      final name = venueName.trim();
      if (name.isNotEmpty) {
        final venueAddress = [address, city, zip].where((s) => s.trim().isNotEmpty).join(', ');
        body['venue'] = {
          'name': name,
          if (venueAddress.isNotEmpty) 'address': venueAddress,
          if (city.trim().isNotEmpty) 'city': city.trim(),
          if (latitude != null) 'lat': latitude,
          if (longitude != null) 'lng': longitude,
        };
      }
    } else {
      body['venue'] = {'name': 'Virtual Event'};
    }

    if (start != null) {
      body['startAt'] = _toApiDate(start);
    }
    if (end != null) {
      body['endAt'] = _toApiDate(end);
    }
    if (deadline != null) {
      body['rsvpDeadline'] = _toApiDate(deadline);
    }

    return body;
  }

  static String _toApiDate(DateTime value) => value.toUtc().toIso8601String();
}

class CreateEventDraftNotifier extends StateNotifier<CreateEventDraft> {
  CreateEventDraftNotifier() : super(const CreateEventDraft());

  void update(CreateEventDraft Function(CreateEventDraft current) fn) {
    state = fn(state);
  }

  void reset() => state = const CreateEventDraft();
}

final createEventDraftProvider = StateNotifierProvider<CreateEventDraftNotifier, CreateEventDraft>((ref) {
  return CreateEventDraftNotifier();
});
