// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_app_remembers_with_an_accident_on.dart';
import './step/the_app_starts.dart';
import './step/is_above.dart';
import './step/each_row_shows_its_place_date_and.dart';
import './step/the_api_has_no_claims.dart';
import './step/i_see_text.dart';
import './step/i_see_the_logo_next_to.dart';
import './step/the_app_bar_is_logo_green_with_black_text.dart';
import './step/i_tap.dart';
import './step/i_fill_in_step1.dart';
import './step/i_go_back_to_the_home.dart';
import './step/i_tap_the_back_arrow_in_the_header.dart';
import './step/the_app_remembers_a_draft_claim_missing.dart';
import './step/the_app_remembers_a_ready_claim.dart';
import './step/the_app_remembers_a_draft_claim.dart';
import './step/the_api_no_longer_has_the_remembered_claim.dart';
import './step/the_app_starts_again.dart';
import './step/the_api_cannot_be_reached.dart';
import './step/the_api_is_back.dart';

void main() {
  group('''Claims home''', () {
    testWidgets('''The home lists claims newest accident first''', (
      tester,
    ) async {
      await theAppRemembersWithAnAccidentOn(
        tester,
        'AS-AAAAAA',
        '12 November 2026',
      );
      await theAppRemembersWithAnAccidentOn(
        tester,
        'AS-BBBBBB',
        '20 November 2026',
      );
      await theAppStarts(tester);
      await isAbove(tester, 'AS-BBBBBB', 'AS-AAAAAA');
      await eachRowShowsItsPlaceDateAnd(tester, 'Draft');
    });
    testWidgets('''An empty phone shows the empty home''', (tester) async {
      await theApiHasNoClaims(tester);
      await theAppStarts(tester);
      await iSeeText(tester, 'No claims yet');
      await iSeeText(tester, 'Start a claim');
    });
    testWidgets('''The app bar shows the logo and the brand green''', (
      tester,
    ) async {
      await theApiHasNoClaims(tester);
      await theAppStarts(tester);
      await iSeeTheLogoNextTo(tester, 'Asphalt');
      await theAppBarIsLogoGreenWithBlackText(tester);
    });
    testWidgets('''Start a claim adds it to the home''', (tester) async {
      await theApiHasNoClaims(tester);
      await theAppStarts(tester);
      await iTap(tester, 'Start a claim');
      await iFillInStep1(tester);
      await iTap(tester, 'Save & continue');
      await iGoBackToTheHome(tester);
      await iSeeText(tester, 'AS-7K3QXM');
    });
    testWidgets('''The back arrow on step 1 opens the home''', (tester) async {
      await theApiHasNoClaims(tester);
      await theAppStarts(tester);
      await iTap(tester, 'Start a claim');
      await iTapTheBackArrowInTheHeader(tester);
      await iSeeText(tester, 'No claims yet');
    });
    testWidgets('''Continue opens the step of the first missing item''', (
      tester,
    ) async {
      await theAppRemembersADraftClaimMissing(tester, "the insurer's name");
      await theAppStarts(tester);
      await iTap(tester, 'Continue');
      await iSeeText(tester, 'Cover & checklist');
    });
    testWidgets('''A Ready claim opens Ready to submit''', (tester) async {
      await theAppRemembersAReadyClaim(tester, 'AS-7K3QXM');
      await theAppStarts(tester);
      await iTap(tester, 'AS-7K3QXM');
      await iSeeText(tester, 'Ready to submit');
      await iTapTheBackArrowInTheHeader(tester);
      await iSeeText(tester, 'AS-7K3QXM');
    });
    testWidgets('''A claim the API cannot find stays until Remove''', (
      tester,
    ) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theApiNoLongerHasTheRememberedClaim(tester);
      await theAppStarts(tester);
      await iSeeText(tester, 'This claim could not be found');
      await theAppStartsAgain(tester);
      await iSeeText(tester, 'This claim could not be found');
      await iTap(tester, 'Remove');
      await iSeeText(tester, 'No claims yet');
    });
    testWidgets('''An unreachable API shows Retry''', (tester) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theApiCannotBeReached(tester);
      await theAppStarts(tester);
      await iSeeText(tester, 'Could not load');
      await theApiIsBack(tester);
      await iTap(tester, 'Retry');
      await iSeeText(tester, 'AS-7K3QXM');
    });
  });
}
