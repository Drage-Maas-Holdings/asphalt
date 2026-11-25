import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the app shows the dark Material 3 scheme
Future<void> theAppShowsTheDarkMaterial3Scheme(WidgetTester tester) async {
  final theme = Theme.of(tester.element(find.byType(Scaffold).first));
  expect(theme.useMaterial3, isTrue);
  expect(theme.brightness, Brightness.dark);
  expect(theme.colorScheme.brightness, Brightness.dark);
}
