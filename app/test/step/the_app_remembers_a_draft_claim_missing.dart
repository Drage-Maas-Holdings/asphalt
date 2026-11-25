import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'home.dart';

/// Usage: the app remembers a draft claim missing {"the insurer's name"}
Future<void> theAppRemembersADraftClaimMissing(
  WidgetTester tester,
  String param1,
) async {
  freshHome(
    claims: [
      claimJson(missing: [param1]),
    ],
  );
}
