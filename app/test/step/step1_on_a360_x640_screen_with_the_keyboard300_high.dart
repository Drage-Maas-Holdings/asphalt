import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: step 1 on a 360 x 640 screen with the keyboard 300 high
Future<void> step1OnA360X640ScreenWithTheKeyboard300High(
  WidgetTester tester,
) async {
  setUpJourney();
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  tester.view.viewInsets = const FakeViewPadding(bottom: 300);
  addTearDown(tester.view.reset);
  await pumpJourney(tester);
}
