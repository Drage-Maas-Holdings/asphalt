import '../claim.dart';

/// The sections the progress bar counts. A loop, such as "Anyone else?", does not add one.
enum Section { accident, vehicle, people, evidence, report }

/// Every screen the journey can show.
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
  morePhotos(Section.evidence),
  witnesses(Section.evidence),
  moreWitnesses(Section.evidence),
  dashcam(Section.evidence),
  moreDashcam(Section.evidence),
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
    Screen.morePeople => Screen.photos,
    Screen.photos => Screen.morePhotos,
    Screen.morePhotos => Screen.witnesses,
    Screen.witnesses => Screen.moreWitnesses,
    Screen.moreWitnesses => Screen.dashcam,
    Screen.dashcam => Screen.moreDashcam,
    Screen.moreDashcam => Screen.policeCaseNumber,
    Screen.policeCaseNumber => Screen.insurer,
    Screen.insurer => Screen.policyNumber,
    Screen.policyNumber => Screen.review,
    Screen.review => null,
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
    Screen.photos => Screen.personRole,
    Screen.morePhotos => null,
    Screen.witnesses => Screen.photos,
    Screen.moreWitnesses => null,
    Screen.dashcam => Screen.witnesses,
    Screen.moreDashcam => null,
    Screen.policeCaseNumber => Screen.dashcam,
    Screen.insurer => Screen.policeCaseNumber,
    Screen.policyNumber => Screen.insurer,
    Screen.review => Screen.policyNumber,
  };
}

/// The five phrases the API's `missing` list uses, each with the screen that answers it.
/// A phrase the app does not know has no screen, so the draft opens on the review.
const missingScreens = {
  'a vehicle': Screen.vehicleRegistration,
  'a driver': Screen.personRole,
  'an accident photograph': Screen.photos,
  "the insurer's name": Screen.insurer,
  'the policy number': Screen.policyNumber,
};

/// The screen a draft opens at: the first phrase in the API's `missing` list that the app
/// knows, or the review when nothing is missing or that phrase is unknown.
Screen resumeScreen(Claim claim) => claim.missing.isEmpty
    ? Screen.review
    : missingScreens[claim.missing.first] ?? Screen.review;
