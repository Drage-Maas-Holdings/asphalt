import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asphalt/main.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: a draft claim missing {'the policy number'}
Future<void> aDraftClaimMissing(WidgetTester tester, String param1) async {
  final claim = claimJson(missing: [param1]);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  SharedPreferences.setMockInitialValues({'claim_id': claim['id']! as String});
  await tester.pumpWidget(App(api: fakeApi.client, device: fakeDevice));
  await tester.pumpAndSettle();
}
