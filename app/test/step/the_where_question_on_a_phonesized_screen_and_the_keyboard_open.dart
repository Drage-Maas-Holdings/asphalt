import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: the where question on a phone-sized screen and the keyboard open
Future<void> theWhereQuestionOnAPhonesizedScreenAndTheKeyboardOpen(
  WidgetTester tester,
) async {
  setUpJourney();
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  tester.view.viewInsets = const FakeViewPadding(bottom: 300);
  addTearDown(tester.view.reset);
  await pumpJourney(tester);
  await tapNext(tester);
}
