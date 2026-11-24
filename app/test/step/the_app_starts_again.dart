import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:asphalt/main.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the app starts again
Future<void> theAppStartsAgain(WidgetTester tester) async {
  // A new key makes the whole app a fresh widget tree, as a cold start does.
  await tester.pumpWidget(
    App(key: UniqueKey(), api: fakeApi.client, device: fakeDevice),
  );
  await tester.pumpAndSettle();
}
