import 'package:flutter_test/flutter_test.dart';

/// Walks a saved draft claim from wherever it opens to the review, without saving anything:
/// Skip on each empty question and "No, continue" after each item. The claim exists already,
/// and the review has neither button, so the walk ends there.
Future<void> openReviewStep(WidgetTester tester) async {
  while (true) {
    final skip = find.text('Skip');
    final no = find.text('No, continue');
    if (skip.evaluate().isNotEmpty) {
      await tester.tap(skip);
    } else if (no.evaluate().isNotEmpty) {
      await tester.tap(no);
    } else {
      return;
    }
    await tester.pumpAndSettle();
  }
}

/// Usage: I open the review step
Future<void> iOpenTheReviewStep(WidgetTester tester) => openReviewStep(tester);
