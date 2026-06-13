import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/env.dart';
import 'core/location/location_bootstrap.dart';
import 'core/router.dart';
import 'core/theme/summit_theme.dart';
import 'core/theme/theme_mode_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Env.load();
  runApp(const ProviderScope(child: SummitApp()));
}

class SummitApp extends ConsumerWidget {
  const SummitApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'Summit',
      debugShowCheckedModeBanner: false,
      theme: SummitTheme.light,
      darkTheme: SummitTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final scale = mq.textScaler.scale(1.0).clamp(0.9, 1.15);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(scale)),
          child: LocationBootstrap(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

