import 'package:flutter/material.dart';

import '../../../core/maps/summit_map_categories.dart';
import '../../../core/theme/summit_palette.dart';

/// Summit map marker — category color, optional price, selection pulse.
class SummitEventMapPin extends StatelessWidget {
  const SummitEventMapPin({
    super.key,
    required this.selected,
    this.category,
    this.priceLabel,
    this.onTap,
  });

  final bool selected;
  final String? category;
  final String? priceLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final pinColor = SummitMapCategories.colorFor(category);
    final icon = SummitMapCategories.iconFor(category);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: EdgeInsets.symmetric(horizontal: priceLabel != null ? 10 : 8, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? pinColor : c.surfaceElevated,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: selected ? 2.5 : 2),
                boxShadow: [
                  BoxShadow(
                    color: pinColor.withValues(alpha: selected ? 0.45 : 0.2),
                    blurRadius: selected ? 16 : 10,
                    offset: const Offset(0, 4),
                  ),
                  const BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: selected ? Colors.white : pinColor),
                  if (priceLabel != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      priceLabel!,
                      style: TextStyle(
                        color: selected ? Colors.white : c.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            CustomPaint(
              size: const Size(14, 8),
              painter: _PinPointerPainter(
                fill: selected ? pinColor : c.surfaceElevated,
                stroke: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinPointerPainter extends CustomPainter {
  _PinPointerPainter({required this.fill, required this.stroke});

  final Color fill;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _PinPointerPainter old) =>
      old.fill != fill || old.stroke != stroke;
}

/// Blue pulsing dot for the user's location.
class SummitUserLocationMarker extends StatefulWidget {
  const SummitUserLocationMarker({super.key});

  @override
  State<SummitUserLocationMarker> createState() => _SummitUserLocationMarkerState();
}

class _SummitUserLocationMarkerState extends State<SummitUserLocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = _pulse.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 36 + t * 18,
              height: 36 + t * 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3B82F6).withValues(alpha: 0.18 * (1 - t)),
              ),
            ),
            child!,
          ],
        );
      },
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF3B82F6),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
        ),
      ),
    );
  }
}
