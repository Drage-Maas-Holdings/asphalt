// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_police_question.dart';
import './step/i_tap.dart';
import './step/i_enter_insurer.dart';
import './step/i_enter_policy_number.dart';
import './step/i_see_text.dart';
import './step/the_api_stored_the_insurer_and_the_policy_number.dart';
import './step/the_api_stored_the_insurer.dart';

void main() {
  group('''Report details''', () {
    testWidgets('''Report details are kept''', (tester) async {
      await thePoliceQuestion(tester);
      await iTap(tester, 'Skip');
      await iEnterInsurer(tester, 'Example Insure');
      await iTap(tester, 'Next');
      await iEnterPolicyNumber(tester, 'POL-0042');
      await iTap(tester, 'Next');
      await iTap(tester, 'Back');
      await iSeeText(tester, 'POL-0042');
      await theApiStoredTheInsurerAndThePolicyNumber(
        tester,
        'Example Insure',
        'POL-0042',
      );
    });
    testWidgets('''Skipping the policy number still saves the insurer''', (
      tester,
    ) async {
      await thePoliceQuestion(tester);
      await iTap(tester, 'Skip');
      await iEnterInsurer(tester, 'Example Insure');
      await iTap(tester, 'Next');
      await iTap(tester, 'Skip');
      await iSeeText(tester, 'the policy number');
      await theApiStoredTheInsurer(tester, 'Example Insure');
    });
    testWidgets('''Skip moves past the empty report questions''', (
      tester,
    ) async {
      await thePoliceQuestion(tester);
      await iTap(tester, 'Skip');
      await iSeeText(tester, 'Who is your insurer?');
      await iTap(tester, 'Skip');
      await iSeeText(tester, 'What is the policy number?');
    });
  });
}
