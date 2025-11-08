import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/model/employee_model.dart';

class EmployeeListService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

  // Fetch all employees
  Future<List<Employee>> fetchEmployees() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) return [];

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/admin/employees'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic>? data = decoded['employees'] ?? decoded['data'];
        if (data == null) return [];

        return data.map((e) => Employee.fromJson(e)).toList();
      } else {
        throw Exception("Failed to fetch: ${response.body}");
      }
    } catch (e) {
      throw Exception("Error fetching Employee List: $e");
    }
  }

  Future<List<Employee>> fetchTeamEmployees(int teamId) async {
    final token = await _storage.read(key: 'jwt_token');
    print("Passed Team ID: $teamId");
    if (token == null) return [];
    final uri = Uri.parse(
      '$baseUrl/api/admin/employees/employees/team?teamId=$teamId',
    );

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      final responseBody = jsonDecode(response.body);
      print("Team Employee List: ${response.statusCode}");
      print("Team Employee List Response: $responseBody");

      if (response.statusCode == 200 && responseBody['success'] == true) {
        final decoded = jsonDecode(response.body);
        final List<dynamic>? data = decoded['employees'] ?? decoded['data'];
        if (data == null) return [];

        return data.map((e) => Employee.fromJson(e)).toList();
      } else {
        throw Exception(
          'Failed to fetch team employees: ${responseBody['message'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching team employees: $e');
    }
  }

  // Employee Details By id: username & role.
  Future<Employee> getEmployeeById(int userId) async {
    try {
      final token = await _storage.read(key: 'jwt_token');

      final response = await http.get(
        Uri.parse("$baseUrl/api/profile/$userId/username"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return Employee.fromJson(body);
      } else {
        final body = json.decode(response.body);
        throw Exception(body["message"] ?? "Failed to get employee info");
      }
    } catch (e) {
      throw Exception('Could not fetch employee info: $e');
    }
  }

  // Block employee
  Future<bool> blockEmployee(int userId) async {
    final token = await _storage.read(key: 'jwt_token');
    final response = await http.post(
      Uri.parse("$baseUrl/api/settings/employee/block/$userId"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final body = json.decode(response.body);
    if (response.statusCode == 200 && body["success"] == true) {
      return true;
    }
    throw Exception(body["message"] ?? "Failed to block employee");
  }

  // Unblock employee
  Future<bool> unblockEmployee(int userId) async {
    final token = await _storage.read(key: 'jwt_token');
    final response = await http.post(
      Uri.parse("$baseUrl/api/settings/employee/unblock/$userId"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final body = json.decode(response.body);
    if ((response.statusCode == 200 || response.statusCode == 201) &&
        body["success"] == true) {
      return true;
    }
    throw Exception(body["message"] ?? "Failed to unblock employee");
  }

  // Delete employee
  Future<bool> deleteEmployee(int userId) async {
    final token = await _storage.read(key: 'jwt_token');
    final response = await http.delete(
      Uri.parse("$baseUrl/api/settings/employee/$userId"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final body = json.decode(response.body);
    if (response.statusCode == 200 && body["success"] == true) {
      return true;
    }
    throw Exception(body["message"] ?? "Failed to delete employee");
  }
}
