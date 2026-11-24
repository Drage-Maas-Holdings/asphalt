import 'package:flutter_test/flutter_test.dart';

/// Taps Next from the claim's first step until the review step is showing.
Future<void> openReviewStep(WidgetTester tester) async {
  for (var step = 0; step < 3; step++) {
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }
}

/// Usage: I open the review step
Future<void> iOpenTheReviewStep(WidgetTester tester) => openReviewStep(tester);
