import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the accident date and time are now
Future<void> theAccidentDateAndTimeAreNow(WidgetTester tester) async {
  final now = DateTime.now();
  // The form takes its default as it opens, which can fall in the previous minute, or the
  // previous day just after midnight.
  final openedAt = now.subtract(const Duration(minutes: 1));
  expect([
    formatClaimDay(openedAt),
    formatClaimDay(now),
  ], contains(_shownText(tester, const Key('date-button'))));
  expect([
    formatClaimClock(openedAt),
    formatClaimClock(now),
  ], contains(_shownText(tester, const Key('time-button'))));
}

String _shownText(WidgetTester tester, Key button) => tester
    .widget<Text>(
      find.descendant(of: find.byKey(button), matching: find.byType(Text)),
    )
    .data!;
