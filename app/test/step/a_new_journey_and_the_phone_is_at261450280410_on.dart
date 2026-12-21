import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'journey.dart';
import 'fake_device.dart';

/// Usage: a new journey and the phone is at -26.1450, 28.0410 on {'Jan Smuts Avenue, Rosebank'}
Future<void> aNewJourneyAndThePhoneIsAt261450280410On(
  WidgetTester tester,
  String address,
) async {
  setUpJourney();
  fakeDevice.position = const LatLng(-26.1450, 28.0410);
  fakeDevice.address = address;
  await pumpJourney(tester);
}
