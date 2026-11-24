import 'package:asphalt/claim.dart';
import 'package:asphalt/journey/claim_journey.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// The place and incident the journey scenarios answer with.
const journeyLocation = 'N1 Bellville off-ramp';
const journeyIncident = 'Collision with another vehicle';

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
      home: ClaimJourney(api: fakeApi.client, device: fakeDevice, claim: claim),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps the Next button and lets the screen settle.
Future<void> tapNext(WidgetTester tester) async {
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
}

/// Answers the when question, types [location] and moves to the what happened question.
Future<void> answerWhenAndWhere(
  WidgetTester tester, {
  String location = journeyLocation,
}) async {
  await tapNext(tester);
  await tester.enterText(find.byKey(const Key('location-field')), location);
  await tester.pumpAndSettle();
  await tapNext(tester);
}
