import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_guard.dart';
import '../models/api_models.dart';

/// Entry points for Summit delegate registration.
abstract final class SummitBooking {
  static void start(BuildContext context, WidgetRef ref, EventSummary event) {
    withLogin(context, ref, () => context.push('/events/${event.id}/book'));
  }
}
