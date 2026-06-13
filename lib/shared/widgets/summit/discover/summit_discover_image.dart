import 'package:flutter/material.dart';

/// Loads bundled asset or network URL for discover / poster imagery.
class SummitDiscoverImage extends StatelessWidget {
  const SummitDiscoverImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (source.startsWith('assets/')) {
      child = Image.asset(
        source,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder(context),
      );
    } else {
      child = Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return _placeholder(context);
        },
        errorBuilder: (_, __, ___) => _placeholder(context),
      );
    }

    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF1A1A1A),
      alignment: Alignment.center,
      child: Icon(Icons.image_outlined, color: Colors.white.withValues(alpha: 0.35), size: 28),
    );
  }
}
