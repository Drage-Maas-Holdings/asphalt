import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received no request
Future<void> theApiReceivedNoRequest(WidgetTester tester) async {
  expect(fakeApi.requests, isEmpty);
}
