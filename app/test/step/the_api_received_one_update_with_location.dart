import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API received one update with location {'M1 North, Grayston exit'}
Future<void> theApiReceivedOneUpdateWithLocation(
  WidgetTester tester,
  String location,
) async {
  final updates = fakeApi.requests
      .where(
        (request) =>
            request.method == 'PUT' &&
            request.url.path.startsWith('/v1/claims/'),
      )
      .toList();
  expect(updates, hasLength(1));
  final body = jsonDecode(updates.single.body) as Map<String, Object?>;
  expect(body['location'], location);
}
