import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API is back
Future<void> theApiIsBack(WidgetTester tester) async {
  fakeApi.reachable = true;
}
