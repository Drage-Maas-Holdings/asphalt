import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Taps through the accident questions to the review, without saving: the claim already
/// exists, so the third answer opens its review.
Future<void> openReviewStep(WidgetTester tester) async {
  await answerWhenAndWhere(tester);
  await tester.tap(find.text(journeyIncident));
  await tester.pumpAndSettle();
  await tapNext(tester);
}

/// Usage: I open the review step
Future<void> iOpenTheReviewStep(WidgetTester tester) => openReviewStep(tester);
