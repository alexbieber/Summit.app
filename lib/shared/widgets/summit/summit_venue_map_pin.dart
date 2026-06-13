import 'package:flutter/material.dart';

import '../../../core/maps/summit_map_categories.dart';
import '../../../core/theme/summit_palette.dart';

/// Summit venue pin — building marker + program count badge.
class SummitVenueMapPin extends StatelessWidget {
  const SummitVenueMapPin({
    super.key,
    required this.selected,
    required this.programCount,
    this.category,
    this.venueName,
    this.onTap,
  });

  final bool selected;
  final int programCount;
  final String? category;
  final String? venueName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final pinColor = SummitMapCategories.colorFor(category);
    final icon = Icons.business_rounded;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: selected ? 1.1 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: selected ? 52 : 46,
                  height: selected ? 52 : 46,
                  decoration: BoxDecoration(
                    color: selected ? pinColor : c.surfaceElevated,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: selected ? 2.5 : 2),
                    boxShadow: [
                      BoxShadow(
                        color: pinColor.withValues(alpha: selected ? 0.45 : 0.25),
                        blurRadius: selected ? 14 : 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: selected ? 26 : 22, color: selected ? Colors.white : pinColor),
                ),
                if (programCount > 1)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '$programCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (selected && venueName != null && venueName!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                constraints: const BoxConstraints(maxWidth: 120),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.border),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                ),
                child: Text(
                  venueName!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ],
            CustomPaint(
              size: const Size(12, 7),
              painter: _PointerPainter(fill: selected ? pinColor : c.surfaceElevated),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  _PointerPainter({required this.fill});

  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(covariant _PointerPainter old) => old.fill != fill;
}
