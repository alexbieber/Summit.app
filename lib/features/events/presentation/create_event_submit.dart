import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/create_event_provider.dart';

/// Creates event, optionally uploads cover, optionally publishes.
Future<EventSummary> submitCreateEvent(
  WidgetRef ref, {
  required CreateEventDraft draft,
  bool publish = false,
}) async {
  if (draft.title.trim().isEmpty) {
    throw ApiException('Event title is required');
  }
  if (draft.startAt == null || draft.startTime == null) {
    throw ApiException('Event date and start time are required');
  }
  if (!draft.startAt!.isAfter(DateTime.now())) {
    throw ApiException('Event start time must be in the future');
  }
  if (draft.isPhysical && draft.venueName.trim().isEmpty) {
    throw ApiException('Venue name is required for physical events');
  }

  final eventsRepo = ref.read(eventsRepositoryProvider);
  final galleryRepo = ref.read(galleryRepositoryProvider);

  var event = await eventsRepo.createEvent(draft.toApiBody());

  if (draft.coverBytes != null && draft.coverFileName != null) {
    try {
      final fileName = draft.coverFileName!;
      final contentType = draft.coverContentType;
      final upload = await galleryRepo.uploadUrl(event.id, fileName: fileName, contentType: contentType);
      await galleryRepo.uploadFile(upload, draft.coverBytes!, contentType);
      await galleryRepo.confirm(event.id, {
        'mediaId': upload.mediaId,
        'key': upload.key,
        'kind': 'IMAGE',
        'contentType': contentType,
        'size': draft.coverBytes!.length,
        'caption': 'Event cover',
      });
      event = await eventsRepo.updateEvent(event.id, {'coverImageKey': upload.key});
    } on ApiException catch (e) {
      if (publish) {
        throw ApiException('Cover photo upload failed: ${e.message}');
      }
    }
  } else if (publish) {
    throw ApiException('Add a cover photo in Step 1 before publishing');
  }

  if (publish) {
    if (event.coverImageKey == null || event.coverImageKey!.isEmpty) {
      throw ApiException('Cover photo upload failed. Please try again before publishing.');
    }
    event = await eventsRepo.publishEvent(event.id);
  }

  ref.read(selectedEventIdProvider.notifier).state = event.id;
  ref.invalidate(eventsFeedProvider);
  ref.invalidate(selectedEventProvider);
  ref.read(createEventDraftProvider.notifier).reset();

  return event;
}
