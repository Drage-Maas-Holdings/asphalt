/// The sections the progress bar counts. A loop, such as "Anyone else?", does not add one.
enum Section { accident, vehicle, people, evidence, report }

/// Every screen the journey can show. The later screens exist from the start, and their
/// next rule points at the review until the vehicle and report issues add them.
enum Screen {
  when(Section.accident),
  where(Section.accident),
  whatHappened(Section.accident),
  vehicleRegistration(Section.vehicle),
  vehicleMakeModel(Section.vehicle),
  personRole(Section.people),
  personName(Section.people),
  personPhone(Section.people),
  photos(Section.evidence),
  witnesses(Section.evidence),
  dashcam(Section.evidence),
  policeCaseNumber(Section.report),
  insurer(Section.report),
  policyNumber(Section.report),
  review(null);

  const Screen(this.section);

  /// The section the progress bar fills for this screen, or null on the review.
  final Section? section;

  /// The screen Next opens, or null on the review.
  Screen? get next => switch (this) {
    Screen.when => Screen.where,
    Screen.where => Screen.whatHappened,
    Screen.whatHappened => Screen.review,
    Screen.review => null,
    _ => Screen.review,
  };

  /// The screen Back returns to, or null on the first question and the review.
  Screen? get back => switch (this) {
    Screen.when => null,
    Screen.where => Screen.when,
    Screen.whatHappened => Screen.where,
    Screen.review => null,
    _ => Screen.review,
  };
}
