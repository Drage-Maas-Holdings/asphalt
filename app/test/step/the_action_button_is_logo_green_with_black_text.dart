import 'package:asphalt/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the action button is logo green with black text
Future<void> theActionButtonIsLogoGreenWithBlackText(
  WidgetTester tester,
) async {
  final button = find.byType(FilledButton);
  expect(button, findsOneWidget);
  final material = tester.widget<Material>(
    find.descendant(of: button, matching: find.byType(Material)).first,
  );
  expect(material.color, asphaltGreen);
  expect(
    DefaultTextStyle.of(tester.element(find.text('Save & continue')))
        .style
        .color,
    Colors.black,
  );
}
