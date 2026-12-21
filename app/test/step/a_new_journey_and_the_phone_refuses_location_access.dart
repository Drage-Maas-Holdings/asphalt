import 'package:asphalt/device.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';
import 'fake_device.dart';

/// Usage: a new journey and the phone refuses location access
Future<void> aNewJourneyAndThePhoneRefusesLocationAccess(
  WidgetTester tester,
) async {
  setUpJourney();
  fakeDevice.locationProblem = LocationProblem.refused;
  await pumpJourney(tester);
}
