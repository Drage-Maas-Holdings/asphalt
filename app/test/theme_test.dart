// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/the_phone_is_set_to_dark.dart';
import './step/the_app_starts.dart';
import './step/the_app_shows_the_dark_material3_scheme.dart';
import './step/the_phone_is_set_to_light.dart';
import './step/the_scheme_is_light_and_no_text_style_uses_nunito.dart';

void main() {
  group('''Theme''', () {
    testWidgets('''A dark phone gets the dark scheme''', (tester) async {
      await thePhoneIsSetToDark(tester);
      await theAppStarts(tester);
      await theAppShowsTheDarkMaterial3Scheme(tester);
    });
    testWidgets('''A light phone gets the light scheme in the system font''', (
      tester,
    ) async {
      await thePhoneIsSetToLight(tester);
      await theAppStarts(tester);
      await theSchemeIsLightAndNoTextStyleUsesNunito(tester);
    });
  });
}
