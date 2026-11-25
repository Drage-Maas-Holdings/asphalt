import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:asphalt/api.dart';
import 'package:asphalt/claim.dart';

ApiClient clientFor(MockClientHandler handler) =>
    ApiClient(Uri.parse('https://api.test:8100'), client: MockClient(handler));

/// A claim as the API answers with it, for the tests that read one.
final createdClaim = {
  'id': '0123456789abcdef0123456789abcdef',
  'reference': 'AS-7K3QXM',
  'status': 'draft',
  'missing': [
    'a vehicle',
    'a driver',
    'an accident photograph',
    "the insurer's name",
    'the policy number',
  ],
  'occurred_at': '2026-11-20T06:15:00Z',
  'location': 'N1 Bellville off-ramp',
  'incident_type': 'collision',
  'description': '',
  'police_case_number': '',
  'insurer_name': '',
  'policy_number': '',
  'vehicles': <Object?>[],
  'people': <Object?>[],
  'dashcam_refs': <Object?>[],
  'photos': <Object?>[],
  'created_at': '2026-11-20T06:16:00Z',
  'updated_at': '2026-11-20T06:16:00Z',
};

void main() {
  test('createClaim posts the accident details to /v1/claims', () async {
    final api = clientFor((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'https://api.test:8100/v1/claims');
      expect(jsonDecode(request.body), {
        'occurred_at': '2026-11-20T06:15:00.000Z',
        'location': 'N1 Bellville off-ramp',
        'incident_type': 'collision',
        'description': '',
      });
      return http.Response(jsonEncode(createdClaim), 201);
    });
    final Claim claim = await api.createClaim(
      occurredAt: DateTime.utc(2026, 11, 20, 6, 15),
      location: 'N1 Bellville off-ramp',
      incidentType: 'collision',
    );
    expect(claim.reference, 'AS-7K3QXM');
    expect(claim.status, 'draft');
  });

  test('getClaim on an unknown id throws a 404 ApiException', () async {
    final api = clientFor((request) async {
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'https://api.test:8100/v1/claims/0123456789abcdef0123456789abcdef',
      );
      return http.Response(
        jsonEncode({
          'type': 'about:blank',
          'title': 'Not Found',
          'status': 404,
          'detail': 'claim not found',
        }),
        404,
        headers: {'content-type': 'application/problem+json'},
      );
    });
    await expectLater(
      api.getClaim('0123456789abcdef0123456789abcdef'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
    );
  });

  test('addPhoto sends the bytes with their content type', () async {
    final api = clientFor((request) async {
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        'https://api.test:8100/v1/claims/abc/photos',
      );
      expect(request.headers['Content-Type'], 'image/jpeg');
      expect(request.bodyBytes, [255, 216, 255]);
      return http.Response(
        jsonEncode({
          ...createdClaim,
          'photos': [
            {
              'id': 'photo-1',
              'content_type': 'image/jpeg',
              'added_at': '2026-11-20T06:17:00Z',
            },
          ],
        }),
        201,
      );
    });
    final Claim claim = await api.addPhoto(
      'abc',
      Uint8List.fromList([255, 216, 255]),
      'image/jpeg',
    );
    expect(claim.photos, hasLength(1));
    expect(claim.photos.single.contentType, 'image/jpeg');
  });

  test(
    'an error answer that is not JSON is an ApiException with the status',
    () async {
      final api = clientFor(
        (request) async => http.Response(
          '<html>Bad Gateway</html>',
          502,
          headers: {'content-type': 'text/html'},
        ),
      );
      await expectLater(
        api.getClaim('0123456789abcdef0123456789abcdef'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.status, 'status', 502)
              .having((e) => e.title, 'title', 'HTTP 502'),
        ),
      );
    },
  );

  test('a request that fails before an answer is status 0', () async {
    final api = clientFor(
      (request) async => throw http.ClientException('connection refused'),
    );
    await expectLater(
      api.getClaim('0123456789abcdef0123456789abcdef'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 0)),
    );
  });
}
