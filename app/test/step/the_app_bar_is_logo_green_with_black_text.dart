import 'package:asphalt/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the app bar is logo green with black text
Future<void> theAppBarIsLogoGreenWithBlackText(WidgetTester tester) async {
  final appBar = tester.widget<AppBar>(find.byType(AppBar));
  expect(appBar.backgroundColor, asphaltGreen);
  expect(
    DefaultTextStyle.of(tester.element(find.text('Asphalt'))).style.color,
    Colors.black,
  );
  expect(
    IconTheme.of(tester.element(find.byIcon(Icons.add))).color,
    Colors.black,
  );
}
