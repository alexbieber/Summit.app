import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';

/// Runs [action] when signed in; otherwise opens login.
void withLogin(BuildContext context, WidgetRef ref, VoidCallback action) {
  final session = ref.read(authSessionProvider);
  if (session.valueOrNull != null) {
    action();
    return;
  }
  context.push('/login');
}
