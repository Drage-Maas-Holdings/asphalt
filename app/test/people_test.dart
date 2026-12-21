// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_on_step2.dart';
import './step/i_tap.dart';
import './step/i_enter_as_the_registration.dart';
import './step/i_enter_as_the_make_and_model.dart';
import './step/i_see_text.dart';
import './step/the_api_stored_the_vehicle_with_make_and_model.dart';
import './step/i_choose.dart';
import './step/i_enter_as_the_name.dart';
import './step/the_api_stored_a_driver_named_with_no_phone.dart';
import './step/a_draft_claim_on_step2_with_these_vehicles_and_people.dart';
import './step/step2_opens.dart';
import './step/the_card_reads.dart';
import './step/i_dont_see.dart';
import './step/the_text_under_starts_with_the_information_icon.dart';
import './step/a_draft_claim_on_step2_and_the_api_cannot_be_reached.dart';
import './step/the_form_holds_as_the_registration.dart';

void main() {
  group('''Vehicles and people''', () {
    testWidgets('''A vehicle is added through its form''', (tester) async {
      await aDraftClaimOnStep2(tester);
      await iTap(tester, 'Add vehicle or person');
      await iTap(tester, 'Vehicle');
      await iEnterAsTheRegistration(tester, 'CA 123-456');
      await iEnterAsTheMakeAndModel(tester, 'Toyota Corolla');
      await iTap(tester, 'Save');
      await iSeeText(tester, 'Your vehicle');
      await iSeeText(tester, 'CA 123-456');
      await theApiStoredTheVehicleWithMakeAndModel(
        tester,
        'CA 123-456',
        'Toyota Corolla',
      );
    });
    testWidgets('''A person is added through their form''', (tester) async {
      await aDraftClaimOnStep2(tester);
      await iTap(tester, 'Add vehicle or person');
      await iTap(tester, 'Person');
      await iChoose(tester, 'Driver');
      await iEnterAsTheName(tester, 'Sam Dlamini');
      await iTap(tester, 'Save');
      await iSeeText(tester, 'Driver');
      await iSeeText(tester, 'Sam Dlamini');
      await theApiStoredADriverNamedWithNoPhone(tester, 'Sam Dlamini');
    });
    testWidgets('''Cards name the driver's vehicle and each role''', (
      tester,
    ) async {
      await aDraftClaimOnStep2WithTheseVehiclesAndPeople(tester);
      await step2Opens(tester);
      await theCardReads(tester, 'CA 123-456', 'Your vehicle');
      await theCardReads(tester, 'GP 987-654', 'Other vehicle');
      await iSeeText(tester, 'Driver');
      await iSeeText(tester, 'Passenger');
      await iDontSee(tester, 'Lee Naidoo');
      await theTextUnderStartsWithTheInformationIcon(
        tester,
        'Add vehicle or person',
      );
    });
    testWidgets('''A failed save keeps the form''', (tester) async {
      await aDraftClaimOnStep2AndTheApiCannotBeReached(tester);
      await iTap(tester, 'Add vehicle or person');
      await iTap(tester, 'Vehicle');
      await iEnterAsTheRegistration(tester, 'CA 123-456');
      await iEnterAsTheMakeAndModel(tester, 'Toyota Corolla');
      await iTap(tester, 'Save');
      await iSeeText(tester, 'The server could not be reached');
      await theFormHoldsAsTheRegistration(tester, 'CA 123-456');
    });
  });
}
