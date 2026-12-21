import 'package:flutter_test/flutter_test.dart';

import 'fake_device.dart';

/// Usage: the phone was asked for the address of a point east of -26.1450, 28.0410
Future<void> thePhoneWasAskedForTheAddressOfAPointEastOf261450280410(
  WidgetTester tester,
) async {
  expect(fakeDevice.askedPoints, isNotEmpty);
  final point = fakeDevice.askedPoints.last;
  expect(point.latitude, closeTo(-26.1450, 0.01));
  expect(point.longitude, greaterThan(28.0410));
}
