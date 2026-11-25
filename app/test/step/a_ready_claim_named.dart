import 'package:flutter_test/flutter_test.dart';

import 'a_claim_named.dart';

/// Usage: a ready claim named {'AS-7K3QXM'}
Future<void> aReadyClaimNamed(WidgetTester tester, String reference) =>
    aClaimNamed(tester, 'ready', reference);
