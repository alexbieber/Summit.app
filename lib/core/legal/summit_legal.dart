import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/env.dart';

/// Open legal URLs or in-app fallback screens.
abstract final class SummitLegal {
  static Future<void> openPrivacy(BuildContext context) =>
      _open(context, url: Env.privacyPolicyUrl, route: '/legal/privacy');

  static Future<void> openTerms(BuildContext context) =>
      _open(context, url: Env.termsOfServiceUrl, route: '/legal/terms');

  static Future<void> openSupport(BuildContext context) async {
    final web = Env.supportUrl;
    if (web != null && web.isNotEmpty) {
      final ok = await _launch(web);
      if (ok) return;
    }
    final email = Env.supportEmail;
    final mailUri = Uri(scheme: 'mailto', path: email, queryParameters: {
      'subject': 'Summit app support',
    });
    if (await canLaunchUrl(mailUri)) {
      await launchUrl(mailUri);
      return;
    }
    if (context.mounted) context.push('/legal/support');
  }

  static Future<void> _open(
    BuildContext context, {
    required String url,
    required String route,
  }) async {
    if (url.isNotEmpty && await _launch(url)) return;
    if (context.mounted) context.push(route);
  }

  static Future<bool> _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
