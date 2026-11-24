// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_app_remembers_a_draft_claim.dart';
import './step/the_app_starts.dart';
import './step/i_tap.dart';
import './step/i_add_the_vehicle.dart';
import './step/i_add_the_driver.dart';
import './step/the_app_starts_again.dart';
import './step/i_see_text.dart';

void main() {
  group('''Parties''', () {
    testWidgets('''Added vehicles and people stay after a reopen''', (
      tester,
    ) async {
      await theAppRemembersADraftClaim(tester, 'AS-7K3QXM');
      await theAppStarts(tester);
      await iTap(tester, 'Next');
      await iAddTheVehicle(tester, 'CA 123-456');
      await iAddTheDriver(tester, 'Sam Dlamini');
      await theAppStartsAgain(tester);
      await iSeeText(tester, 'CA 123-456');
      await iSeeText(tester, 'Sam Dlamini');
    });
  });
}
