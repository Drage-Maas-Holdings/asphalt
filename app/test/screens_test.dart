import 'package:asphalt/claim.dart';
import 'package:asphalt/journey/screens.dart';
import 'package:flutter_test/flutter_test.dart';

import 'step/fake_api.dart';

void main() {
  group('resumeScreen', () {
    test('resumes at the screen for each missing phrase', () {
      const screens = {
        'a vehicle': Screen.vehicleRegistration,
        'a driver': Screen.personRole,
        'an accident photograph': Screen.photos,
        "the insurer's name": Screen.insurer,
        'the policy number': Screen.policyNumber,
      };
      for (final entry in screens.entries) {
        final claim = Claim.fromJson(claimJson(missing: [entry.key]));
        expect(resumeScreen(claim), entry.value, reason: entry.key);
      }
    });

    test('resumes at the first of several missing items', () {
      final claim = Claim.fromJson(
        claimJson(missing: ['a driver', 'the policy number']),
      );
      expect(resumeScreen(claim), Screen.personRole);
    });

    test('resumes at the review when nothing is missing or the phrase is '
        'unknown', () {
      expect(
        resumeScreen(Claim.fromJson(claimJson(missing: []))),
        Screen.review,
      );
      expect(
        resumeScreen(Claim.fromJson(claimJson(missing: ['something else']))),
        Screen.review,
      );
    });
  });
}
