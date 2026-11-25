import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received one claim creation with the description {'Rear-ended at the traffic light'}
Future<void> theApiReceivedOneClaimCreationWithTheDescription(
  WidgetTester tester,
  String description,
) async {
  final creations = fakeApi.requests
      .where(
        (request) =>
            request.method == 'POST' && request.url.path == '/v1/claims',
      )
      .toList();
  expect(creations, hasLength(1));
  final body = jsonDecode(creations.single.body) as Map<String, Object?>;
  expect(body['description'], description);
}
