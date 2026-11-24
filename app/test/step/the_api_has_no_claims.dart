import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

/// Usage: the API has no claims
Future<void> theApiHasNoClaims(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  fakeApi = FakeClaimsApi();
}
