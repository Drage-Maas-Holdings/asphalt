import 'package:asphalt/location.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'step/fake_device.dart';

/// The phone's geocoder when it fails, as Android's does with no network.
class _FailingLookup extends FakeDevice {
  @override
  Future<String?> addressAt(LatLng point) async =>
      throw Exception('no geocoder');
}

void main() {
  test('placeText gives the coordinates when no address is found', () async {
    final device = FakeDevice()..address = null;
    expect(
      await placeText(device, const LatLng(-26.145, 28.041)),
      '-26.1450, 28.0410',
    );
  });

  test('placeText gives the coordinates when the lookup fails', () async {
    expect(
      await placeText(_FailingLookup(), const LatLng(-26.145, 28.041)),
      '-26.1450, 28.0410',
    );
  });
}
