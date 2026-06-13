import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class Env {
  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String get apiBaseUrl {
    final raw = dotenv.env['API_BASE_URL'] ?? 'https://13.201.167.84';
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  /// Base URL for guest invite links (web or universal link host).
  static String get inviteBaseUrl {
    final raw = dotenv.env['INVITE_BASE_URL'] ?? apiBaseUrl;
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  static String get privacyPolicyUrl =>
      dotenv.env['PRIVACY_POLICY_URL'] ?? 'https://summit.app/legal/privacy';

  static String get termsOfServiceUrl =>
      dotenv.env['TERMS_OF_SERVICE_URL'] ?? 'https://summit.app/legal/terms';

  static String get supportEmail =>
      dotenv.env['SUPPORT_EMAIL'] ?? 'support@summit.app';

  static String? get supportUrl {
    final raw = dotenv.env['SUPPORT_URL'];
    if (raw == null || raw.trim().isEmpty) return null;
    return raw.trim();
  }
}
