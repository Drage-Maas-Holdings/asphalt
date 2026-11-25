import 'package:asphalt/claim.dart';
import 'package:asphalt/journey/steps.dart';
import 'package:flutter_test/flutter_test.dart';

import 'step/fake_api.dart';

void main() {
  group('resumeStep', () {
    test('resumeStep opens the step holding each missing item', () {
      const steps = {
        'a vehicle': ClaimStep.people,
        'a driver': ClaimStep.people,
        'an accident photograph': ClaimStep.evidence,
        "the insurer's name": ClaimStep.cover,
        'the policy number': ClaimStep.cover,
      };
      for (final entry in steps.entries) {
        final claim = Claim.fromJson(claimJson(missing: [entry.key]));
        expect(resumeStep(claim), entry.value, reason: entry.key);
      }
    });

    test('resumeStep opens the first missing item step', () {
      final claim = Claim.fromJson(
        claimJson(missing: ['a driver', 'the policy number']),
      );
      expect(resumeStep(claim), ClaimStep.people);
    });

    test('resumeStep opens the review when nothing is missing or the phrase '
        'is unknown', () {
      expect(
        resumeStep(Claim.fromJson(claimJson(missing: []))),
        ClaimStep.review,
      );
      expect(
        resumeStep(Claim.fromJson(claimJson(missing: ['something else']))),
        ClaimStep.review,
      );
    });
  });
}
