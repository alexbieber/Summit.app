import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../shared/widgets/summit/summit_auth_widgets.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key, required this.phone, required this.flow});

  final String phone;
  final String flow;

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = ref.read(authRepositoryProvider);
      if (widget.flow == 'signup') {
        await auth.verifySignupOtp(phone: widget.phone, otp: _otp);
      } else {
        await auth.verifySigninOtp(phone: widget.phone, otp: _otp);
      }
      ref.invalidate(authSessionProvider);
      ref.invalidate(eventsFeedProvider);
      ref.invalidate(discoverEventsProvider);
      ref.invalidate(myBookingsProvider);
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _error = null);
    try {
      final auth = ref.read(authRepositoryProvider);
      if (widget.flow == 'signup') {
        await auth.signupPhone(
          name: 'User',
          phone: widget.phone,
          password: 'TempPass123!',
        );
      } else {
        await auth.sendSigninOtp(widget.phone);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sent again')),
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final masked = normalizePhone(widget.phone);

    return SummitAuthScaffold(
      title: "Verify it's you",
      subtitle: 'Code sent to $masked',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (i) => _otpBox(i, c)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: SummitText.captionFor(c).copyWith(color: const Color(0xFFF87171))),
          ],
          const SizedBox(height: 16),
          TextButton(
            onPressed: _loading ? null : _resend,
            child: Text('Resend code', style: TextStyle(color: c.accent)),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _loading ? null : _verify,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: _loading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Verify', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _otpBox(int index, SummitPalette c) {
    return SizedBox(
      width: 48,
      height: 56,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: SummitText.titleFor(c).copyWith(fontSize: 20),
        decoration: summitAuthInputDecoration(c, hint: '·').copyWith(
          contentPadding: EdgeInsets.zero,
          counterText: '',
        ),
        onChanged: (v) {
          if (v.isNotEmpty && index < 5) _focusNodes[index + 1].requestFocus();
          if (v.isEmpty && index > 0) _focusNodes[index - 1].requestFocus();
          if (_otp.length == 6) _verify();
        },
      ),
    );
  }
}
