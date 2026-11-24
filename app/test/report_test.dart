// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_on_the_report_step.dart';
import './step/i_enter_insurer.dart';
import './step/i_enter_policy_number.dart';
import './step/i_tap.dart';
import './step/i_see_text.dart';

void main() {
  group('''Report''', () {
    testWidgets('''Report details are kept''', (tester) async {
      await aDraftClaimOnTheReportStep(tester);
      await iEnterInsurer(tester, 'Example Insure');
      await iEnterPolicyNumber(tester, 'POL-0042');
      await iTap(tester, 'Next');
      await iTap(tester, 'Back');
      await iSeeText(tester, 'Example Insure');
      await iSeeText(tester, 'POL-0042');
    });
  });
}
