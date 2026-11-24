import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I start a claim at {'N1 Bellville off-ramp'} as a {'Hit and run'}
Future<void> iStartAClaimAtAsA(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  await tester.enterText(find.byKey(const Key('location-field')), param1);
  await tester.tap(find.text(param2));
  await tester.pumpAndSettle();
  final start = find.text('Start the claim');
  await tester.dragUntilVisible(
    start,
    find.byType(ListView),
    const Offset(0, -120),
  );
  await tester.tap(start);
  await tester.pumpAndSettle();
}
