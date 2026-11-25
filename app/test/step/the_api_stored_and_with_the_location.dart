import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored {'CAS 123/11/2026'}, {'Example Insure'} and {'POL-0042'} with the location {'N1 Bellville off-ramp'}
Future<void> theApiStoredAndWithTheLocation(
  WidgetTester tester,
  String param1,
  String param2,
  String param3,
  String param4,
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
  expect(body['police_case_number'], param1);
  expect(body['insurer_name'], param2);
  expect(body['policy_number'], param3);
  expect(body['location'], param4);
}
