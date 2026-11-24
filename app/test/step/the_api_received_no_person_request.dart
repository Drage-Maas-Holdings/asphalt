import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received no person request
Future<void> theApiReceivedNoPersonRequest(WidgetTester tester) async {
  final people = fakeApi.requests.where(
    (request) =>
        request.method == 'POST' && request.url.path.endsWith('/people'),
  );
  expect(people, isEmpty);
}
