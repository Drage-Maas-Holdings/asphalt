// The claim model, as the API's JSON returns it. The app never works anything out about a
// claim itself: `missing` comes from the API.

/// One vehicle on a claim.
class Vehicle {
  const Vehicle({required this.registration, required this.makeModel});

  factory Vehicle.fromJson(Map<String, Object?> json) => Vehicle(
    registration: json['registration']! as String,
    makeModel: json['make_model']! as String,
  );

  final String registration;
  final String makeModel;
}

/// One person on a claim, with their part in the accident.
class Person {
  const Person({required this.role, required this.name, required this.phone});

  factory Person.fromJson(Map<String, Object?> json) => Person(
    role: json['role']! as String,
    name: json['name']! as String,
    phone: json['phone']! as String,
  );

  final String role;
  final String name;
  final String phone;
}

/// A place the dashcam footage is kept.
class DashcamRef {
  const DashcamRef({required this.description});

  factory DashcamRef.fromJson(Map<String, Object?> json) =>
      DashcamRef(description: json['description']! as String);

  final String description;
}

/// One photograph on a claim.
class Photo {
  const Photo({
    required this.id,
    required this.contentType,
    required this.addedAt,
  });

  factory Photo.fromJson(Map<String, Object?> json) => Photo(
    id: json['id']! as String,
    contentType: json['content_type']! as String,
    addedAt: DateTime.parse(json['added_at']! as String).toLocal(),
  );

  final String id;
  final String contentType;
  final DateTime addedAt;
}

/// One accident claim with everything recorded on it.
class Claim {
  const Claim({
    required this.id,
    required this.reference,
    required this.status,
    required this.missing,
    required this.occurredAt,
    required this.location,
    required this.incidentType,
    required this.description,
    required this.policeCaseNumber,
    required this.insurerName,
    required this.policyNumber,
    required this.vehicles,
    required this.people,
    required this.dashcamRefs,
    required this.photos,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Claim.fromJson(Map<String, Object?> json) => Claim(
    id: json['id']! as String,
    reference: json['reference']! as String,
    status: json['status']! as String,
    missing: [
      for (final item in json['missing']! as List<Object?>) item! as String,
    ],
    occurredAt: DateTime.parse(json['occurred_at']! as String).toLocal(),
    location: json['location']! as String,
    incidentType: json['incident_type']! as String,
    description: json['description']! as String,
    policeCaseNumber: json['police_case_number']! as String,
    insurerName: json['insurer_name']! as String,
    policyNumber: json['policy_number']! as String,
    vehicles: [
      for (final item in json['vehicles']! as List<Object?>)
        Vehicle.fromJson(item! as Map<String, Object?>),
    ],
    people: [
      for (final item in json['people']! as List<Object?>)
        Person.fromJson(item! as Map<String, Object?>),
    ],
    dashcamRefs: [
      for (final item in json['dashcam_refs']! as List<Object?>)
        DashcamRef.fromJson(item! as Map<String, Object?>),
    ],
    photos: [
      for (final item in json['photos']! as List<Object?>)
        Photo.fromJson(item! as Map<String, Object?>),
    ],
    createdAt: DateTime.parse(json['created_at']! as String).toLocal(),
    updatedAt: DateTime.parse(json['updated_at']! as String).toLocal(),
  );

  final String id;
  final String reference;
  final String status;
  final List<String> missing;
  final DateTime occurredAt;
  final String location;
  final String incidentType;
  final String description;
  final String policeCaseNumber;
  final String insurerName;
  final String policyNumber;
  final List<Vehicle> vehicles;
  final List<Person> people;
  final List<DashcamRef> dashcamRefs;
  final List<Photo> photos;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// This claim with the accident, police and insurer fields that are given replaced.
  Claim copyWith({
    DateTime? occurredAt,
    String? location,
    String? incidentType,
    String? description,
    String? policeCaseNumber,
    String? insurerName,
    String? policyNumber,
  }) => Claim(
    id: id,
    reference: reference,
    status: status,
    missing: missing,
    occurredAt: occurredAt ?? this.occurredAt,
    location: location ?? this.location,
    incidentType: incidentType ?? this.incidentType,
    description: description ?? this.description,
    policeCaseNumber: policeCaseNumber ?? this.policeCaseNumber,
    insurerName: insurerName ?? this.insurerName,
    policyNumber: policyNumber ?? this.policyNumber,
    vehicles: vehicles,
    people: people,
    dashcamRefs: dashcamRefs,
    photos: photos,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A date as the app shows it, such as "20 November 2026".
String formatClaimDay(DateTime dateTime) {
  final local = dateTime.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}';
}

/// A time as the app shows it, such as "08:15".
String formatClaimClock(DateTime dateTime) {
  final local = dateTime.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// A date and time as the app shows it, such as "20 November 2026, 08:15".
String formatClaimDate(DateTime dateTime) =>
    '${formatClaimDay(dateTime)}, ${formatClaimClock(dateTime)}';

const _statusLabels = {
  'draft': 'Draft',
  'ready': 'Ready',
  'submitted': 'Sent',
  'closed': 'Complete',
};

/// The API's status as the driver reads it, or the status itself when the app does not
/// know it.
String statusLabel(String status) => _statusLabels[status] ?? status;
