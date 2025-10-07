import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Employee {
  final int id;
  final String name;
  final String? imageUrl;

  Employee({required this.id, required this.name, this.imageUrl});

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      imageUrl: json['profilepic'],
    );
  }
}

class EmployeeInfo {
  final String name;
  final String role;

  EmployeeInfo({required this.name, required this.role});

  factory EmployeeInfo.fromJson(Map<String, dynamic> json) {
    return EmployeeInfo(name: json['name'], role: json['role']);
  }
}

class EmployeeListService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String baseUrl =
      'https://omsshopcarddserver-production-934b.up.railway.app';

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

  //Employee Details By id: username & role.
  Future<EmployeeInfo> getEmployeeById(int userId) async {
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
        print("Employee of id $userId is:$body");
        // Extract username string from map
        return EmployeeInfo.fromJson(body);
      } else {
        final body = json.decode(response.body);
        throw Exception(body["message"] ?? "Failed to get Username");
      }
    } catch (e) {
      throw Exception('Could not fetch employee username');
    }
  }

  //Block employee API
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
    print("Block Employee response $body");
    if (response.statusCode == 200 && body["success"] == true) {
      return true;
    }
    throw Exception(body["message"] ?? "Failed to block employee");
  }

  //Unblock employee API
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
    print("Unblock Employee response $body");
    if (response.statusCode == 201 && body["success"] == true) {
      return true;
    }
    throw Exception(body["message"] ?? "Failed to unblock employee");
  }

  //Delete employee API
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
    print("Delete Employee response $body");
    if (response.statusCode == 200 && body["success"] == true) {
      return true;
    }
    print("Delete Employee response $body");
    throw Exception(body["message"] ?? "Failed to delete employee");
  }
}
