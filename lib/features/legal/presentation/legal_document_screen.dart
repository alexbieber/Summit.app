import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/legal/legal_content.dart';
import '../../../core/legal/summit_legal.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

enum LegalDocType { privacy, terms, support }

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.type});

  final LegalDocType type;

  static LegalDocType? fromPath(String path) {
    if (path.contains('privacy')) return LegalDocType.privacy;
    if (path.contains('terms')) return LegalDocType.terms;
    if (path.contains('support')) return LegalDocType.support;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final (title, body) = switch (type) {
      LegalDocType.privacy => (LegalContent.privacyTitle, LegalContent.privacyBody),
      LegalDocType.terms => (LegalContent.termsTitle, LegalContent.termsBody),
      LegalDocType.support => (
          LegalContent.supportTitle,
          LegalContent.supportBody(Env.supportEmail, Env.supportUrl),
        ),
    };

    final externalUrl = switch (type) {
      LegalDocType.privacy => Env.privacyPolicyUrl,
      LegalDocType.terms => Env.termsOfServiceUrl,
      LegalDocType.support => Env.supportUrl,
    };

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: c.background,
      ),
      body: SummitResponsiveBody(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.summit.horizontalMargin,
            8,
            context.summit.horizontalMargin,
            32,
          ),
          children: [
            if (externalUrl != null && externalUrl.isNotEmpty) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  if (type == LegalDocType.support) {
                    await SummitLegal.openSupport(context);
                  } else if (type == LegalDocType.privacy) {
                    await SummitLegal.openPrivacy(context);
                  } else {
                    await SummitLegal.openTerms(context);
                  }
                },
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Open in browser'),
              ),
              const SizedBox(height: 16),
            ],
            Text(body.trim(), style: SummitText.bodyFor(c).copyWith(height: 1.55)),
          ],
        ),
      ),
    );
  }
}

/// Footer with tappable Privacy · Terms links.
class SummitLegalFooter extends StatelessWidget {
  const SummitLegalFooter({
    super.key,
    this.textColor,
    this.linkColor,
    this.prefix = 'By continuing, you agree to our ',
  });

  final Color? textColor;
  final Color? linkColor;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final bodyColor = textColor ?? c.textSecondary;
    final accent = linkColor ?? c.accent;
    final base = SummitText.captionFor(c).copyWith(color: bodyColor, height: 1.5);

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: prefix),
          TextSpan(
            text: 'Terms of Service',
            style: TextStyle(color: accent, fontWeight: FontWeight.w600),
            recognizer: TapGestureRecognizer()..onTap = () => SummitLegal.openTerms(context),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(color: accent, fontWeight: FontWeight.w600),
            recognizer: TapGestureRecognizer()..onTap = () => SummitLegal.openPrivacy(context),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
