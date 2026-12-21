import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored a driver named {'Sam Dlamini'} with no phone
Future<void> theApiStoredADriverNamedWithNoPhone(
  WidgetTester tester,
  String param1,
) async {
  final people = fakeApi.claims[fakeClaimId]!['people']! as List<Object?>;
  final stored = people.whereType<Map<String, Object?>>().where(
    (person) =>
        person['role'] == 'driver' &&
        person['name'] == param1 &&
        person['phone'] == '',
  );
  expect(stored, hasLength(1));
}
