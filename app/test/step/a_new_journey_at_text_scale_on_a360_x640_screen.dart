import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: a new journey at text scale 1.0 on a 360 x 640 screen
Future<void> aNewJourneyAtTextScaleOnA360X640Screen(
  WidgetTester tester,
  double scale,
) async {
  setUpJourney();
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpJourney(tester);
}
