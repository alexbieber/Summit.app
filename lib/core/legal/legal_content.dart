/// In-app legal copy (shown when external URLs are unavailable or as WebView fallback).
abstract final class LegalContent {
  static const privacyTitle = 'Privacy Policy';
  static const termsTitle = 'Terms of Service';
  static const supportTitle = 'Help & Support';

  static const privacyBody = '''
Last updated: June 2026

Summit ("we", "our") operates the Summit mobile app for corporate and business events — conferences, summits, offsites, workshops, and delegate registration.

Information we collect
• Account: name, phone number, email (optional), and password (stored securely on our servers).
• Location: when you allow it, we use your device location to show nearby business venues on the map and suggest your city. Location is not tracked in the background.
• Registrations & favorites: programs you save, register for, or view within the app.
• Device: basic technical data needed to run the app (app version, OS).

How we use information
• Provide discover, map, registration, and profile features for corporate events.
• Authenticate you and keep your session secure.
• Improve the app and respond to support requests.

Sharing
We do not sell your personal data. We share data only with service providers that help us operate Summit (e.g. hosting, SMS/OTP if enabled), and when required by law.

Your choices
• You can deny location permission and still browse events.
• You may delete your account from Profile → Delete account.
• Contact us to request access or correction of your data.

Data retention
We retain account data while your account is active and for a reasonable period after deletion as required for legal or security purposes.

Children
Summit is not directed at children under 13.

Contact
Email: support@summit.app

Map tiles © OpenStreetMap contributors · © CARTO (used under open licenses).
''';

  static const termsBody = '''
Last updated: June 2026

By using Summit you agree to these Terms of Service.

Summit is a platform for corporate and business events — conferences, summits, offsites, workshops, and delegate registration. You can discover programs, view venues on a map, and register or RSVP where offered by organizers.

Accounts
You must provide accurate information when registering. You are responsible for activity on your account.

Programs & registration
Event details, pricing, and availability are provided by organizers. Summit is not the organizer unless stated. Refunds and cancellations follow the organizer's policies.

Acceptable use
Do not misuse the app, attempt unauthorized access, scrape data, or use the app for unlawful purposes.

Intellectual property
Summit branding and software are owned by us. Event content belongs to respective organizers.

Disclaimer
The app is provided "as is". We do not guarantee uninterrupted service or accuracy of third-party event data.

Limitation of liability
To the extent permitted by law, we are not liable for indirect damages arising from use of the app or attendance at events.

Changes
We may update these terms. Continued use after changes constitutes acceptance.

Governing law
These terms are governed by the laws of India unless otherwise required by your jurisdiction.

Contact
support@summit.app
''';

  static String supportBody(String email, String? webUrl) => '''
Need help with Summit?

Email: $email
${webUrl != null ? 'Web: $webUrl\n' : ''}
App Store review — Demo login (no server required):
• Welcome → "Try Demo", or
• Phone: 9876543210 · Password: SummitDemo2026!

For account deletion: Profile → Delete account.
''';
}
