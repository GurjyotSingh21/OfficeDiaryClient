import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BreakService {
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  //Break Start Api
  Future<Map<String, dynamic>> breakEmployee() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");
      final response = await http.post(
        Uri.parse("$baseUrl/api/breaks/start"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        print("Status of break start: ${response.statusCode}");
        print("Body of the break start: ${response.body}");
        return json.decode(response.body);
      } else {
        throw Exception("Failed: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during break start: $e");
    }
  }

  //Break End Api
  Future<Map<String, dynamic>> breakEndEmployee() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");
      final response = await http.post(
        Uri.parse("$baseUrl/api/breaks/end"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        print("Status of break end: ${response.statusCode}");
        print("Body of the break end: ${response.body}");
        return json.decode(response.body);
      } else {
        throw Exception("Failed: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during break end: $e");
    }
  }

  //Get All Breaks Api
  Future<List<Map<String, dynamic>>> getAllBreaks() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");

      final response = await http.get(
        Uri.parse("$baseUrl/api/breaks/admin/usage"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        print("The getAllBreaks response body: $body");

        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["usage"]);
        }
      }
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");
      return [];
    } catch (e) {
      print("Error fetching employees: $e");
      return [];
    }
  }

  //Break Time Remaining Api
  Future<List<Map<String, dynamic>>> getUserRemainingBreakTiming() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");

      final response = await http.get(
        Uri.parse("$baseUrl/api/breaks/remaining"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        print("The getUserRemainingBreakTiming response body: $body");

        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["usage"]);
        }
      }
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");
      return [];
    } catch (e) {
      print("Error fetching remaining break timing: $e");
      return [];
    }
  }
}
