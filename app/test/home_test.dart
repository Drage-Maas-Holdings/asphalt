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
import './step/i_tap.dart';
import './step/i_answer_the_three_accident_questions.dart';
import './step/i_go_back_to_the_home.dart';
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
    testWidgets('''Start a claim adds it to the home''', (tester) async {
      await theApiHasNoClaims(tester);
      await theAppStarts(tester);
      await iTap(tester, 'Start a claim');
      await iAnswerTheThreeAccidentQuestions(tester);
      await iGoBackToTheHome(tester);
      await iSeeText(tester, 'AS-7K3QXM');
    });
    testWidgets('''Continue opens the first missing item''', (tester) async {
      await theAppRemembersADraftClaimMissing(tester, "the insurer's name");
      await theAppStarts(tester);
      await iTap(tester, 'Continue');
      await iSeeText(tester, 'Who is your insurer?');
    });
    testWidgets('''A Ready claim opens its review''', (tester) async {
      await theAppRemembersAReadyClaim(tester, 'AS-7K3QXM');
      await theAppStarts(tester);
      await iTap(tester, 'AS-7K3QXM');
      await iSeeText(tester, 'Make claim pack');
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
