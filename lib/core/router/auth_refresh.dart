import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../models/api_models.dart';

/// Notifies [GoRouter] when auth session changes for redirects.
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(this._ref) {
    _ref.listen(authSessionProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;

  AsyncValue<UserModel?> get auth => _ref.read(authSessionProvider);
}

final authRefreshNotifierProvider = Provider<AuthRefreshNotifier>((ref) {
  final notifier = AuthRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);
  ref.watch(authSessionProvider);
  return notifier;
});

bool isPublicRoute(String location) {
  if (location == '/splash') return true;
  if (location == '/welcome' || location == '/login' || location == '/signup') return true;
  if (location.startsWith('/otp')) return true;
  if (location == '/home' || location == '/map') return true;
  if (location == '/notifications' || location == '/saved') return true;
  if (location.startsWith('/rsvp/invite/')) return true;
  if (location.startsWith('/rsvp/form')) return true;
  if (location.startsWith('/rsvp/confirmation')) return true;
  if (location.startsWith('/legal/')) return true;
  // Event detail (not checkout)
  final eventDetail = RegExp(r'^/events/[^/]+$');
  if (eventDetail.hasMatch(location)) return true;
  return false;
}

/// Routes that require a signed-in user.
bool requiresAuthRoute(String location) {
  if (location == '/bookings' || location == '/profile') return true;
  if (location.endsWith('/book') && location.startsWith('/events/')) return true;
  return false;
}

/// Summit public app: host/CRM routes redirect to discover home.
bool isSummitBlockedHostRoute(String location) {
  if (location.startsWith('/guests')) return true;
  if (location.startsWith('/scanner')) return true;
  if (location.startsWith('/analytics')) return true;
  if (location.startsWith('/forms')) return true;
  if (location.startsWith('/tasks')) return true;
  if (location == '/gallery') return true;
  if (location.startsWith('/sub-events')) return true;
  if (location == '/rsvp/monitor') return true;
  if (location == '/cohosts') return true;
  if (location.contains('/manage')) return true;
  if (location.contains('/edit') && location.startsWith('/events/')) return true;
  return false;
}

String? authRedirect(Ref ref, String location) {
  final auth = ref.read(authSessionProvider);
  if (auth.isLoading) {
    if (location != '/splash') return '/splash';
    return null;
  }

  final loggedIn = auth.valueOrNull != null;
  final isPublic = isPublicRoute(location);

  if (!loggedIn && requiresAuthRoute(location)) return '/login';
  if (!loggedIn && !isPublic) return '/welcome';
  if (loggedIn && (location == '/welcome' || location == '/login' || location == '/signup' || location.startsWith('/otp'))) {
    return '/home';
  }
  if (loggedIn && location == '/splash') return '/home';
  if (location == '/home/active') return '/home';
  if (isSummitBlockedHostRoute(location)) return '/home';
  return null;
}
