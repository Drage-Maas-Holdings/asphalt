// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_on_the_evidence_step.dart';
import './step/the_phone_has_a_photograph.dart';
import './step/i_tap.dart';
import './step/i_see_text.dart';
import './step/the_api_refuses_photographs_with.dart';
import './step/i_see_that_text.dart';
import './step/i_add_the_witness.dart';
import './step/i_add_the_dashcam_reference.dart';

void main() {
  group('''Evidence''', () {
    testWidgets('''A photograph from the phone shows on the claim''', (
      tester,
    ) async {
      await aDraftClaimOnTheEvidenceStep(tester);
      await thePhoneHasAPhotograph(tester);
      await iTap(tester, 'Add photograph');
      await iSeeText(tester, '1 photograph');
    });
    testWidgets('''A refused photograph shows the reason''', (tester) async {
      await aDraftClaimOnTheEvidenceStep(tester);
      await theApiRefusesPhotographsWith(
        tester,
        'only JPEG and PNG photographs are accepted',
      );
      await iTap(tester, 'Add photograph');
      await iSeeThatText(tester);
    });
    testWidgets('''Witnesses and dashcam references show on the claim''', (
      tester,
    ) async {
      await aDraftClaimOnTheEvidenceStep(tester);
      await iAddTheWitness(tester, 'Lee Naidoo');
      await iAddTheDashcamReference(tester, 'SD card in the glovebox');
      await iSeeText(tester, 'Lee Naidoo');
      await iSeeText(tester, 'SD card in the glovebox');
    });
  });
}
