import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Taps through the accident questions and skips the vehicles and people to the review,
/// without saving: the claim already exists.
Future<void> openReviewStep(WidgetTester tester) async {
  await answerWhenAndWhere(tester);
  await tester.tap(find.text(journeyIncident));
  await tester.pumpAndSettle();
  await tapNext(tester);
  await tester.tap(find.text('Skip'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('No, continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Skip'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('No, continue'));
  await tester.pumpAndSettle();
}

/// Usage: I open the review step
Future<void> iOpenTheReviewStep(WidgetTester tester) => openReviewStep(tester);
