import 'package:flutter/material.dart';

/// Screen-size helpers for Summit layouts (phones, large phones, tablets).
class SummitLayout {
  SummitLayout(this.context);

  final BuildContext context;

  Size get size => MediaQuery.sizeOf(context);
  EdgeInsets get viewPadding => MediaQuery.paddingOf(context);
  double get width => size.width;
  double get height => size.height;
  double get textScale => MediaQuery.textScalerOf(context).scale(1);

  bool get isCompact => width < 360;
  bool get isTablet => width >= 600;
  bool get isLandscape => width > height;

  /// Max width for main column content on tablets.
  double get maxContentWidth {
    if (isTablet) return 720;
    if (width > 500) return 480;
    return width;
  }

  double get horizontalMargin {
    if (isTablet) return 32;
    if (isCompact) return 16;
    return 20;
  }

  EdgeInsets get screenPadding => EdgeInsets.symmetric(horizontal: horizontalMargin);

  /// Horizontal event carousel card width.
  double get carouselCardWidth {
    final fraction = isTablet ? 0.42 : (isCompact ? 0.82 : 0.78);
    final w = width * fraction;
    return w.clamp(220.0, isTablet ? 400.0 : 300.0);
  }

  /// Total height for horizontal carousel row — must match [SummitEventCard] layout.
  double get carouselHeight {
    // Import would cycle; keep formula aligned with SummitEventCard.heightForWidth (2:3 poster).
    final posterH = (carouselCardWidth / (2 / 3)).clamp(140.0, 220.0);
    final h = posterH + 108 + 2;
    return (h + 8).clamp(280.0, 360.0);
  }

  int get quickAccessColumns {
    if (isTablet) return 4;
    if (width < 340) return 2;
    return 3;
  }

  double responsiveFontSize(double designSize, {double minScale = 0.88, double maxScale = 1.12}) {
    final scale = (width / 390) * (1 / textScale.clamp(0.9, 1.15));
    return (designSize * scale.clamp(minScale, maxScale));
  }

  double sheetHeight({double fraction = 0.88}) {
    final available = height - viewPadding.top - viewPadding.bottom;
    return (available * fraction).clamp(280.0, available);
  }

  /// QR / scanner viewfinder square size.
  double get scannerFrameSize {
    final side = width * (isLandscape ? 0.45 : 0.68);
    return side.clamp(200.0, 320.0);
  }

  double get eventHeroHeight {
    return (width * 0.52).clamp(220.0, isTablet ? 420.0 : 360.0);
  }
}

extension SummitLayoutContext on BuildContext {
  SummitLayout get summit => SummitLayout(this);
}

/// Centers and caps content width on large screens.
class SummitResponsiveBody extends StatelessWidget {
  const SummitResponsiveBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layout = context.summit;
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: layout.maxContentWidth),
          child: child,
        ),
      ),
    );
  }
}
