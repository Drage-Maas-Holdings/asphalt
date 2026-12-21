// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_complete_draft_claim_on_step.dart';
import './step/i_see_the_tick_box_unticked.dart';
import './step/a_draft_claim_missing_on_step5.dart';
import './step/the_box_is.dart';
import './step/is_off.dart';
import './step/i_see_text.dart';
import './step/i_tick_the_declaration.dart';
import './step/i_tap.dart';
import './step/the_api_holds_the_claim_as_ready.dart';

void main() {
  group('''Review claim''', () {
    testWidgets('''The confirm block has the declaration''', (tester) async {
      await aCompleteDraftClaimOnStep(tester, 5);
      await iSeeTheTickBoxUnticked(
        tester,
        'I confirm these details are accurate to the best of my knowledge.',
      );
    });
    testWidgets(
      '''Generate stays off until the claim is ready (the policy number, ticked, Missing: the policy number)''',
      (tester) async {
        await aDraftClaimMissingOnStep5(tester, 'the policy number');
        await theBoxIs(tester, 'ticked');
        await isOff(tester, 'Generate PDF claim pack');
        await iSeeText(tester, 'Missing: the policy number');
      },
    );
    testWidgets(
      '''Generate stays off until the claim is ready (nothing missing, not ticked, Tick the declaration to continue)''',
      (tester) async {
        await aDraftClaimMissingOnStep5(tester, 'nothing missing');
        await theBoxIs(tester, 'not ticked');
        await isOff(tester, 'Generate PDF claim pack');
        await iSeeText(tester, 'Tick the declaration to continue');
      },
    );
    testWidgets('''Generate moves the claim to Ready''', (tester) async {
      await aCompleteDraftClaimOnStep(tester, 5);
      await iTickTheDeclaration(tester);
      await iTap(tester, 'Generate PDF claim pack');
      await theApiHoldsTheClaimAsReady(tester);
      await iSeeText(tester, 'Ready to submit');
    });
  });
}
