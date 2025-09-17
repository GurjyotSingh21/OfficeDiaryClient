import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AttendanceService {
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  //Clock-In Api
  Future<Map<String, dynamic>> clockIn() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");

      final response = await http.post(
        Uri.parse("$baseUrl/api/attendance/check-in"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: json.encode({
          "timestamp": DateTime.now().toUtc().toIso8601String(),
        }),
      );

      if (response.statusCode == 201) {
        print("Status: ${response.statusCode}");
        print("Body: ${response.body}");
        return json.decode(response.body);
      } else {
        print("Status: ${response.statusCode}");
        print("Body: ${response.body}");
        throw Exception("Failed: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during clock-in: $e");
    }
  }

  //Clocked-In status
  Future<List<Map<String, dynamic>>> getClockedInEmployees() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");

      final response = await http.get(
        Uri.parse("$baseUrl/api/settings/clocked-in"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        print("The getClockedInEmployees response body: $body");

        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["data"]);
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

  //Clocked-Out Status
  Future<List<Map<String, dynamic>>> getClockedOutEmployees() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      // print("Using token: $token");

      final response = await http.get(
        Uri.parse('$baseUrl/api/settings/clocked-out'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        // print("Status: ${response.statusCode}");
        // print("Body: ${response.body}");
        final body = json.decode(response.body);
        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["data"]);
        }
      }
      // print("Status: ${response.statusCode}");
      // print("Body: ${response.body}");
      return [];
    } catch (e) {
      print("Error fetching employees: $e");
      return [];
    }
  }

  //Clock-Out Api
  Future<Map<String, dynamic>> clockOut() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");

      final response = await http.post(
        Uri.parse("$baseUrl/api/attendance/check-out"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: json.encode({
          "timestamp": DateTime.now().toUtc().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        // print("Status: ${response.statusCode}");
        // print("Body: ${response.body}");
        throw Exception("Failed: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during clock-out: $e");
    }
  }

  //Not-clockedIn status
  Future<List<Map<String, dynamic>>> getNotClockedInEmployees() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");

      final response = await http.get(
        Uri.parse('$baseUrl/api/settings/not-clocked-in'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("The getNotClockedInEmployees response body: $data");
        if (data["success"] == true && data["data"] is List) {
          return List<Map<String, dynamic>>.from(data["data"]);
        }
        return [];
      } else {
        throw Exception("Failed: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching not clocked in employees: $e");
      return [];
    }
  }
}
