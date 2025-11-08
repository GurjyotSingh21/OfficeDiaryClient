import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class BaseApiService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String> getToken() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) {
      throw ApiException('Authentication token not found');
    }
    return token;
  }

  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> getRequest(String endpoint) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.get(uri, headers: headers);
      _handleResponseErrors(response);
      return response;
    } on SocketException {
      throw ApiException('Network error: Unable to reach the server');
    }
  }

  Future<http.Response> postRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      _handleResponseErrors(response);
      return response;
    } on SocketException {
      throw ApiException('Network error: Unable to reach the server');
    }
  }

  Future<http.Response> patchRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.patch(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      _handleResponseErrors(response);
      return response;
    } on SocketException {
      throw ApiException('Network error: Unable to reach the server');
    }
  }

  Future<http.Response> deleteRequest(String endpoint) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.delete(uri, headers: headers);
      _handleResponseErrors(response);
      return response;
    } on SocketException {
      throw ApiException('Network error: Unable to reach the server');
    }
  }

  void _handleResponseErrors(http.Response response) {
    if (response.statusCode == 401) {
      throw ApiException('Unauthorized: Invalid or expired token');
    }
    if (response.statusCode >= 400) {
      throw ApiException('Error ${response.statusCode}: ${response.body}');
    }
  }
}
