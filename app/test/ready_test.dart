// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import './step/a_claim_named.dart';
import './step/i_see_text.dart';
import './step/i_see.dart';
import './step/a_ready_claim_named.dart';
import './step/starts_with_the_information_icon.dart';
import './step/i_tap.dart';
import './step/the_phone_showed.dart';
import './step/the_phone_shared.dart';
import './step/the_api_received_no_request.dart';
import './step/the_api_holds_the_claim_as_draft.dart';
import './step/the_location_field_holds.dart';

void main() {
  group('''Ready to submit''', () {
    testWidgets(
      '''The card footer shows the status (ready, Ready since 20 November 2026, 08:16 · AS-7K3QXM, once)''',
      (tester) async {
        await aClaimNamed(tester, 'ready', 'AS-7K3QXM');
        await iSeeText(
          tester,
          'Ready since 20 November 2026, 08:16 · AS-7K3QXM',
        );
        await iSee(tester, 'Return to claim details', 'once');
      },
    );
    testWidgets(
      '''The card footer shows the status (submitted, Sent 20 November 2026, 08:16 · AS-7K3QXM, never)''',
      (tester) async {
        await aClaimNamed(tester, 'submitted', 'AS-7K3QXM');
        await iSeeText(tester, 'Sent 20 November 2026, 08:16 · AS-7K3QXM');
        await iSee(tester, 'Return to claim details', 'never');
      },
    );
    testWidgets(
      '''The card footer shows the status (closed, Complete 20 November 2026, 08:16 · AS-7K3QXM, never)''',
      (tester) async {
        await aClaimNamed(tester, 'closed', 'AS-7K3QXM');
        await iSeeText(tester, 'Complete 20 November 2026, 08:16 · AS-7K3QXM');
        await iSee(tester, 'Return to claim details', 'never');
      },
    );
    testWidgets('''Next steps lists three lines''', (tester) async {
      await aReadyClaimNamed(tester, 'AS-7K3QXM');
      await iSeeText(tester, 'Next steps');
      await startsWithTheInformationIcon(tester, 'Download your pack');
      await startsWithTheInformationIcon(
        tester,
        "Send it through your insurer's preferred channel",
      );
      await startsWithTheInformationIcon(
        tester,
        'This app has not submitted your claim',
      );
    });
    testWidgets('''View and Share hand the PDF to the phone''', (tester) async {
      await aReadyClaimNamed(tester, 'AS-7K3QXM');
      await iTap(tester, 'View');
      await thePhoneShowed(tester, 'asphalt-AS-7K3QXM.pdf');
      await iTap(tester, 'Share');
      await thePhoneShared(tester, 'asphalt-AS-7K3QXM.pdf');
    });
    testWidgets('''Return to claim details moves the claim back to Draft''', (
      tester,
    ) async {
      await aReadyClaimNamed(tester, 'AS-7K3QXM');
      await iTap(tester, 'Return to claim details');
      await iTap(tester, 'Cancel');
      await theApiReceivedNoRequest(tester);
      await iTap(tester, 'Return to claim details');
      await iTap(tester, 'Edit claim');
      await theApiHoldsTheClaimAsDraft(tester);
      await iSeeText(tester, 'Step 1 of 5');
      await theLocationFieldHolds(tester, 'N1 Bellville off-ramp');
    });
    testWidgets('''A sent claim can be completed''', (tester) async {
      await aReadyClaimNamed(tester, 'AS-7K3QXM');
      await iTap(tester, 'I sent it');
      await iSeeText(tester, 'Sent 20 November 2026, 08:16 · AS-7K3QXM');
      await iTap(tester, 'Mark complete');
      await iSeeText(tester, 'Complete 20 November 2026, 08:16 · AS-7K3QXM');
    });
  });
}
