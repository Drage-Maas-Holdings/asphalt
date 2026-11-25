import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: the role question on a phone-sized screen and the keyboard open
Future<void> theRoleQuestionOnAPhonesizedScreenAndTheKeyboardOpen(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(411, 891);
  tester.view.devicePixelRatio = 1.0;
  tester.view.viewInsets = const FakeViewPadding(bottom: 300);
  addTearDown(tester.view.reset);
  await openRoleQuestion(tester);
}
