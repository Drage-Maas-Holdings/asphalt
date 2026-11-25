// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_missing_and_on_step4.dart';
import './step/i_tap.dart';
import './step/i_enter_in_the_field.dart';
import './step/i_see_text.dart';
import './step/the_api_stored_and_with_the_location.dart';
import './step/the_checklist_ticks.dart';
import './step/the_checklist_does_not_tick.dart';
import './step/a_draft_claim_missing_on_step4.dart';

void main() {
  group('''Cover and checklist''', () {
    testWidgets('''The cover details are edited''', (tester) async {
      await aDraftClaimMissingAndOnStep4(
        tester,
        "the insurer's name",
        'the policy number',
      );
      await iTap(tester, 'Edit');
      await iEnterInTheField(tester, 'CAS 123/11/2026', 'police-case-field');
      await iEnterInTheField(tester, 'Example Insure', 'insurer-field');
      await iEnterInTheField(tester, 'POL-0042', 'policy-field');
      await iTap(tester, 'Save');
      await iSeeText(tester, 'CAS 123/11/2026');
      await iSeeText(tester, 'Example Insure');
      await iSeeText(tester, 'POL-0042');
      await theApiStoredAndWithTheLocation(
        tester,
        'CAS 123/11/2026',
        'Example Insure',
        'POL-0042',
        'N1 Bellville off-ramp',
      );
    });
    testWidgets('''The checklist ticks what the claim has''', (tester) async {
      await aDraftClaimMissingAndOnStep4(
        tester,
        "the insurer's name",
        'the policy number',
      );
      await theChecklistTicks(tester, 'Vehicle');
      await theChecklistTicks(tester, 'Driver');
      await theChecklistTicks(tester, 'Accident photograph');
      await theChecklistDoesNotTick(tester, "Insurer's name");
      await theChecklistDoesNotTick(tester, 'Policy number');
    });
    testWidgets('''Review claim opens step 5 with items missing''', (
      tester,
    ) async {
      await aDraftClaimMissingOnStep4(tester, 'the policy number');
      await iTap(tester, 'Review claim');
      await iSeeText(tester, 'Step 5 of 5');
    });
    testWidgets('''Resolve opens the first missing item''', (tester) async {
      await aDraftClaimMissingAndOnStep4(
        tester,
        'an accident photograph',
        'the policy number',
      );
      await iTap(tester, 'Resolve outstanding item');
      await iSeeText(tester, 'Step 3 of 5');
    });
  });
}
