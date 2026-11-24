import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a sent claim named {'AS-7K3QXM'}
Future<void> aSentClaimNamed(WidgetTester tester, String param1) async {
  final claim = completeClaim(status: 'submitted', reference: param1);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
}
