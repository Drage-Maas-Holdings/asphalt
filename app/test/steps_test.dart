// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_api_has_no_claims.dart';
import './step/a_new_journey.dart';
import './step/i_fill_in_step1.dart';
import './step/i_tap.dart';
import './step/i_see_text.dart';
import './step/starts_with_the_danger_icon.dart';
import './step/the_accident_date_and_time_are_now.dart';
import './step/is_above.dart';
import './step/the_action_button_is_logo_green_with_black_text.dart';
import './step/the_filled_part_of_the_progress_bar_is_logo_green.dart';
import './step/a_draft_claim_on_step1_and_the_api_cannot_be_reached.dart';
import './step/i_type.dart';
import './step/the_location_field_holds.dart';
import './step/i_dont_see.dart';
import './step/a_complete_draft_claim.dart';
import './step/i_tap_the_back_arrow_in_the_header_until_step3.dart';
import './step/i_tap_the_back_arrow_in_the_header.dart';
import './step/a_draft_claim_on_step3.dart';
import './step/i_swipe.dart';
import './step/step1_on_a360_x640_screen_with_the_keyboard300_high.dart';
import './step/is_inside_the_visible_area.dart';
import './step/the_step_has_a_scroll_view.dart';
import './step/a_complete_draft_claim_on_step.dart';
import './step/the_saved_line_is.dart';
import './step/the_api_received_no_request.dart';
import './step/a_new_journey_at_text_scale_on_a360_x640_screen.dart';
import './step/i_see_the_five_pills.dart';
import './step/no_pill_fits_in_the_space_left_in_an_earlier_row.dart';
import './step/the_api_received_one_claim_creation.dart';
import './step/the_api_received_one_update_with_location.dart';
import './step/i_type_into_the_box.dart';
import './step/the_api_received_one_claim_creation_with_the_description.dart';

void main() {
  group('''Claim steps''', () {
    testWidgets('''A new claim walks through the five steps''', (tester) async {
      await theApiHasNoClaims(tester);
      await aNewJourney(tester);
      await iFillInStep1(tester);
      await iTap(tester, 'Save & continue');
      await iSeeText(tester, 'Step 2 of 5');
      await iTap(tester, 'Continue to evidence');
      await iSeeText(tester, 'Step 3 of 5');
      await iTap(tester, 'Continue to cover');
      await iSeeText(tester, 'Step 4 of 5');
      await iTap(tester, 'Review claim');
      await iSeeText(tester, 'Step 5 of 5');
    });
    testWidgets('''The header names the claim once it is saved''', (
      tester,
    ) async {
      await aNewJourney(tester);
      await iSeeText(tester, 'New claim');
      await startsWithTheDangerIcon(tester, 'Your safety comes first');
      await iFillInStep1(tester);
      await iTap(tester, 'Save & continue');
      await iSeeText(tester, 'Claim');
      await iSeeText(tester, 'AS-7K3QXM');
      await iSeeText(tester, 'Saved');
    });
    testWidgets('''Step 1 opens with the accident date and time set to now''', (
      tester,
    ) async {
      await aNewJourney(tester);
      await theAccidentDateAndTimeAreNow(tester);
      await isAbove(tester, 'Your safety comes first', 'Accident date');
    });
    testWidgets('''The action button and progress bar use the logo green''', (
      tester,
    ) async {
      await aNewJourney(tester);
      await theActionButtonIsLogoGreenWithBlackText(tester);
      await theFilledPartOfTheProgressBarIsLogoGreen(tester);
    });
    testWidgets(
      '''A failed save keeps the answers and drops the Saved badge''',
      (tester) async {
        await aDraftClaimOnStep1AndTheApiCannotBeReached(tester);
        await iType(tester, 'M1 North, Grayston exit');
        await iTap(tester, 'Save & continue');
        await iSeeText(tester, 'The server could not be reached');
        await theLocationFieldHolds(tester, 'M1 North, Grayston exit');
        await iDontSee(tester, 'Saved');
      },
    );
    testWidgets('''The back arrow opens the previous step''', (tester) async {
      await aCompleteDraftClaim(tester);
      await iTapTheBackArrowInTheHeaderUntilStep3(tester);
      await iTapTheBackArrowInTheHeader(tester);
      await iSeeText(tester, 'Step 2 of 5');
    });
    testWidgets('''Swiping moves between steps''', (tester) async {
      await aDraftClaimOnStep3(tester);
      await iSwipe(tester, 'left');
      await iSeeText(tester, 'Step 4 of 5');
      await iSwipe(tester, 'right');
      await iSeeText(tester, 'Step 3 of 5');
    });
    testWidgets('''The button stays in view with the keyboard open''', (
      tester,
    ) async {
      await step1OnA360X640ScreenWithTheKeyboard300High(tester);
      await isInsideTheVisibleArea(tester, 'Save & continue');
      await theStepHasAScrollView(tester);
    });
    testWidgets('''Only step 4 says progress is saved (1, "absent")''', (
      tester,
    ) async {
      await aCompleteDraftClaimOnStep(tester, 1);
      await theSavedLineIs(
        tester,
        'Your progress is saved automatically',
        "absent",
      );
    });
    testWidgets('''Only step 4 says progress is saved (4, "present")''', (
      tester,
    ) async {
      await aCompleteDraftClaimOnStep(tester, 4);
      await theSavedLineIs(
        tester,
        'Your progress is saved automatically',
        "present",
      );
    });
    testWidgets('''Empty required fields show errors''', (tester) async {
      await aNewJourney(tester);
      await iTap(tester, 'Save & continue');
      await iSeeText(tester, 'Enter the location');
      await iSeeText(tester, 'Choose what happened');
      await theApiReceivedNoRequest(tester);
    });
    testWidgets('''The incident pills fill each row (1.0)''', (tester) async {
      await aNewJourneyAtTextScaleOnA360X640Screen(tester, 1.0);
      await iSeeTheFivePills(tester);
      await noPillFitsInTheSpaceLeftInAnEarlierRow(tester);
    });
    testWidgets('''The incident pills fill each row (2.0)''', (tester) async {
      await aNewJourneyAtTextScaleOnA360X640Screen(tester, 2.0);
      await iSeeTheFivePills(tester);
      await noPillFitsInTheSpaceLeftInAnEarlierRow(tester);
    });
    testWidgets('''Step 1 creates the claim once and then updates it''', (
      tester,
    ) async {
      await theApiHasNoClaims(tester);
      await aNewJourney(tester);
      await iFillInStep1(tester);
      await iTap(tester, 'Save & continue');
      await iTapTheBackArrowInTheHeader(tester);
      await iType(tester, 'M1 North, Grayston exit');
      await iTap(tester, 'Save & continue');
      await theApiReceivedOneClaimCreation(tester);
      await theApiReceivedOneUpdateWithLocation(
        tester,
        'M1 North, Grayston exit',
      );
      await iSeeText(tester, 'Step 2 of 5');
    });
    testWidgets('''The brief description is saved with the claim''', (
      tester,
    ) async {
      await theApiHasNoClaims(tester);
      await aNewJourney(tester);
      await iFillInStep1(tester);
      await iTypeIntoTheBox(
        tester,
        'Rear-ended at the traffic light',
        'Brief description',
      );
      await iTap(tester, 'Save & continue');
      await theApiReceivedOneClaimCreationWithTheDescription(
        tester,
        'Rear-ended at the traffic light',
      );
    });
  });
}
