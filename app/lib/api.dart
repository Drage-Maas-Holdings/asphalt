import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'claim.dart';

/// An error answer from the API, read from its RFC 9457 problem details, or a request that
/// never got an answer (status 0).
class ApiException implements Exception {
  const ApiException(this.status, this.title, [this.detail]);

  final int status;
  final String title;
  final String? detail;

  @override
  String toString() =>
      detail == null || detail!.isEmpty ? title : '$title: $detail';
}

/// Shows [error] in a snackbar. A request that got no answer shows its title, and an error
/// answer shows the API's detail when it has one.
void showApiError(BuildContext context, ApiException error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        error.status == 0 ? error.title : error.detail ?? error.toString(),
      ),
    ),
  );
}

/// The only code that talks to the backend. Widgets call its methods and never build URLs.
class ApiClient {
  ApiClient(this.baseUrl, {http.Client? client})
    : _client = client ?? http.Client();

  static const timeout = Duration(seconds: 10);

  final Uri baseUrl;
  final http.Client _client;

  Future<Claim> createClaim({
    required DateTime occurredAt,
    required String location,
    required String incidentType,
    String description = '',
  }) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'occurred_at': occurredAt.toUtc().toIso8601String(),
          'location': location,
          'incident_type': incidentType,
          'description': description,
        }),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  Future<Claim> getClaim(String id) async {
    final body = await _send(
      () => _client.get(baseUrl.resolve('/v1/claims/$id')),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  /// Replaces the claim's accident, police and insurer fields with those on [claim]. Build it
  /// with [Claim.copyWith] so the fields that did not change travel unchanged.
  Future<Claim> updateClaim(Claim claim) async {
    final body = await _send(
      () => _client.put(
        baseUrl.resolve('/v1/claims/${claim.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'occurred_at': claim.occurredAt.toUtc().toIso8601String(),
          'location': claim.location,
          'incident_type': claim.incidentType,
          'description': claim.description,
          'police_case_number': claim.policeCaseNumber,
          'insurer_name': claim.insurerName,
          'policy_number': claim.policyNumber,
        }),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  Future<Claim> addVehicle(
    String id, {
    required String registration,
    required String makeModel,
  }) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims/$id/vehicles'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'registration': registration,
          'make_model': makeModel,
        }),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  Future<Claim> addPerson(
    String id, {
    required String role,
    required String name,
    String phone = '',
  }) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims/$id/people'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'role': role, 'name': name, 'phone': phone}),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  Future<Claim> addDashcamRef(String id, {required String description}) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims/$id/dashcam'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'description': description}),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  /// Uploads a photograph's raw bytes, which the API judges by their first bytes.
  Future<Claim> addPhoto(String id, Uint8List bytes, String contentType) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims/$id/photos'),
        headers: {'Content-Type': contentType},
        body: bytes,
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  /// Downloads one photograph of a claim, for the app's thumbnails and the PDF.
  Future<Uint8List> photoBytes(String id, String photoId) async {
    final response = await _sendResponse(
      () => _client.get(baseUrl.resolve('/v1/claims/$id/photos/$photoId')),
    );
    return response.bodyBytes;
  }

  /// Moves the claim to [status], as `{"status": "ready"}`. The API refuses a change its
  /// rules do not allow, such as Ready while something is missing.
  Future<Claim> moveClaim(String id, String status) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  void close() => _client.close();

  /// Sends a request and turns a failed answer into an [ApiException], leaving a successful
  /// answer's bytes to the caller, which may be JSON or a photograph.
  Future<http.Response> _sendResponse(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on Exception catch (error) {
      throw ApiException(
        0,
        'The server could not be reached',
        error.toString(),
      );
    }
    if (response.statusCode >= 400) {
      final problem = _problemOf(response);
      throw ApiException(
        response.statusCode,
        problem['title'] as String? ?? 'HTTP ${response.statusCode}',
        problem['detail'] as String?,
      );
    }
    return response;
  }

  /// Reads an error answer's problem details. A body that is not JSON, such as a proxy's
  /// error page, has none, so the caller falls back to the status code.
  Map<String, Object?> _problemOf(http.Response response) {
    if (response.body.isEmpty) return const <String, Object?>{};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, Object?> ? decoded : const {};
    } on FormatException {
      return const <String, Object?>{};
    }
  }

  Future<Object?> _send(Future<http.Response> Function() request) async {
    final response = await _sendResponse(request);
    return response.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
  }
}
