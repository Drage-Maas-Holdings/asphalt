import 'package:asphalt/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the filled part of the progress bar is logo green
Future<void> theFilledPartOfTheProgressBarIsLogoGreen(
  WidgetTester tester,
) async {
  final segments = tester
      .widgetList<Container>(
        find.descendant(
          of: find.byKey(const Key('step-progress')),
          matching: find.byType(Container),
        ),
      )
      .toList();
  expect(segments, hasLength(5));
  expect((segments.first.decoration! as BoxDecoration).color, asphaltGreen);
}
