import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API no longer has the remembered claim
Future<void> theApiNoLongerHasTheRememberedClaim(WidgetTester tester) async {
  fakeApi.claims.clear();
}
