import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_exception.dart';

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = 'https://dev.codeunion.kz'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: queryParameters?.isNotEmpty == true
          ? queryParameters
          : null,
    );

    final response = await _client.get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AppException(
        'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    final body = json.decode(response.body);
    if (body is! Map<String, dynamic>) {
      throw const AppException('Unexpected response format');
    }

    return body;
  }
}
