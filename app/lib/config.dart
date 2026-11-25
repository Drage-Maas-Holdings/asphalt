import 'package:latlong2/latlong.dart';

/// The API's address. `make run` and `make apk` pass the project's dev-https address with
/// --dart-define, and a release build passes the production one.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://runner.tail9f6fa3.ts.net:8115',
);

/// The map's tiles, from OpenStreetMap's tile servers.
const mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// The identifying user agent every tile request sends, as the OpenStreetMap tile policy
/// asks. It is the app's applicationId.
const mapUserAgent = 'com.dragemaas.asphalt';

/// Where the map opens when the phone cannot say where it is: Johannesburg's centre.
const mapDefaultCenter = LatLng(-26.2041, 28.0473);
