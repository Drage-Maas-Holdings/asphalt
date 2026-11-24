// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_api_has_no_claims.dart';
import './step/the_app_starts.dart';
import './step/i_start_a_claim_at_as_a.dart';
import './step/i_see_text.dart';
import './step/the_app_remembers_a_draft_claim.dart';
import './step/i_tap.dart';
import './step/the_api_received_no_delete.dart';
import './step/the_api_cannot_be_reached.dart';
import './step/the_api_no_longer_has_the_remembered_claim.dart';

void main() {
  group('''Start a claim''', () {
    testWidgets('''Starting a claim opens step 2 with its reference''', (
      tester,
    ) async {
      await theApiHasNoClaims(tester);
      await theAppStarts(tester);
      await iStartAClaimAtAsA(
        tester,
        'N1 Bellville off-ramp',
        'Collision with another vehicle',
      );
      await iSeeText(tester, 'AS-7K3QXM');
      await iSeeText(tester, 'Step 2 of 5');
    });
    testWidgets('''Reopening the app opens the current claim''', (
      tester,
    ) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theAppStarts(tester);
      await iSeeText(tester, 'AS-7K3QXM');
    });
    testWidgets('''Starting a new claim leaves the old one''', (tester) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theAppStarts(tester);
      await iTap(tester, 'Start a new claim');
      await iSeeText(tester, 'Step 1 of 5');
      await theApiReceivedNoDelete(tester);
    });
    testWidgets('''No signal keeps what I typed''', (tester) async {
      await theApiCannotBeReached(tester);
      await theAppStarts(tester);
      await iStartAClaimAtAsA(tester, 'N1 Bellville off-ramp', 'Hit and run');
      await iSeeText(tester, 'The server could not be reached');
      await iSeeText(tester, 'N1 Bellville off-ramp');
    });
    testWidgets('''Back returns to the previous step''', (tester) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theAppStarts(tester);
      await iTap(tester, 'Next');
      await iTap(tester, 'Back');
      await iSeeText(tester, 'Step 2 of 5');
    });
    testWidgets('''A remembered claim that is gone lets me start a new one''', (
      tester,
    ) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theApiNoLongerHasTheRememberedClaim(tester);
      await theAppStarts(tester);
      await iTap(tester, 'Start a new claim');
      await iSeeText(tester, 'Step 1 of 5');
    });
  });
}
