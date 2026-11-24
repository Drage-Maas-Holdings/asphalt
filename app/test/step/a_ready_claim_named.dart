import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asphalt/main.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'i_open_the_review_step.dart';

/// Usage: a ready claim named {'AS-7K3QXM'}
Future<void> aReadyClaimNamed(WidgetTester tester, String param1) async {
  final claim = completeClaim(status: 'ready', reference: param1);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  SharedPreferences.setMockInitialValues({'claim_id': claim['id']! as String});
  await tester.pumpWidget(App(api: fakeApi.client, device: fakeDevice));
  await tester.pumpAndSettle();
  await openReviewStep(tester);
}
