import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../network/api_exception.dart';

final class DeviceTokenApiService {
  DeviceTokenApiService(this._client);

  final http.Client _client;

  Future<void> register({
    required String accessToken,
    required String fcmToken,
    required String platform,
  }) async {
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}/device-tokens'),
      headers: _headers(accessToken),
      body: jsonEncode({'token': fcmToken, 'platform': platform}),
    );

    if (_isSuccessful(response.statusCode)) {
      return;
    }

    final body = _decodeBody(response.body);

    throw ApiException(
      message: body['message']?.toString() ?? 'Unable to register device.',
      statusCode: response.statusCode,
    );
  }

  Future<void> unregister({
    required String accessToken,
    required String fcmToken,
  }) async {
    final response = await _client.delete(
      Uri.parse('${AppConfig.apiBaseUrl}/device-tokens'),
      headers: _headers(accessToken),
      body: jsonEncode({'token': fcmToken}),
    );

    if (_isSuccessful(response.statusCode)) {
      return;
    }

    final body = _decodeBody(response.body);

    throw ApiException(
      message: body['message']?.toString() ?? 'Unable to remove device.',
      statusCode: response.statusCode,
    );
  }

  Map<String, String> _headers(String accessToken) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
    };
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
      return <String, dynamic>{};
    }

    return Map<String, dynamic>.from(decoded);
  }
}
