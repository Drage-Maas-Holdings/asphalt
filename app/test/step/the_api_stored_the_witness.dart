import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored the witness {'Lee Naidoo'}
Future<void> theApiStoredTheWitness(WidgetTester tester, String param1) async {
  final people = fakeApi.claims[fakeClaimId]!['people']! as List<Object?>;
  expect(people, [
    {'role': 'witness', 'name': param1, 'phone': ''},
  ]);
}
