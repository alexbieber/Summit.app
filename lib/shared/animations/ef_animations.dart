import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/summit_host_tokens.dart';

extension EfEntrance on Widget {
  Widget efFadeSlide({
    int index = 0,
    Duration delay = const Duration(milliseconds: 50),
    double dy = 16,
  }) {
    return animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeOutCubic)
        .slideY(
          begin: dy / 400,
          end: 0,
          duration: 450.ms,
          curve: Curves.easeOutCubic,
          delay: (index * delay.inMilliseconds).ms,
        );
  }
}

class EfStaggered extends StatelessWidget {
  const EfStaggered({
    super.key,
    required this.children,
    this.delay = const Duration(milliseconds: 60),
  });

  final List<Widget> children;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i++)
          children[i].efFadeSlide(index: i, delay: delay),
      ],
    );
  }
}

BoxDecoration get efGoldFabDecoration => BoxDecoration(
      color: EfColors.champagneGold,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: EfColors.accentElectric.withValues(alpha: 0.35),
          blurRadius: 24,
        ),
      ],
    );
