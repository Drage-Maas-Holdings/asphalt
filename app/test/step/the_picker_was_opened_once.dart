import 'package:flutter_test/flutter_test.dart';

import 'fake_device.dart';

/// Usage: the picker was opened once
Future<void> thePickerWasOpenedOnce(WidgetTester tester) async {
  expect(fakeDevice.pickCount, 1);
}
