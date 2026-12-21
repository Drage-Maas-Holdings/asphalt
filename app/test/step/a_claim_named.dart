import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a {'ready'} claim named {'AS-7K3QXM'}
Future<void> aClaimNamed(
  WidgetTester tester,
  String status,
  String reference,
) async {
  final claim = completeClaim(status: status, reference: reference);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
}
