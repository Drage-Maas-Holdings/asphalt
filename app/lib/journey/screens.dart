/// The sections the progress bar counts. A loop, such as "Anyone else?", does not add one.
enum Section { accident, vehicle, people, evidence, report }

/// Every screen the journey can show. The evidence and report screens exist from the start,
/// and their next rule points at the review until #13 adds them.
enum Screen {
  when(Section.accident),
  where(Section.accident),
  whatHappened(Section.accident),
  vehicleRegistration(Section.vehicle),
  vehicleMakeModel(Section.vehicle),
  moreVehicles(Section.vehicle),
  personRole(Section.people),
  personName(Section.people),
  personPhone(Section.people),
  morePeople(Section.people),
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

  /// The screen Next opens, or null on the review. The "Anyone else?" screens answer No.
  Screen? get next => switch (this) {
    Screen.when => Screen.where,
    Screen.where => Screen.whatHappened,
    Screen.whatHappened => Screen.vehicleRegistration,
    Screen.vehicleRegistration => Screen.vehicleMakeModel,
    Screen.vehicleMakeModel => Screen.moreVehicles,
    Screen.moreVehicles => Screen.personRole,
    Screen.personRole => Screen.personName,
    Screen.personName => Screen.personPhone,
    Screen.personPhone => Screen.morePeople,
    Screen.morePeople => Screen.review,
    Screen.review => null,
    _ => Screen.review,
  };

  /// The screen Back returns to, or null on the first question and the review. Back never
  /// returns to the accident questions once the claim exists, and the "Anyone else?"
  /// screens have none.
  Screen? get back => switch (this) {
    Screen.when => null,
    Screen.where => Screen.when,
    Screen.whatHappened => Screen.where,
    Screen.vehicleRegistration => null,
    Screen.vehicleMakeModel => Screen.vehicleRegistration,
    Screen.moreVehicles => null,
    Screen.personRole => Screen.vehicleRegistration,
    Screen.personName => Screen.personRole,
    Screen.personPhone => Screen.personName,
    Screen.morePeople => null,
    Screen.review => null,
    _ => Screen.review,
  };
}
