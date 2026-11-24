import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the phone is set to light
Future<void> thePhoneIsSetToLight(WidgetTester tester) async {
  tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  // The app starts next, so this stands in for a phone with no claims.
  SharedPreferences.setMockInitialValues({});
  fakeApi = FakeClaimsApi();
  fakeDevice = FakeDevice();
}
