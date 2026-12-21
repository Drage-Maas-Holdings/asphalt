import 'package:flutter_test/flutter_test.dart';

import 'fake_device.dart';

/// Usage: the phone showed {'asphalt-AS-7K3QXM.pdf'}
Future<void> thePhoneShowed(WidgetTester tester, String param1) async {
  expect(fakeDevice.shownName, param1);
  expect(fakeDevice.shown, isNotEmpty);
}
