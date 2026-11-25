import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:asphalt/api.dart';

/// The id the fake gives a claim of its own.
const fakeClaimId = '0123456789abcdef0123456789abcdef';

/// The reference the fake gives a claim it creates.
const fakeClaimReference = 'AS-7K3QXM';

/// The bytes of a 1x1 PNG, so a thumbnail of a photograph the fake receives can decode.
const tinyPng = <int>[
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, //
  0, 0, 0, 1, 8, 2, 0, 0, 0, 144, 119, 83, 222, 0, 0, 0, 12, 73, 68, 65, 84,
  120, 156, 99, 248, 207, 192, 0, 0, 3, 1, 1, 0, 201, 254, 146, 239, 0, 0, 0,
  0, 73, 69, 78, 68, 174, 66, 96, 130,
];

/// The API the scenarios talk to. A Given step sets it up and `the app starts` uses it.
FakeClaimsApi? _fakeApi;

/// Whether a Given step has set up the API yet.
bool get fakeApiIsSet => _fakeApi != null;

FakeClaimsApi get fakeApi => _fakeApi!;

set fakeApi(FakeClaimsApi api) => _fakeApi = api;

/// A claim as the API answers with it. A scenario that needs one to exist builds it here.
Map<String, Object?> claimJson({
  String id = fakeClaimId,
  String reference = fakeClaimReference,
  String status = 'draft',
  String occurredAt = '2026-11-20T06:15:00Z',
  String location = 'N1 Bellville off-ramp',
  String incidentType = 'collision',
  String description = '',
  String policeCaseNumber = '',
  String insurerName = '',
  String policyNumber = '',
  List<String>? missing,
  List<Object?>? vehicles,
  List<Object?>? people,
  List<Object?>? dashcamRefs,
  List<Object?>? photos,
}) => {
  'id': id,
  'reference': reference,
  'status': status,
  'missing':
      missing ??
      [
        'a vehicle',
        'a driver',
        'an accident photograph',
        "the insurer's name",
        'the policy number',
      ],
  'occurred_at': occurredAt,
  'location': location,
  'incident_type': incidentType,
  'description': description,
  'police_case_number': policeCaseNumber,
  'insurer_name': insurerName,
  'policy_number': policyNumber,
  'vehicles': vehicles ?? <Object?>[],
  'people': people ?? <Object?>[],
  'dashcam_refs': dashcamRefs ?? <Object?>[],
  'photos': photos ?? <Object?>[],
  'created_at': '2026-11-20T06:16:00Z',
  'updated_at': '2026-11-20T06:16:00Z',
};

/// A claim with every detail the API says is required, in the status the step asks for.
Map<String, Object?> completeClaim({
  String status = 'draft',
  String reference = fakeClaimReference,
}) => claimJson(
  reference: reference,
  status: status,
  missing: const [],
  insurerName: 'Example Insure',
  policyNumber: 'POL-0042',
  vehicles: const [
    {'registration': 'CA 123-456', 'make_model': 'Toyota Corolla'},
  ],
  people: const [
    {'role': 'driver', 'name': 'Sam Dlamini', 'phone': ''},
  ],
  dashcamRefs: const [
    {'description': 'SD card in the glovebox'},
  ],
  photos: const [
    {
      'id': 'photo-1',
      'content_type': 'image/jpeg',
      'added_at': '2026-11-20T06:16:00Z',
    },
    {
      'id': 'photo-2',
      'content_type': 'image/jpeg',
      'added_at': '2026-11-20T06:17:00Z',
    },
  ],
);

/// An API that keeps its claims in memory, as the backend's memory store does, and records
/// every request it receives. It returns `missing` as the scenario sets it and never works
/// it out.
class FakeClaimsApi {
  FakeClaimsApi({
    List<Map<String, Object?>>? claims,
    this.reachable = true,
    this.photoRefusal,
  }) : claims = {
         for (final claim in claims ?? const <Map<String, Object?>>[])
           claim['id']! as String: claim,
       };

  final Map<String, Map<String, Object?>> claims;
  final requests = <http.Request>[];

  /// When set, every photograph upload is refused with this reason, as the API refuses a
  /// file that is not a JPEG or a PNG.
  String? photoRefusal;

  /// When false, every request fails before it gets an answer, as with no signal.
  bool reachable;

  /// The bytes each photograph was uploaded with, so a thumbnail can download them again.
  final photoBytes = <String, List<int>>{};

