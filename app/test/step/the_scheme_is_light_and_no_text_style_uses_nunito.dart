import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the scheme is light and no text style uses Nunito
Future<void> theSchemeIsLightAndNoTextStyleUsesNunito(
  WidgetTester tester,
) async {
  final theme = Theme.of(tester.element(find.byType(Scaffold).first));
  expect(theme.brightness, Brightness.light);
  final text = theme.textTheme;
  final styles = [
    text.displayLarge,
    text.displayMedium,
    text.displaySmall,
    text.headlineLarge,
    text.headlineMedium,
    text.headlineSmall,
    text.titleLarge,
    text.titleMedium,
    text.titleSmall,
    text.bodyLarge,
    text.bodyMedium,
    text.bodySmall,
    text.labelLarge,
    text.labelMedium,
    text.labelSmall,
  ];
  for (final style in styles) {
    expect(style?.fontFamily, isNot('Nunito'));
  }
}
