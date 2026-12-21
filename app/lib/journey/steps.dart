import '../claim.dart';

/// A step's way of writing through the API: the journey runs [write], remembers a new
/// claim's id, and keeps a failure on screen. It answers whether the write succeeded.
typedef SaveClaim = Future<bool> Function(Future<Claim> Function() write);

/// The journey's five steps, with what the frame and the action button read.
enum ClaimStep {
  incident(
    number: 1,
    title: 'Incident details',
    subtitle: 'The incident',
    button: 'Save & continue',
  ),
  people(
    number: 2,
    title: 'Vehicles & people',
    subtitle: 'Who was involved',
    button: 'Continue to evidence',
  ),
  evidence(
    number: 3,
    title: 'Evidence',
    subtitle: 'Supporting evidence',
    button: 'Continue to cover',
  ),
  cover(
    number: 4,
    title: 'Cover & checklist',
    subtitle: 'Final details',
    button: 'Review claim',
  ),
  review(
    number: 5,
    title: 'Review claim',
    subtitle: 'Check everything',
    button: 'Generate PDF claim pack',
  );

  const ClaimStep({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.button,
  });

  /// The step's place in "Step x of 5".
  final int number;

  /// The step's heading, such as "Incident details".
  final String title;

  /// The small line above the heading, such as "The incident".
  final String subtitle;

  /// The label of the step's one action button.
  final String button;
}

/// One of the API's `missing` phrases, with the checklist label step 4 shows and the step that
/// answers it.
class ReadinessItem {
  const ReadinessItem({
    required this.missing,
    required this.label,
    required this.step,
  });

  final String missing;
  final String label;
  final ClaimStep step;
}

/// The API's five readiness items, in the order the API lists them.
const readinessItems = [
  ReadinessItem(missing: 'a vehicle', label: 'Vehicle', step: ClaimStep.people),
  ReadinessItem(missing: 'a driver', label: 'Driver', step: ClaimStep.people),
  ReadinessItem(
    missing: 'an accident photograph',
    label: 'Accident photograph',
    step: ClaimStep.evidence,
  ),
  ReadinessItem(
    missing: "the insurer's name",
    label: "Insurer's name",
    step: ClaimStep.cover,
  ),
  ReadinessItem(
    missing: 'the policy number',
    label: 'Policy number',
    step: ClaimStep.cover,
  ),
];

/// The step a draft opens at: the first phrase in the API's `missing` list that the app
/// knows, or the review when nothing is missing or that phrase is unknown.
ClaimStep resumeStep(Claim claim) {
  if (claim.missing.isEmpty) return ClaimStep.review;
  for (final item in readinessItems) {
    if (item.missing == claim.missing.first) return item.step;
  }
  return ClaimStep.review;
}
