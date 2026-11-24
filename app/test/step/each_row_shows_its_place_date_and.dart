import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'home.dart';

/// Usage: each row shows its place, date and {'Draft'}
Future<void> eachRowShowsItsPlaceDateAnd(
  WidgetTester tester,
  String param1,
) async {
  final ids = await rememberedIds();
  for (final id in ids) {
    final claim = fakeApi.claims[id]!;
    final occurredAt = DateTime.parse(claim['occurred_at']! as String)
        .toLocal();
    expect(find.text(claim['location']! as String), findsWidgets);
    expect(find.text(formatClaimDate(occurredAt)), findsOneWidget);
    expect(find.text(param1), findsWidgets);
  }
}