  late final ApiClient client = ApiClient(
    Uri.parse('https://api.test:8100'),
    client: MockClient(_handle),
  );

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    if (!reachable) throw http.ClientException('connection refused');
    final segments = request.url.pathSegments;
    final method = request.method;
    if (segments.length < 2 || segments[0] != 'v1' || segments[1] != 'claims') {
      return _notFound();
    }
    if (method == 'POST' && segments.length == 2) return _create(request);
    final claim = claims[segments[2]];
    if (claim == null) return _notFound();
    if (segments.length == 3) {
      if (method == 'GET') return _answer(claim, 200);
      if (method == 'PUT') return _update(claim, request);
    }
    if (method == 'POST' && segments.length == 4) {
      switch (segments[3]) {
        case 'vehicles':
          final body = _body(request);
          _list(claim, 'vehicles').add({
            'registration': body['registration'],
            'make_model': body['make_model'],
          });
          return _answer(claim, 201);
        case 'people':
          final body = _body(request);
          _list(claim, 'people').add({
            'role': body['role'],
            'name': body['name'],
            'phone': body['phone'] ?? '',
          });
          return _answer(claim, 201);
        case 'dashcam':
          final body = _body(request);
          _list(
            claim,
            'dashcam_refs',
          ).add({'description': body['description']});
          return _answer(claim, 201);
        case 'photos':
          final refusal = photoRefusal;
          if (refusal != null) {
            return http.Response(
              jsonEncode({
                'type': 'about:blank',
                'title': 'Unsupported Media Type',
                'status': 415,
                'detail': refusal,
              }),
              415,
              headers: {'content-type': 'application/problem+json'},
            );
          }
          final photo = {
            'id': 'photo-${_list(claim, 'photos').length + 1}',
            'content_type':
                request.headers['content-type'] ?? 'application/octet-stream',
            'added_at': '2026-11-20T06:16:00Z',
          };
          photoBytes[photo['id']!] = request.bodyBytes;
          _list(claim, 'photos').add(photo);
          return _answer(claim, 201);
        case 'status':
          return _move(claim, request);
      }
    }
    if (method == 'GET' && segments.length == 5 && segments[3] == 'photos') {
      for (final entry in _list(claim, 'photos')) {
        final photo = entry! as Map<String, Object?>;
        if (photo['id'] == segments[4]) {
          return http.Response.bytes(
            photoBytes[segments[4]] ?? tinyPng,
            200,
            headers: {'content-type': photo['content_type']! as String},
          );
        }
      }
      return _notFound();
    }
    return _notFound();
  }

  http.Response _create(http.Request request) {
    final body = _body(request);
    final id = '${claims.length + 1}'.padLeft(32, '0');
    final claim = claimJson(
      id: id,
      occurredAt: body['occurred_at']! as String,
      location: body['location']! as String,
      incidentType: body['incident_type']! as String,
      description: body['description'] as String? ?? '',
    );
    claims[id] = claim;
    return _answer(claim, 201);
  }

  http.Response _update(Map<String, Object?> claim, http.Request request) {
    final body = _body(request);
    for (final field in const [
      'occurred_at',
      'location',
      'incident_type',
      'description',
      'police_case_number',
      'insurer_name',
      'policy_number',
    ]) {
      if (body.containsKey(field)) claim[field] = body[field];
    }
    return _answer(claim, 200);
  }

  /// Moves a claim, refusing Ready while the API says something is missing, and any status
  /// the API does not know, as the backend does.
  http.Response _move(Map<String, Object?> claim, http.Request request) {
    final wanted = _body(request)['status'];
    if (wanted == 'ready' && _list(claim, 'missing').isNotEmpty) {
      return _problem(
        409,
        'Conflict',
        'This claim is still missing ${_list(claim, 'missing').join(', ')}.',
      );
    }
    if (!const ['draft', 'ready', 'submitted', 'closed'].contains(wanted)) {
      return _problem(422, 'Unprocessable Entity', 'unknown status');
    }
    claim['status'] = wanted;
    return _answer(claim, 200);
  }

  Map<String, Object?> _body(http.Request request) =>
      jsonDecode(request.body) as Map<String, Object?>;

  List<Object?> _list(Map<String, Object?> claim, String name) =>
      claim[name]! as List<Object?>;

  http.Response _answer(Map<String, Object?> claim, int status) =>
      http.Response(
        jsonEncode(claim),
        status,
        headers: {'content-type': 'application/json'},
      );

  http.Response _problem(int status, String title, String detail) =>
      http.Response(
        jsonEncode({
          'type': 'about:blank',
          'title': title,
          'status': status,
          'detail': detail,
        }),
        status,
        headers: {'content-type': 'application/problem+json'},
      );

  http.Response _notFound() =>
      _problem(404, 'Not Found', 'no route for that request');
}
