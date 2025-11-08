import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BreakService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Break Start API
  Future<Map<String, dynamic>> breakEmployee() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.post(
        Uri.parse("$baseUrl/api/breaks/start"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        debugPrint("Status of break start: ${response.statusCode}");
        debugPrint("Body of the break start: ${response.body}");
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        debugPrint("Failed break start: ${response.statusCode} ${response.body}");
        throw Exception(
          "Failed break start: ${response.statusCode} ${response.body}",
        );
      }
    } catch (e) {
      debugPrint("Error during break start: $e");
      throw Exception("Error during break start: $e");
    }
  }

  // Break End API
  Future<Map<String, dynamic>> breakEndEmployee() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.post(
        Uri.parse("$baseUrl/api/breaks/end"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        debugPrint("Status of break end: ${response.statusCode}");
        debugPrint("Body of the break end: ${response.body}");
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        debugPrint("Failed break end: ${response.statusCode} ${response.body}");
        throw Exception(
          "Failed break end: ${response.statusCode} ${response.body}",
        );
      }
    } catch (e) {
      debugPrint("Error during break end: $e");
      throw Exception("Error during break end: $e");
    }
  }

  // Admin: Get All Breaks
  Future<List<Map<String, dynamic>>> getAllBreaks() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/breaks/admin/usage"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        debugPrint("Break Response: ${response.body}");
        final body = json.decode(response.body);
        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["data"]);
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Break Time Remaining API
  // Returns a Map {'used': <minutes>, 'remaining': <minutes>} for current user
  Future<Map<String, dynamic>> getUserRemainingBreakTimingMap() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/breaks/remaining"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body["success"] == true) {
          // Some APIs return used/remaining at root; handle both structures gracefully
          final used = body["used"] ?? body["usage"]?["used"];
          final remaining = body["remaining"] ?? body["usage"]?["remaining"];
          return {'used': used ?? 0, 'remaining': remaining ?? 0, 'raw': body};
        }
      }
      return {'used': 0, 'remaining': 0, 'raw': response.body};
    } catch (e) {
      return {'used': 0, 'remaining': 0, 'error': e.toString()};
    }
  }
}
