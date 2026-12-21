import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored the vehicle {'CA 123-456'} with make and model {'Toyota Corolla'}
Future<void> theApiStoredTheVehicleWithMakeAndModel(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  final vehicles = fakeApi.claims[fakeClaimId]!['vehicles']! as List<Object?>;
  final stored = vehicles.whereType<Map<String, Object?>>().where(
    (vehicle) =>
        vehicle['registration'] == param1 && vehicle['make_model'] == param2,
  );
  expect(stored, hasLength(1));
}
