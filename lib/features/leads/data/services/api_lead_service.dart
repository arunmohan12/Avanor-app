import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../models/lead.dart';
import '../models/lead_page.dart';
import 'lead_service.dart';

final class ApiLeadService implements LeadService {
  ApiLeadService(this._client);

  final http.Client _client;

  @override
  Future<LeadPage> getLeads({required String token, required int page}) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/leads?page=$page');

    final response = await _client.get(uri, headers: _headers(token));

    final body = _decodeBody(response.body);

    if (_isSuccessful(response.statusCode)) {
      return LeadPage.fromJson(body);
    }

    throw ApiException(
      message: body['message'] as String? ?? 'Unable to load leads.',
      statusCode: response.statusCode,
    );
  }

  @override
  Future<Lead> getLead({required String token, required int id}) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/leads/$id');

    final response = await _client.get(uri, headers: _headers(token));

    final body = _decodeBody(response.body);

    if (_isSuccessful(response.statusCode)) {
      final data = body['data'];

      if (data is! Map) {
        throw const ApiException(message: 'Unexpected lead response.');
      }

      return Lead.fromJson(Map<String, dynamic>.from(data));
    }

    throw ApiException(
      message: body['message'] as String? ?? 'Unable to load lead.',
      statusCode: response.statusCode,
    );
  }

  Map<String, String> _headers(String token) {
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  bool _isSuccessful(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(body);

    if (decoded is! Map) {
      throw const ApiException(message: 'Unexpected response from server.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  @override
  Future<Lead> updateLead({
    required String token,
    required int id,
    required LeadStatus status,
    required String? message,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/leads/$id');

    final response = await _client.patch(
      uri,
      headers: {..._headers(token), 'Content-Type': 'application/json'},
      body: jsonEncode({'status': status.value, 'message': message}),
    );

    final body = _decodeBody(response.body);

    if (_isSuccessful(response.statusCode)) {
      final data = body['data'];

      if (data is! Map) {
        throw const ApiException(message: 'Unexpected lead response.');
      }

      return Lead.fromJson(Map<String, dynamic>.from(data));
    }

    throw ApiException(
      message: body['message']?.toString() ?? 'Unable to update lead.',
      statusCode: response.statusCode,
    );
  }
}
