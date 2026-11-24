import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: I see that text
Future<void> iSeeThatText(WidgetTester tester) async {
  expect(find.text(fakeApi.photoRefusal!), findsOneWidget);
}
