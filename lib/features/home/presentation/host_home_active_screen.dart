import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Legacy route — redirects to unified home.
class HostHomeActiveScreen extends StatelessWidget {
  const HostHomeActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go('/home');
    });
    return const Scaffold(
      backgroundColor: Color(0xFF0F0F0F),
      body: Center(child: CircularProgressIndicator(color: Color(0xFF5E6DF2))),
    );
  }
}
