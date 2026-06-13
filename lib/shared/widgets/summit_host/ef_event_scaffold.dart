import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/summit_responsive.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';

/// Shared scaffold with back button and optional FAB for event-scoped screens.
class EfEventScaffold extends ConsumerWidget {
  const EfEventScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.floatingActionButton,
    this.requireEvent = true,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool requireEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventId = ref.watch(selectedEventIdProvider);

    if (requireEvent && (eventId == null || eventId.isEmpty)) {
      return Scaffold(
        backgroundColor: EfColors.backgroundBase,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Select an event first', style: EfText.headlineSm),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Go to Events')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: EfColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: EfColors.backgroundBase,
        foregroundColor: EfColors.textPrimary,
        elevation: 0,
        title: Text(title, style: EfText.headlineSm),
        actions: actions,
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: SummitResponsiveBody(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.summit.horizontalMargin),
            child: child,
          ),
        ),
      ),
    );
  }
}
