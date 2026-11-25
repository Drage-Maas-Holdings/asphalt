import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored a driver with that name and no phone, and I see {'Anyone else?'}
Future<void> theApiStoredADriverWithThatNameAndNoPhoneAndISee(
  WidgetTester tester,
  String param1,
) async {
  final people = fakeApi.claims[fakeClaimId]!['people']! as List<Object?>;
  expect(people, [
    {'role': 'driver', 'name': 'Sam Dlamini', 'phone': ''},
  ]);
  expect(find.text(param1), findsOneWidget);
}
