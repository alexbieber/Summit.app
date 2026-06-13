import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../shared/widgets/summit/summit_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), _navigate);
  }

  void _navigate() {
    if (!mounted) return;
    final auth = ref.read(authSessionProvider);
    if (auth.isLoading) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authSessionProvider, (prev, next) {
      if (next.hasValue && !next.isLoading && mounted) {
        _navigate();
      }
    });

    const c = SummitPalette.dark;

    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [c.surfaceElevated, c.background],
                radius: 1.2,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SummitLogo(size: 72, borderRadius: 16),
                const SizedBox(height: 16),
                Text('SUMMIT', style: SummitText.displayFor(c).copyWith(fontSize: 36, letterSpacing: 2)),
                const SizedBox(height: 20),
                Container(width: 48, height: 2, color: c.border),
                const SizedBox(height: 20),
                Text(
                  'CORPORATE EVENTS. SIMPLIFIED.',
                  style: SummitText.labelFor(c).copyWith(letterSpacing: 2, color: c.textMuted),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: c.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
