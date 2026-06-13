/// Bundled discover icons (Summit illustrated tiles).
abstract final class DiscoverAssets {
  static const _base = 'assets/discover/icons';

  static String genreIcon(String genre) {
    final key = switch (genre) {
      'All' => 'all',
      'Conference' => 'conference',
      'Summit' => 'summit',
      'Workshop' => 'workshop',
      'Networking' => 'networking',
      'Offsite' => 'offsite',
      'Product Launch' => 'product_launch',
      'Town Hall' => 'town_hall',
      'Training' => 'training',
      _ => 'all',
    };
    return '$_base/$key.png';
  }

  static String quickAction(String key) => '$_base/qa_$key.png';

  static String navIcon(String key, {bool selected = false}) {
    final suffix = selected ? '_filled' : '';
    return '$_base/nav_$key$suffix.png';
  }
}
