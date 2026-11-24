import 'dart:convert';

import 'package:http/http.dart' as http;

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
  }) async {
    final body = await _send(
      () => _client.post(
        baseUrl.resolve('/v1/claims'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'occurred_at': occurredAt.toUtc().toIso8601String(),
          'location': location,
          'incident_type': incidentType,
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

  Future<Claim> updateClaim(
    String id, {
    required DateTime occurredAt,
    required String location,
    required String incidentType,
    String description = '',
    String policeCaseNumber = '',
    String insurerName = '',
    String policyNumber = '',
  }) async {
    final body = await _send(
      () => _client.put(
        baseUrl.resolve('/v1/claims/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'occurred_at': occurredAt.toUtc().toIso8601String(),
          'location': location,
          'incident_type': incidentType,
          'description': description,
          'police_case_number': policeCaseNumber,
          'insurer_name': insurerName,
          'policy_number': policyNumber,
        }),
      ),
    );
    return Claim.fromJson(body! as Map<String, Object?>);
  }

  void close() => _client.close();

  Future<Object?> _send(Future<http.Response> Function() request) async {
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
    final decoded = response.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 400) {
      final problem = decoded is Map<String, Object?>
          ? decoded
          : const <String, Object?>{};
      throw ApiException(
        response.statusCode,
        problem['title'] as String? ?? 'HTTP ${response.statusCode}',
        problem['detail'] as String?,
      );
    }
    return decoded;
  }
}
