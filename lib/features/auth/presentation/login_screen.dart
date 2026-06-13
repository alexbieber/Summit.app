import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/demo/demo_auth.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../features/legal/presentation/legal_document_screen.dart';
import '../../../shared/widgets/summit/summit_auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _identifierController.text.trim();
    if (phone.isEmpty) {
      _showError('Enter your phone number');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).sendSigninOtp(phone);
      if (!mounted) return;
      context.push('/otp?phone=${Uri.encodeComponent(normalizePhone(phone))}&flow=signin');
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _invalidateSessionCaches() {
    ref.invalidate(authSessionProvider);
    ref.invalidate(eventsFeedProvider);
    ref.invalidate(discoverEventsProvider);
    ref.invalidate(eventsMapMarkersProvider);
    ref.invalidate(myBookingsProvider);
  }

  Future<void> _signInPassword() async {
    final phone = _identifierController.text.trim();
    final password = _passwordController.text;
    if (phone.isEmpty || password.isEmpty) {
      _showError('Enter phone and password');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signinWithPassword(phone: phone, password: password);
      _invalidateSessionCaches();
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _continueWithDemo() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signInDemo();
      _identifierController.text = DemoAuth.demoPhone;
      _passwordController.text = DemoAuth.demoPassword;
      _invalidateSessionCaches();
      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      _showError('Could not start demo session');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final fieldStyle = SummitText.bodyFor(c).copyWith(color: c.textPrimary);

    return SummitAuthScaffold(
      title: 'Welcome Back',
      accentWord: 'Back',
      subtitle: 'Sign in to access corporate programs and delegate passes',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _identifierController,
            style: fieldStyle,
            keyboardType: TextInputType.phone,
            decoration: summitAuthInputDecoration(c, hint: 'Phone or email'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            style: fieldStyle,
            decoration: summitAuthInputDecoration(c, hint: 'Password (optional)'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _sendOtp,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: Text(_loading ? 'Please wait…' : 'Send OTP', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _loading ? null : _signInPassword,
            style: OutlinedButton.styleFrom(
              foregroundColor: c.textPrimary,
              minimumSize: const Size.fromHeight(52),
              side: BorderSide(color: c.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: const Text('Sign in with password'),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _loading ? null : _continueWithDemo,
            child: Text(
              'Continue with Demo (App Store review)',
              style: SummitText.captionFor(c).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              DemoAuth.credentialHint(),
              textAlign: TextAlign.center,
              style: SummitText.captionFor(c).copyWith(color: c.accent.withValues(alpha: 0.9), fontSize: 11),
            ),
          ),
          SummitLegalFooter(
            textColor: c.textMuted,
            linkColor: c.accent,
            prefix: 'By signing in you agree to our ',
          ),
          const SizedBox(height: 24),
          Center(
            child: RichText(
              text: TextSpan(
                style: SummitText.bodyFor(c).copyWith(color: c.textSecondary),
                children: [
                  const TextSpan(text: "Don't have an account? "),
                  TextSpan(
                    text: 'Sign up',
                    style: TextStyle(color: c.accent, fontWeight: FontWeight.w700),
                    recognizer: TapGestureRecognizer()..onTap = () => context.push('/signup'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
