import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart';

Future<bool> openDirections(LatLng point, {String? label}) async {
  final q = label != null && label.isNotEmpty
      ? Uri.encodeComponent(label)
      : '${point.latitude},${point.longitude}';
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$q',
  );
  if (await canLaunchUrl(uri)) {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  return false;
}
