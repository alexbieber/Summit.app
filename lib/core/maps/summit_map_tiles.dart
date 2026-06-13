import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Open-source map tiles for Summit (CARTO basemaps · OpenStreetMap data).
///
/// Discovery map uses a two-layer stack (terrain + labels) for a crisp,
/// app-store-quality look without proprietary SDKs.
abstract final class SummitMapTiles {
  static const _subdomains = ['a', 'b', 'c', 'd'];
  static const _package = 'com.summit.events';

  /// Carto Voyager without labels — clean base.
  static const voyagerBase =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager_nolabels/{z}/{x}/{y}{r}.png';

  /// Carto Voyager labels only — overlays on [voyagerBase].
  static const voyagerLabels =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager_only_labels/{z}/{x}/{y}{r}.png';

  static const voyager =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';

  static const darkMatter =
      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';

  static const darkMatterBase =
      'https://{s}.basemaps.cartocdn.com/dark_nolabels/{z}/{x}/{y}{r}.png';

  static const darkMatterLabels =
      'https://{s}.basemaps.cartocdn.com/dark_only_labels/{z}/{x}/{y}{r}.png';

  static const positron =
      'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';

  static TileLayer _tileLayer(
    BuildContext context, {
    required String urlTemplate,
  }) {
    return TileLayer(
      urlTemplate: urlTemplate,
      subdomains: _subdomains,
      userAgentPackageName: _package,
      retinaMode: RetinaMode.isHighDensity(context),
      maxZoom: 20,
      minZoom: 3,
    );
  }

  /// Full discovery stack (base + label overlay).
  static List<TileLayer> discoveryLayers(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (dark) {
      return [
        _tileLayer(context, urlTemplate: darkMatterBase),
        _tileLayer(context, urlTemplate: darkMatterLabels),
      ];
    }
    return [
      _tileLayer(context, urlTemplate: voyagerBase),
      _tileLayer(context, urlTemplate: voyagerLabels),
    ];
  }

  /// Single-layer map for small previews / pickers.
  static TileLayer previewLayer(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _tileLayer(
      context,
      urlTemplate: dark ? darkMatter : positron,
    );
  }

  /// Legacy single layer helper.
  static TileLayer layer(BuildContext context, {bool minimal = false}) {
    if (minimal) return previewLayer(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _tileLayer(context, urlTemplate: dark ? darkMatter : voyager);
  }

  static List<Widget> attribution(BuildContext context, {bool compact = false}) {
    return [
      RichAttributionWidget(
        alignment: compact ? AttributionAlignment.bottomRight : AttributionAlignment.bottomLeft,
        attributions: const [
          TextSourceAttribution('© OpenStreetMap contributors'),
          TextSourceAttribution('© CARTO'),
        ],
      ),
    ];
  }
}
