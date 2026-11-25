// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_photograph_question.dart';
import './step/the_phone_has_a_photograph.dart';
import './step/i_tap.dart';
import './step/i_see_with_and.dart';
import './step/the_api_refuses_photographs_with.dart';
import './step/i_see_that_text.dart';
import './step/i_see_text.dart';
import './step/the_photo_picker_has_not_answered_yet.dart';
import './step/the_picker_was_opened_once.dart';

void main() {
  group('''Photographs''', () {
    testWidgets('''A photograph is saved and the driver is asked for more''', (
      tester,
    ) async {
      await thePhotographQuestion(tester);
      await thePhoneHasAPhotograph(tester);
      await iTap(tester, 'Add photograph');
      await iSeeWithAnd(
        tester,
        'Any more photographs?',
        'Yes, add one',
        'No, continue',
      );
    });
    testWidgets('''A refused photograph shows the reason''', (tester) async {
      await thePhotographQuestion(tester);
      await thePhoneHasAPhotograph(tester);
      await theApiRefusesPhotographsWith(
        tester,
        'only JPEG and PNG photographs are accepted',
      );
      await iTap(tester, 'Add photograph');
      await iSeeThatText(tester);
    });
    testWidgets('''Skip moves past the photographs''', (tester) async {
      await thePhotographQuestion(tester);
      await iTap(tester, 'Skip');
      await iSeeWithAnd(
        tester,
        'Any more photographs?',
        'Yes, add one',
        'No, continue',
      );
      await iTap(tester, 'No, continue');
      await iSeeText(tester, "What is the witness's name?");
    });
    testWidgets(
      '''A second tap while the picker is open opens no second picker''',
      (tester) async {
        await thePhotographQuestion(tester);
        await thePhotoPickerHasNotAnsweredYet(tester);
        await iTap(tester, 'Add photograph');
        await iTap(tester, 'Add photograph');
        await thePickerWasOpenedOnce(tester);
      },
    );
  });
}
