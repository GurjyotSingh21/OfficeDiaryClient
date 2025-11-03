import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OvertimeService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  //Admin Overtime IN
  Future<Map<String, dynamic>> getOvertimeIn() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/attendance/admin/overtime-in"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed to fetch overtime-in data: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during getAdminOvertimeIn: $e");
    }
  }

  //Admin Overtime OUT
  Future<Map<String, dynamic>> getOvertimeOut() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/attendance/admin/overtime-out"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed to fetch overtime-out data: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during getAdminOvertimeOut: $e");
    }
  }

  // ✅ Start Overtime
  Future<Map<String, dynamic>> startOvertime() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.post(
        Uri.parse("$baseUrl/api/attendance/start-overtime"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("Overtime IN success:${response.body} ");
        return json.decode(response.body);
      } else {
        debugPrint("Overtime IN failed:${response.body} ");
        throw Exception("Failed to start overtime: ${response.body}");
      }
    } catch (e) {
      debugPrint("Overtime IN Exception ");
      throw Exception("Error during startOvertime: $e");
    }
  }

  // ✅ End Overtime
  Future<Map<String, dynamic>> endOvertime() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.post(
        Uri.parse("$baseUrl/api/attendance/end-overtime"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("Overtime OUT:${response.body} ");
        return json.decode(response.body);
      } else {
        debugPrint("Overtime OUT failed:${response.body} ");
        throw Exception("Failed to end overtime: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during endOvertime: $e");
    }
  }

  // ✅ Get My Overtime Summary
  Future<List<dynamic>> getMyOvertimeSummary() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/attendance/my-overtime-summary"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint("Overtime Summary: $data");
        return data["logs"] ?? [];
      } else {
        throw Exception("Failed to fetch overtime summary: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during getMyOvertimeSummary: $e");
    }
  }

  // ✅ Get Overtime Timer
  Future<Map<String, dynamic>> getOvertimeTimer() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/attendance/overtime-timer"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        debugPrint("Overtime timer:${response.body} ");
        return json.decode(response.body);
      } else {
        throw Exception("Failed to fetch overtime timer: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during getOvertimeTimer: $e");
    }
  }

  // ✅ Get Overtime Status
  Future<Map<String, dynamic>> getOvertimeStatus() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("$baseUrl/api/attendance/overtime-status"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        debugPrint("Overtime Status:${response.body} ");
        return json.decode(response.body);
      } else {
        throw Exception("Failed to fetch overtime status: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error during getOvertimeStatus: $e");
    }
  }
}
