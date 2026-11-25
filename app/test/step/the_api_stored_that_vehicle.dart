import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored that vehicle
Future<void> theApiStoredThatVehicle(WidgetTester tester) async {
  final vehicles = fakeApi.claims[fakeClaimId]!['vehicles']! as List<Object?>;
  expect(vehicles, [
    {'registration': 'CA 123-456', 'make_model': 'Toyota Corolla'},
  ]);
}
