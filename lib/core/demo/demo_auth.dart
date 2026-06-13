import '../auth/token_storage.dart';
import '../discover/demo_bookings_storage.dart';
import '../models/api_models.dart' show UserModel, normalizePhone;

/// Demo login for App Store review and local testing (no backend required).
abstract final class DemoAuth {
  /// Use in App Store Connect → App Review Information → Sign-in required.
  static const demoPhone = '9876543210';
  static const demoPassword = 'SummitDemo2026!';

  static const demoAccessToken = 'summit_demo_access_token_v1';
  static const demoRefreshToken = 'summit_demo_refresh_token_v1';

  static const demoUser = UserModel(
    id: 'demo-user-summit',
    name: 'Summit Demo',
    phone: demoPhone,
    email: 'demo@summit.app',
    isVerified: true,
    roles: ['guest'],
  );

  static bool matchesCredentials(String phone, String password) {
    return normalizePhone(phone) == normalizePhone(demoPhone) && password == demoPassword;
  }

  static Future<bool> isDemoSession(TokenStorage storage) async {
    final token = await storage.getAccessToken();
    return token == demoAccessToken;
  }

  static Future<void> signIn(TokenStorage storage) async {
    await storage.saveTokens(access: demoAccessToken, refresh: demoRefreshToken);
    await storage.savePhone(normalizePhone(demoPhone));
    await storage.setDemoMode(true);
  }

  static Future<void> signOut(TokenStorage storage) async {
    await DemoBookingsStorage.clear();
    await storage.clear();
  }

  static String credentialHint() =>
      'Demo: phone $demoPhone · password $demoPassword';
}
