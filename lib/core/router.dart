// lib/core/router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'router/auth_refresh.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/presentation/otp_verification_screen.dart';
import '../features/home/presentation/discover_home_screen.dart';
import '../features/home/presentation/map_screen.dart';
import '../features/bookings/presentation/my_bookings_screen.dart';
import '../features/bookings/presentation/event_booking_screen.dart';
import '../features/bookings/presentation/saved_events_screen.dart';
import '../features/home/presentation/notifications_screen.dart';
import '../features/events/presentation/event_detail_screen.dart';
import '../features/rsvp/presentation/rsvp_form_screen.dart';
import '../features/rsvp/presentation/invite_landing_screen.dart';
import '../features/rsvp/presentation/rsvp_confirmation_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/legal/presentation/legal_document_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(authRefreshNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(ref, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          final flow = state.uri.queryParameters['flow'] ?? 'signin';
          return OtpVerificationScreen(phone: phone, flow: flow);
        },
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const DiscoverHomeScreen(),
      ),
      GoRoute(
        path: '/home/active',
        redirect: (context, state) => '/home',
      ),
      GoRoute(
        path: '/map',
        name: 'map',
        builder: (context, state) => const MapScreen(),
      ),
      GoRoute(
        path: '/bookings',
        name: 'bookings',
        builder: (context, state) => const MyBookingsScreen(),
      ),
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        redirect: (context, state) => '/bookings',
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/saved',
        name: 'saved',
        builder: (context, state) => const SavedEventsScreen(),
      ),
      GoRoute(
        path: '/events/:eventId',
        name: 'eventDetail',
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return EventDetailScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/events/:eventId/book',
        name: 'eventBook',
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'] ?? '';
          return EventBookingScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/events/:eventId/manage',
        redirect: (context, state) => '/events/${state.pathParameters['eventId']}',
      ),
      GoRoute(
        path: '/events/:eventId/edit',
        redirect: (context, state) => '/events/${state.pathParameters['eventId']}',
      ),
      GoRoute(
        path: '/create-event/step1',
        name: 'createEventStep1',
        redirect: (context, state) => '/home',
      ),
      GoRoute(
        path: '/create-event/step2',
        redirect: (context, state) => '/home',
      ),
      GoRoute(
        path: '/create-event/step3',
        redirect: (context, state) => '/home',
      ),
      GoRoute(
        path: '/create-event/step4',
        redirect: (context, state) => '/home',
      ),
      GoRoute(path: '/guests', redirect: (context, state) => '/home'),
      GoRoute(path: '/guests/groups', redirect: (context, state) => '/home'),
      GoRoute(path: '/guests/add', redirect: (context, state) => '/home'),
      GoRoute(path: '/guests/profile', redirect: (context, state) => '/home'),
      GoRoute(
        path: '/rsvp/invite/:token',
        name: 'inviteLanding',
        builder: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return InviteLandingScreen(inviteToken: token);
        },
      ),
      GoRoute(
        path: '/rsvp/form',
        name: 'rsvpForm',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return RsvpFormScreen(inviteToken: token);
        },
      ),
      GoRoute(
        path: '/rsvp/confirmation',
        name: 'rsvpConfirmation',
        builder: (context, state) {
          final qrToken = state.uri.queryParameters['qrToken'];
          return RsvpConfirmationScreen(qrToken: qrToken);
        },
      ),
      GoRoute(path: '/scanner', redirect: (context, state) => '/home'),
      GoRoute(path: '/scanner/success', redirect: (context, state) => '/home'),
      GoRoute(path: '/scanner/warning', redirect: (context, state) => '/home'),
      GoRoute(path: '/scanner/error', redirect: (context, state) => '/home'),
      GoRoute(path: '/analytics', redirect: (context, state) => '/home'),
      GoRoute(path: '/analytics/rsvp-breakdown', redirect: (context, state) => '/home'),
      GoRoute(path: '/analytics/checkin-timeline', redirect: (context, state) => '/home'),
      GoRoute(path: '/forms', redirect: (context, state) => '/home'),
      GoRoute(path: '/forms/:formId', redirect: (context, state) => '/home'),
      GoRoute(path: '/tasks', redirect: (context, state) => '/home'),
      GoRoute(path: '/tasks/:taskId', redirect: (context, state) => '/home'),
      GoRoute(path: '/gallery', redirect: (context, state) => '/home'),
      GoRoute(path: '/sub-events', redirect: (context, state) => '/home'),
      GoRoute(path: '/rsvp/monitor', redirect: (context, state) => '/home'),
      GoRoute(path: '/cohosts', redirect: (context, state) => '/home'),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        redirect: (context, state) => '/profile',
      ),
      GoRoute(
        path: '/legal/privacy',
        name: 'legalPrivacy',
        builder: (context, state) => const LegalDocumentScreen(type: LegalDocType.privacy),
      ),
      GoRoute(
        path: '/legal/terms',
        name: 'legalTerms',
        builder: (context, state) => const LegalDocumentScreen(type: LegalDocType.terms),
      ),
      GoRoute(
        path: '/legal/support',
        name: 'legalSupport',
        builder: (context, state) => const LegalDocumentScreen(type: LegalDocType.support),
      ),
    ],
  );
});
