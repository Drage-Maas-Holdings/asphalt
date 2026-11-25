// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_role_question.dart';
import './step/i_choose_answer_and_tap_on_the_phone.dart';
import './step/the_api_stored_a_driver_with_that_name_and_no_phone_and_i_see.dart';
import './step/the_name_question.dart';
import './step/i_tap.dart';
import './step/the_api_received_no_person_request.dart';
import './step/the_role_question_on_a_phonesized_screen_and_the_keyboard_open.dart';
import './step/back_and_next_are_inside_the_visible_area.dart';
import './step/the_screen_has_no_list.dart';
import './step/i_see_the_photograph_question.dart';

void main() {
  group('''People''', () {
    testWidgets('''A person is saved without a phone number''', (tester) async {
      await theRoleQuestion(tester);
      await iChooseAnswerAndTapOnThePhone(
        tester,
        'Driver',
        'Sam Dlamini',
        'Skip',
      );
      await theApiStoredADriverWithThatNameAndNoPhoneAndISee(
        tester,
        'Anyone else?',
      );
    });
    testWidgets('''Skipping an empty name drops the person''', (tester) async {
      await theNameQuestion(tester);
      await iTap(tester, 'Skip');
      await theApiReceivedNoPersonRequest(tester);
    });
    testWidgets('''Back and Next stay in view on the role question''', (
      tester,
    ) async {
      await theRoleQuestionOnAPhonesizedScreenAndTheKeyboardOpen(tester);
      await backAndNextAreInsideTheVisibleArea(tester);
      await theScreenHasNoList(tester);
    });
    testWidgets('''No after the last person leads to the photographs''', (
      tester,
    ) async {
      await theRoleQuestion(tester);
      await iChooseAnswerAndTapOnThePhone(
        tester,
        'Driver',
        'Sam Dlamini',
        'Skip',
      );
      await iTap(tester, 'No, continue');
      await iSeeThePhotographQuestion(tester);
    });
  });
}
