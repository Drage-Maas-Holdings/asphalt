import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received no delete
Future<void> theApiReceivedNoDelete(WidgetTester tester) async {
  expect(
    fakeApi.requests.where((request) => request.method == 'DELETE'),
    isEmpty,
  );
}
