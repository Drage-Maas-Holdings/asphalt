// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_witness_question.dart';
import './step/i_answer_on_the_witness_question.dart';
import './step/the_api_stored_the_witness.dart';
import './step/i_see_with_and.dart';
import './step/the_dashcam_question.dart';
import './step/i_answer_on_the_dashcam_question.dart';
import './step/the_api_stored_the_dashcam_reference.dart';
import './step/i_tap.dart';
import './step/i_see_text.dart';

void main() {
  group('''Witnesses and dashcam references''', () {
    testWidgets(
      '''A witness is saved and the driver is asked about another''',
      (tester) async {
        await theWitnessQuestion(tester);
        await iAnswerOnTheWitnessQuestion(tester, 'Lee Naidoo');
        await theApiStoredTheWitness(tester, 'Lee Naidoo');
        await iSeeWithAnd(
          tester,
          'Anyone else?',
          'Yes, add one',
          'No, continue',
        );
      },
    );
    testWidgets(
      '''A dashcam reference is saved and the driver is asked about another''',
      (tester) async {
        await theDashcamQuestion(tester);
        await iAnswerOnTheDashcamQuestion(tester, 'SD card in the glovebox');
        await theApiStoredTheDashcamReference(
          tester,
          'SD card in the glovebox',
        );
        await iSeeWithAnd(
          tester,
          'Anyone else?',
          'Yes, add one',
          'No, continue',
        );
      },
    );
    testWidgets('''Skip moves past the witnesses and the dashcam''', (
      tester,
    ) async {
      await theWitnessQuestion(tester);
      await iTap(tester, 'Skip');
      await iSeeWithAnd(tester, 'Anyone else?', 'Yes, add one', 'No, continue');
      await iTap(tester, 'No, continue');
      await iSeeText(tester, 'Where is the dashcam footage kept?');
      await iTap(tester, 'Skip');
      await iSeeWithAnd(tester, 'Anyone else?', 'Yes, add one', 'No, continue');
      await iTap(tester, 'No, continue');
      await iSeeText(tester, 'What is the police case number?');
    });
  });
}
