// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_new_journey_and_the_phone_is_at261450280410_on.dart';
import './step/i_tap.dart';
import './step/the_location_field_holds.dart';
import './step/i_drag_the_map100_px_left.dart';
import './step/the_phone_was_asked_for_the_address_of_a_point_east_of261450280410.dart';
import './step/a_new_journey_and_the_phone_refuses_location_access.dart';
import './step/i_type.dart';
import './step/i_see_text.dart';
import './step/typing_changes_it.dart';

void main() {
  group('''Location from GPS or the map''', () {
    testWidgets('''Use my location fills in the address''', (tester) async {
      await aNewJourneyAndThePhoneIsAt261450280410On(
        tester,
        'Jan Smuts Avenue, Rosebank',
      );
      await iTap(tester, 'Use my location');
      await theLocationFieldHolds(tester, 'Jan Smuts Avenue, Rosebank');
    });
    testWidgets('''The map pin chooses the place''', (tester) async {
      await aNewJourneyAndThePhoneIsAt261450280410On(
        tester,
        'Jan Smuts Avenue, Rosebank',
      );
      await iTap(tester, 'Choose on map');
      await iDragTheMap100PxLeft(tester);
      await iTap(tester, 'Use this location');
      await theLocationFieldHolds(tester, 'Jan Smuts Avenue, Rosebank');
      await thePhoneWasAskedForTheAddressOfAPointEastOf261450280410(tester);
    });
    testWidgets('''Refused location access leaves the field to type in''', (
      tester,
    ) async {
      await aNewJourneyAndThePhoneRefusesLocationAccess(tester);
      await iType(tester, 'N1 Bellville off-ramp');
      await iTap(tester, 'Use my location');
      await iSeeText(
        tester,
        'Location access is off for Asphalt. Type the location instead.',
      );
      await theLocationFieldHolds(tester, 'N1 Bellville off-ramp');
      await typingChangesIt(tester, 'N1 Bellville off-ramp south');
    });
  });
}
