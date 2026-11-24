import 'package:flutter_test/flutter_test.dart';
import 'package:asphalt/main.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the app starts
Future<void> theAppStarts(WidgetTester tester) async {
  await tester.pumpWidget(App(api: fakeApi.client, device: FakeDevice()));
  await tester.pumpAndSettle();
}
