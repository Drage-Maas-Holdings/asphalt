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

/// Pumps the journey with a draft claim, so the accident answers do not create one.
Future<void> pumpDraftClaim(WidgetTester tester) async {
  final claim = claimJson();
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
}

/// Opens a draft claim on the registration question. A draft opens at its first missing
/// item, and the vehicle comes first.
Future<void> openRegistrationQuestion(WidgetTester tester) async {
  await pumpDraftClaim(tester);
}

/// Types a registration and its make and model, then answers both questions.
Future<void> answerVehicle(
  WidgetTester tester, {
  String registration = 'CA 123-456',
  String makeModel = 'Toyota Corolla',
}) async {
  await tester.enterText(
    find.byKey(const Key('vehicle-registration-field')),
    registration,
  );
  await tester.pumpAndSettle();
  await tapNext(tester);
  await tester.enterText(
    find.byKey(const Key('vehicle-make-model-field')),
    makeModel,
  );
  await tester.pumpAndSettle();
  await tapNext(tester);
}

/// Skips the vehicles and says there is nobody else, landing on the role question.
Future<void> openRoleQuestion(WidgetTester tester) async {
  await openRegistrationQuestion(tester);
  await tester.tap(find.text('Skip'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('No, continue'));
  await tester.pumpAndSettle();
}

/// Skips an empty item and answers "No, continue" after it, landing on the next item.
Future<void> skipItem(WidgetTester tester) async {
  await tester.tap(find.text('Skip'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('No, continue'));
  await tester.pumpAndSettle();
}

/// Opens a draft claim on the photograph question, skipping the vehicles and the people.
Future<void> openPhotoQuestion(WidgetTester tester) async {
  await openRegistrationQuestion(tester);
  await skipItem(tester);
  await skipItem(tester);
}

/// Opens a draft claim on the witness question, skipping the photographs.
Future<void> openWitnessQuestion(WidgetTester tester) async {
  await openPhotoQuestion(tester);
  await skipItem(tester);
}

/// Opens a draft claim on the dashcam question, skipping the witnesses.
Future<void> openDashcamQuestion(WidgetTester tester) async {
  await openWitnessQuestion(tester);
  await skipItem(tester);
}

/// Opens a draft claim on the police case number question, skipping the dashcam references.
Future<void> openPoliceQuestion(WidgetTester tester) async {
  await openDashcamQuestion(tester);
  await skipItem(tester);
}
