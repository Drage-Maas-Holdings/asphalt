import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the API cannot be reached
Future<void> theApiCannotBeReached(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  fakeApi = FakeClaimsApi(reachable: false);
  fakeDevice = FakeDevice();
}
