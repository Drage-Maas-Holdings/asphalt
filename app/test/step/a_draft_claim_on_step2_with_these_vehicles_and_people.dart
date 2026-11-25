import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a draft claim on step 2 with these vehicles and people
Future<void> aDraftClaimOnStep2WithTheseVehiclesAndPeople(
  WidgetTester tester,
) async {
  final claim = claimJson(
    missing: const [],
    vehicles: const [
      {'registration': 'CA 123-456', 'make_model': 'Toyota Corolla'},
      {'registration': 'GP 987-654', 'make_model': 'VW Polo'},
    ],
    people: const [
      {'role': 'driver', 'name': 'Sam Dlamini', 'phone': ''},
      {'role': 'passenger', 'name': 'Thandi Mokoena', 'phone': ''},
      {'role': 'witness', 'name': 'Lee Naidoo', 'phone': ''},
    ],
  );
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
  for (var step = 5; step > 2; step--) {
    await tapBack(tester);
  }
}
