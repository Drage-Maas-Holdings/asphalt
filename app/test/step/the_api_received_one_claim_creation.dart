import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received one claim creation
Future<void> theApiReceivedOneClaimCreation(WidgetTester tester) async {
  final creations = fakeApi.requests.where(
    (request) => request.method == 'POST' && request.url.path == '/v1/claims',
  );
  expect(creations, hasLength(1));
}
