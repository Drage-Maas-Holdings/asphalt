import 'package:latlong2/latlong.dart';

import 'device.dart';

/// The message shown when the driver has refused the app location access.
const locationRefusedMessage =
    'Location access is off for Asphalt. Type the location instead.';

/// The message shown when location is switched off on the phone.
const locationOffMessage =
    'Location is off on this phone. Type the location instead.';

/// The place [point] names, as the driver reads it: the geocoder's address, or the
/// coordinates when it finds none or the lookup fails.
Future<String> placeText(Device device, LatLng point) async {
  String? address;
  try {
    address = await device.addressAt(point);
  } catch (_) {
    address = null;
  }
  if (address != null && address.trim().isNotEmpty) return address;
  return '${point.latitude.toStringAsFixed(4)}, '
      '${point.longitude.toStringAsFixed(4)}';
}
