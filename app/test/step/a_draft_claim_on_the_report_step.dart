import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asphalt/main.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: a draft claim on the report step
Future<void> aDraftClaimOnTheReportStep(WidgetTester tester) async {
  final claim = claimJson();
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  SharedPreferences.setMockInitialValues({'claim_id': claim['id']! as String});
  await tester.pumpWidget(App(api: fakeApi.client, device: fakeDevice));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
}
