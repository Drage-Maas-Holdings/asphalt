// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_missing.dart';
import './step/i_open_the_review_step.dart';
import './step/i_tap.dart';
import './step/i_see_text.dart';
import './step/a_complete_draft_claim.dart';
import './step/i_dont_see_on_the_evidence_step.dart';
import './step/a_ready_claim.dart';
import './step/a_ready_claim_named.dart';
import './step/the_phone_shared.dart';

void main() {
  group('''Review''', () {
    testWidgets('''The review lists what is missing''', (tester) async {
      await aDraftClaimMissing(tester, 'the policy number');
      await iOpenTheReviewStep(tester);
      await iTap(tester, 'Mark ready');
      await iSeeText(tester, 'the policy number');
      await iSeeText(tester, 'Draft');
    });
    testWidgets('''A complete claim becomes ready and locked''', (
      tester,
    ) async {
      await aCompleteDraftClaim(tester);
      await iOpenTheReviewStep(tester);
      await iTap(tester, 'Mark ready');
      await iSeeText(tester, 'Ready');
      await iDontSeeOnTheEvidenceStep(tester, 'Add photograph');
    });
    testWidgets('''Editing a ready claim moves it back to draft''', (
      tester,
    ) async {
      await aReadyClaim(tester);
      await iTap(tester, 'Edit again');
      await iSeeText(tester, 'Draft');
    });
    testWidgets('''The claim pack goes to the share sheet''', (tester) async {
      await aReadyClaimNamed(tester, 'AS-7K3QXM');
      await iTap(tester, 'Make claim pack');
      await thePhoneShared(tester, 'asphalt-AS-7K3QXM.pdf');
    });
    testWidgets('''A sent claim can be closed''', (tester) async {
      await aReadyClaim(tester);
      await iTap(tester, 'I sent it');
      await iSeeText(tester, 'Sent');
      await iTap(tester, 'Mark complete');
      await iSeeText(tester, 'Complete');
    });
  });
}
