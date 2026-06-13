import '../config/env.dart';

String guestInviteUrl(String inviteToken) {
  return '${Env.inviteBaseUrl}/rsvp/invite/$inviteToken';
}
