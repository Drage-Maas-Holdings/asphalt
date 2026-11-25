import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'home.dart';

/// Usage: the app remembers {'AS-BBBBBB'} with an accident on {'20 November 2026'}
Future<void> theAppRemembersWithAnAccidentOn(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  if (!buildingRememberedList) freshHome();
  buildingRememberedList = true;
  final claim = claimJson(
    id: _idFor(param1),
    reference: param1,
    occurredAt: _dateOf(param2).toIso8601String(),
  );
  fakeApi.claims[claim['id']! as String] = claim;
  await rememberId(claim['id']! as String);
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The accident date a scenario names, such as "20 November 2026".
DateTime _dateOf(String text) {
  final parts = text.split(' ');
  return DateTime.utc(
    int.parse(parts[2]),
    _months.indexOf(parts[1]) + 1,
    int.parse(parts[0]),
    8,
    15,
  );
}

/// A 32-character id built from a reference, so one scenario can remember several claims.
String _idFor(String reference) =>
    reference.replaceAll('-', '').toLowerCase().padLeft(32, '0');
