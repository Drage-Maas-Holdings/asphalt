import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asphalt/main.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: a complete draft claim
Future<void> aCompleteDraftClaim(WidgetTester tester) async {
  final claim = completeClaim();
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  SharedPreferences.setMockInitialValues({'claim_id': claim['id']! as String});
  await tester.pumpWidget(App(api: fakeApi.client, device: fakeDevice));
  await tester.pumpAndSettle();
}
