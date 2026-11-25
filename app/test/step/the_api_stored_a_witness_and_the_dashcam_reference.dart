import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored a witness {'Lee Naidoo'} and the dashcam reference {'SD card in the glovebox'}
Future<void> theApiStoredAWitnessAndTheDashcamReference(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  final claim = fakeApi.claims[fakeClaimId]!;
  final people = claim['people']! as List<Object?>;
  final witnesses = people.whereType<Map<String, Object?>>().where(
    (person) => person['role'] == 'witness' && person['name'] == param1,
  );
  expect(witnesses, hasLength(1));
  final dashcamRefs = claim['dashcam_refs']! as List<Object?>;
  final stored = dashcamRefs.whereType<Map<String, Object?>>().where(
    (ref) => ref['description'] == param2,
  );
  expect(stored, hasLength(1));
}
