import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

/// Summit-branded auth screen shell (login, signup, OTP).
class SummitAuthScaffold extends StatelessWidget {
  const SummitAuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.showBack = true,
    this.accentWord,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool showBack;
  /// Optional second word in title shown in accent color (e.g. "Back" in "Welcome Back").
  final String? accentWord;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    return Theme(
      data: SummitTheme.dark,
      child: Scaffold(
        backgroundColor: c.background,
        body: SafeArea(
          child: SummitResponsiveBody(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.summit.horizontalMargin,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBack)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => context.pop(),
                        icon: Icon(Icons.arrow_back_rounded, color: c.textPrimary),
                        style: IconButton.styleFrom(
                          backgroundColor: c.surfaceCard,
                          shape: const CircleBorder(),
                        ),
                      ),
                    ),
                  if (showBack) const SizedBox(height: 24),
                  _AuthTitle(title: title, accentWord: accentWord, c: c),
                  if (subtitle != null) ...[
                    const SizedBox(height: 10),
                    Text(subtitle!, style: SummitText.bodyFor(c).copyWith(color: c.textSecondary)),
                  ],
                  const SizedBox(height: 28),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthTitle extends StatelessWidget {
  const _AuthTitle({required this.title, this.accentWord, required this.c});

  final String title;
  final String? accentWord;
  final SummitPalette c;

  @override
  Widget build(BuildContext context) {
    final layout = context.summit;
    final size = layout.responsiveFontSize(30);
    if (accentWord == null || !title.endsWith(accentWord!)) {
      return Text(title, style: SummitText.displayFor(c).copyWith(fontSize: size));
    }
    final prefix = title.substring(0, title.length - accentWord!.length);
    return RichText(
      text: TextSpan(
        style: SummitText.displayFor(c).copyWith(fontSize: size),
        children: [
          TextSpan(text: prefix),
          TextSpan(text: accentWord, style: TextStyle(color: c.accent)),
        ],
      ),
    );
  }
}

InputDecoration summitAuthInputDecoration(
  SummitPalette c, {
  required String hint,
  Widget? prefixIcon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: SummitText.bodyFor(c).copyWith(color: c.textMuted),
    filled: true,
    fillColor: c.surfaceCard,
    prefixIcon: prefixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c.accent, width: 1.5),
    ),
  );
}
