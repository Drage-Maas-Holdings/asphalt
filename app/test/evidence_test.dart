// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_draft_claim_on_step3.dart';
import './step/the_phone_has_a_photograph.dart';
import './step/i_tap.dart';
import './step/the_phone_picked_from_the_gallery.dart';
import './step/step3_shows1_photograph.dart';
import './step/i_see_text.dart';
import './step/starts_with_the_information_icon.dart';
import './step/the_add_buttons_are_square_and_side_by_side.dart';
import './step/i_add_the_witness_through_its_form.dart';
import './step/i_add_the_dashcam_reference_through_its_form.dart';
import './step/the_api_stored_a_witness_and_the_dashcam_reference.dart';
import './step/the_photo_picker_has_not_answered_yet.dart';
import './step/the_picker_was_opened_once.dart';

void main() {
  group('''Evidence''', () {
    testWidgets('''A photograph from the gallery is added''', (tester) async {
      await aDraftClaimOnStep3(tester);
      await thePhoneHasAPhotograph(tester);
      await iTap(tester, 'Add accident & damage photos');
      await iTap(tester, 'Gallery');
      await thePhonePickedFromTheGallery(tester);
      await step3Shows1Photograph(tester);
    });
    testWidgets('''Step 3 shows the upload hint and the recordings note''', (
      tester,
    ) async {
      await aDraftClaimOnStep3(tester);
      await iSeeText(tester, 'JPG or PNG · Up to 8 MB each');
      await startsWithTheInformationIcon(
        tester,
        'Keep your original recordings',
      );
    });
    testWidgets('''The add buttons are square and sit side by side''', (
      tester,
    ) async {
      await aDraftClaimOnStep3(tester);
      await theAddButtonsAreSquareAndSideBySide(tester);
    });
    testWidgets('''A witness and a dashcam reference are added''', (
      tester,
    ) async {
      await aDraftClaimOnStep3(tester);
      await iAddTheWitnessThroughItsForm(tester, 'Lee Naidoo');
      await iAddTheDashcamReferenceThroughItsForm(
        tester,
        'SD card in the glovebox',
      );
      await iSeeText(tester, 'Witnesses & footage');
      await iSeeText(tester, 'Lee Naidoo');
      await iSeeText(tester, 'SD card in the glovebox');
      await theApiStoredAWitnessAndTheDashcamReference(
        tester,
        'Lee Naidoo',
        'SD card in the glovebox',
      );
    });
    testWidgets(
      '''A second tap while the picker is open opens no second picker''',
      (tester) async {
        await aDraftClaimOnStep3(tester);
        await thePhotoPickerHasNotAnsweredYet(tester);
        await iTap(tester, 'Add accident & damage photos');
        await iTap(tester, 'Camera');
        await iTap(tester, 'Add accident & damage photos');
        await thePickerWasOpenedOnce(tester);
      },
    );
  });
}
