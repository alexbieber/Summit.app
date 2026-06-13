import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../legal/presentation/legal_document_screen.dart';
import '../../../shared/widgets/summit/summit_logo.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _startDemo(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).signInDemo();
      ref.invalidate(authSessionProvider);
      ref.invalidate(discoverEventsProvider);
      ref.invalidate(eventsMapMarkersProvider);
      ref.invalidate(myBookingsProvider);
      if (context.mounted) context.go('/home');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not start demo session')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = context.summit;
    return Scaffold(
      backgroundColor: Colors.black, // Beneath the image
      body: Stack(
        children: [
          // 1. Branded gradient background (no network dependency for review)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A0A0C),
                    Color(0xFF2D1518),
                    Color(0xFF0F0F0F),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 800.ms),
          ),

          // 2. Dark Overlay Gradients for text/logo legibility
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.4),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ),

          // 3. Top Logo (Animated dropping in)
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SummitLogo(size: 36, borderRadius: 8),
                    const SizedBox(width: 10),
                    const Text(
                      'SUMMIT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.2, duration: 600.ms, curve: Curves.easeOut),
              ),
            ),
          ),

          // 4. Bottom White Modal Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: layout.sheetHeight(fraction: 0.55)),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFFAF9F6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        layout.horizontalMargin + 12,
                        16,
                        layout.horizontalMargin + 12,
                        32,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      // Drag Handle Pillar
                      Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Title
                      Text(
                        'Summit for Business',
                        style: TextStyle(
                          fontFamily: 'Times New Roman',
                          fontSize: layout.responsiveFontSize(32),
                          color: Color(0xFF0F172A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      
                      // Subtitle
                      const Text(
                        'Discover conferences, register delegates,\nand manage corporate programs on Summit.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF8B8B8B),
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),
                      
                      // Primary Button -> Create Account
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SummitPalette.dark.accent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          onPressed: () => context.push('/signup'),
                          child: const Text(
                            'Create an Account',
                            style: TextStyle(
                              fontSize: 16, 
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Secondary Button -> Log In
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: SummitPalette.dark.accent,
                            side: BorderSide(
                              color: SummitPalette.dark.accent,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          onPressed: () => context.push('/login'),
                          child: const Text(
                            'Log In',
                            style: TextStyle(
                              fontSize: 16, 
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: TextButton(
                          onPressed: () => _startDemo(context, ref),
                          child: const Text(
                            'Try Demo — no account needed',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SummitLegalFooter(
                        textColor: const Color(0xFF8B8B8B),
                        linkColor: SummitPalette.dark.accent,
                        prefix: 'By using Summit you agree to our ',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Conferences. Offsites. Town halls.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFADADAD),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                        ],
                      ).animate().fadeIn(delay: 300.ms, duration: 600.ms).slideY(begin: 0.1, curve: Curves.easeOut),
                    ),
                  ),
                ),
              ),
            ).animate().slideY(begin: 1.0, duration: 600.ms, curve: Curves.easeOutExpo),
          ),
        ],
      ),
    );
  }
}
