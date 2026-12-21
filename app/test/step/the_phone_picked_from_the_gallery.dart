import 'package:asphalt/device.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_device.dart';

/// Usage: the phone picked from the gallery
Future<void> thePhonePickedFromTheGallery(WidgetTester tester) async {
  expect(fakeDevice.lastSource, PhotoSource.gallery);
}
