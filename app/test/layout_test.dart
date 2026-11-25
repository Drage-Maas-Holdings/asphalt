// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_where_question_on_a_phonesized_screen_and_the_keyboard_open.dart';
import './step/back_and_next_are_inside_the_visible_area.dart';
import './step/the_screen_has_no_list.dart';
import './step/the_where_question.dart';
import './step/i_tap.dart';
import './step/i_see_text.dart';

void main() {
  group('''Journey layout''', () {
    testWidgets('''Back and Next stay in view with the keyboard open''', (
      tester,
    ) async {
      await theWhereQuestionOnAPhonesizedScreenAndTheKeyboardOpen(tester);
      await backAndNextAreInsideTheVisibleArea(tester);
      await theScreenHasNoList(tester);
    });
    testWidgets('''Back returns to the previous question''', (tester) async {
      await theWhereQuestion(tester);
      await iTap(tester, 'Back');
      await iSeeText(tester, 'When did it happen?');
    });
  });
}
