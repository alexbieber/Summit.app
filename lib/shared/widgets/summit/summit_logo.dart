import 'package:flutter/material.dart';

/// Summit brand mark (same asset as the app launcher icon).
class SummitLogo extends StatelessWidget {
  const SummitLogo({
    super.key,
    this.size = 40,
    this.borderRadius = 10,
  });

  final double size;
  final double borderRadius;

  static const _asset = 'assets/icons/app_icon.png';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        _asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFFE23744),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(Icons.auto_awesome, color: Colors.white, size: size * 0.55),
        ),
      ),
    );
  }
}
