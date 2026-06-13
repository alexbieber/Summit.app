import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared navigation for guest and scanner flows.
abstract final class SummitHostNav {
  static const defaultEventId = 'annual-tech-gala-2026';

  static void guestNav(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        if (GoRouterState.of(context).uri.path != '/guests') {
          context.go('/guests');
        }
      case 2:
        context.go('/scanner');
      case 3:
        context.go('/home');
    }
  }

  static void scannerNav(BuildContext context, int index) {
    switch (index) {
      case 0:
        if (GoRouterState.of(context).uri.path != '/scanner') {
          context.go('/scanner');
        }
      case 1:
        context.go('/guests');
      case 2:
        context.go('/analytics');
    }
  }

  static void openEventDetail(BuildContext context, {String? eventId}) {
    context.push('/events/${eventId ?? defaultEventId}');
  }
}
