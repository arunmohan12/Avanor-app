import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../models/auth_session.dart';
import 'auth_service.dart';

final class ApiAuthService implements AuthService {
  ApiAuthService(this._client);

  final http.Client _client;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/login');

    final response = await _client.post(
      uri,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = _decodeBody(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuthSession.fromJson(body);
    }

    throw ApiException(
      message: body['message'] as String? ?? 'Unable to sign in.',
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(body);

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(message: 'Unexpected response from server.');
    }

    return decoded;
  }
}
