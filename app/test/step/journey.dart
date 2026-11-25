import 'package:asphalt/claim.dart';
import 'package:asphalt/journey/claim_journey.dart';
import 'package:asphalt/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// The place and incident the step scenarios answer with.
const journeyLocation = 'N1 Bellville off-ramp';
const journeyIncident = 'Collision';

/// Gives a scenario a fresh fake API with no claims and a fresh fake device.
void setUpJourney() {
  fakeApi = FakeClaimsApi();
  fakeDevice = FakeDevice();
}

/// Pumps the journey against the fake API and device, with a claim when the scenario gives
/// one.
Future<void> pumpJourney(WidgetTester tester, {Claim? claim}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      home: ClaimJourney(api: fakeApi.client, device: fakeDevice, claim: claim),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps each step's action button until step 4 is on screen.
Future<void> walkForwardToStepFour(WidgetTester tester) async {
  for (var taps = 0; find.text('Step 4 of 5').evaluate().isEmpty; taps++) {
    expect(taps, lessThan(4), reason: 'the journey should reach step 4');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }
}

/// Taps the back arrow in the header and lets the screen settle.
Future<void> tapBack(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('header-back')));
  await tester.pumpAndSettle();
}

/// Picks 20 November 2026 and 08:15 through the phone's date and time pickers.
Future<void> pickStepOneDateAndTime(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('date-button')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('20'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const Key('time-button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await tester.pumpAndSettle();
  final fields = find.descendant(
    of: find.byType(TimePickerDialog),
    matching: find.byType(TextField),
  );
  await tester.enterText(fields.first, '08');
  await tester.enterText(fields.at(1), '15');
  await tester.tap(find.text('AM'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Fills in step 1 with 20 November 2026 at 08:15, the location and a collision.
Future<void> fillInStepOne(
  WidgetTester tester, {
  String location = journeyLocation,
}) async {
  await pickStepOneDateAndTime(tester);
  await tester.enterText(find.byKey(const Key('location-field')), location);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(journeyIncident));
  await tester.pumpAndSettle();
  await tester.tap(find.text(journeyIncident));
  await tester.pumpAndSettle();
}

/// Opens a draft claim missing [missing] against an API that cannot be reached.
Future<void> pumpDraftWithUnreachableApi(
  WidgetTester tester, {
  required List<String> missing,
}) async {
  final claim = claimJson(missing: missing);
  fakeApi = FakeClaimsApi(claims: [claim], reachable: false);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
}
