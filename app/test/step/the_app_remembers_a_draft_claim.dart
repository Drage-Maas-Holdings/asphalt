import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the app remembers a draft claim {'AS-7K3QXM'}
Future<void> theAppRemembersADraftClaim(
  WidgetTester tester,
  String param1,
) async {
  final claim = claimJson(reference: param1);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  SharedPreferences.setMockInitialValues({'claim_id': claim['id']! as String});
}
