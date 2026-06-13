import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../legal/presentation/legal_document_screen.dart';
import '../../../shared/widgets/summit/summit_auth_widgets.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _continueSignup() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || phone.isEmpty || password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name, phone, and password (8+ chars) are required')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signupPhone(
            name: name,
            phone: phone,
            password: password,
            email: email.isEmpty ? null : email,
          );
      if (!mounted) return;
      final normalized = normalizePhone(phone);
      context.push('/otp?phone=${Uri.encodeComponent(normalized)}&flow=signup');
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _labeledField(
    SummitPalette c, {
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: SummitText.captionFor(c)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          style: SummitText.bodyFor(c).copyWith(color: c.textPrimary),
          decoration: summitAuthInputDecoration(c, hint: hint, prefixIcon: prefixIcon),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;

    return SummitAuthScaffold(
      title: 'Create account',
      subtitle: 'Step 1 — your business profile for Summit',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: List.generate(
              3,
              (i) => Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  decoration: BoxDecoration(
                    color: i == 0 ? c.accent : c.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _labeledField(c, label: 'Full name', hint: 'Your name', controller: _nameController),
          const SizedBox(height: 16),
          _labeledField(
            c,
            label: 'Phone',
            hint: '+91 98765 43210',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🇮🇳', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_drop_down, color: c.textMuted, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _labeledField(
            c,
            label: 'Email (optional)',
            hint: 'you@email.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _labeledField(
            c,
            label: 'Password',
            hint: 'Minimum 8 characters',
            controller: _passwordController,
            obscure: true,
          ),
          const SizedBox(height: 24),
          SummitLegalFooter(textColor: c.textMuted, linkColor: c.accent),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _loading ? null : _continueSignup,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: Text(_loading ? 'Please wait…' : 'Continue', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 24),
          Center(
            child: RichText(
              text: TextSpan(
                style: SummitText.bodyFor(c).copyWith(color: c.textSecondary),
                children: [
                  const TextSpan(text: 'Already have an account? '),
                  TextSpan(
                    text: 'Log in',
                    style: TextStyle(color: c.accent, fontWeight: FontWeight.w700),
                    recognizer: TapGestureRecognizer()..onTap = () => context.go('/login'),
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
