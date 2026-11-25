// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_api_has_no_claims.dart';
import './step/i_answer_where_with_and_choose.dart';
import './step/the_api_received_one_claim_creation.dart';
import './step/i_see_text.dart';
import './step/a_new_journey.dart';
import './step/i_answer_when_and_where.dart';
import './step/the_api_received_no_request.dart';
import './step/the_where_question.dart';
import './step/nothing_is_typed.dart';
import './step/next_is_off.dart';
import './step/the_api_cannot_be_reached.dart';
import './step/i_answer_all_three_questions.dart';
import './step/after_back_i_see.dart';

void main() {
  group('''Accident questions''', () {
    testWidgets('''The claim is created at the third accident question''', (
      tester,
    ) async {
      await theApiHasNoClaims(tester);
      await iAnswerWhereWithAndChoose(
        tester,
        'N1 Bellville off-ramp',
        'Hit and run',
      );
      await theApiReceivedOneClaimCreation(tester);
      await iSeeText(tester, 'AS-7K3QXM');
    });
    testWidgets('''Nothing is saved before the third question''', (
      tester,
    ) async {
      await aNewJourney(tester);
      await iAnswerWhenAndWhere(tester);
      await theApiReceivedNoRequest(tester);
    });
    testWidgets('''Next stays off until the location is typed''', (
      tester,
    ) async {
      await theWhereQuestion(tester);
      await nothingIsTyped(tester);
      await nextIsOff(tester);
    });
    testWidgets('''The third accident question leads to the vehicle''', (
      tester,
    ) async {
      await theApiHasNoClaims(tester);
      await iAnswerWhereWithAndChoose(
        tester,
        'N1 Bellville off-ramp',
        'Hit and run',
      );
      await iSeeText(tester, 'What is the registration?');
    });
    testWidgets('''No signal keeps what I typed''', (tester) async {
      await theApiCannotBeReached(tester);
      await iAnswerAllThreeQuestions(tester);
      await iSeeText(tester, 'The server could not be reached');
      await afterBackISee(tester, 'N1 Bellville off-ramp');
    });
  });
}
