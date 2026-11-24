import 'package:flutter_test/flutter_test.dart';

import 'fake_device.dart';

/// Usage: the phone shared {'asphalt-AS-7K3QXM.pdf'}
Future<void> thePhoneShared(WidgetTester tester, String param1) async {
  expect(fakeDevice.sharedName, param1);
  final shared = fakeDevice.shared;
  expect(shared, isNotNull);
  expect(shared!.sublist(0, 4), [0x25, 0x50, 0x44, 0x46]);
}
