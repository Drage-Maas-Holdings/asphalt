import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'home.dart';

/// Usage: the app remembers a draft claim {'AS-7K3QXM'}
Future<void> theAppRemembersADraftClaim(
  WidgetTester tester,
  String param1,
) async {
  freshHome(claims: [claimJson(reference: param1)]);
}
