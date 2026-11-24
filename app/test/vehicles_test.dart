// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_on_the_registration_question.dart';
import './step/i_answer_and.dart';
import './step/the_api_stored_that_vehicle.dart';
import './step/i_see_with_and.dart';
import './step/the_driver_sees.dart';
import './step/i_tap.dart';
import './step/i_see_the_registration_question.dart';
import './step/i_see_the_role_question.dart';
import './step/the_registration_question.dart';
import './step/the_api_received_no_vehicle_request.dart';
import './step/i_type_and_tap_next.dart';
import './step/i_see_the_make_and_model_question_i_dont_see_and_next_is_off.dart';
import './step/the_make_and_model_question.dart';
import './step/i_see_the_registration_question_and_the_registration_question_shows_no.dart';

void main() {
  group('''Vehicles''', () {
    testWidgets(
      '''A vehicle is saved and the driver is asked about another''',
      (tester) async {
        await aDraftClaimOnTheRegistrationQuestion(tester);
        await iAnswerAnd(tester, 'CA 123-456', 'Toyota Corolla');
        await theApiStoredThatVehicle(tester);
        await iSeeWithAnd(
          tester,
          'Any other vehicle?',
          'Yes, add one',
          'No, continue',
        );
      },
    );
    testWidgets('''Yes adds another vehicle''', (tester) async {
      await theDriverSees(tester, 'Any other vehicle?');
      await iTap(tester, 'Yes, add one');
      await iSeeTheRegistrationQuestion(tester);
    });
    testWidgets('''No moves on to the people''', (tester) async {
      await theDriverSees(tester, 'Any other vehicle?');
      await iTap(tester, 'No, continue');
      await iSeeTheRoleQuestion(tester);
    });
    testWidgets('''Skipping an empty registration sends no vehicle''', (
      tester,
    ) async {
      await theRegistrationQuestion(tester);
      await iTap(tester, 'Skip');
      await theApiReceivedNoVehicleRequest(tester);
    });
    testWidgets(
      '''The make and model cannot be skipped after a registration''',
      (tester) async {
        await theRegistrationQuestion(tester);
        await iTypeAndTapNext(tester, 'CA 123-456');
        await iSeeTheMakeAndModelQuestionIDontSeeAndNextIsOff(tester, 'Skip');
      },
    );
    testWidgets('''Back returns to the registration''', (tester) async {
      await theMakeAndModelQuestion(tester);
      await iTap(tester, 'Back');
      await iSeeTheRegistrationQuestionAndTheRegistrationQuestionShowsNo(
        tester,
        'Back',
      );
    });
  });
}
