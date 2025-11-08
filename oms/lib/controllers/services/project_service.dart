import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProjectService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app/api';

  //Common headers with Bearer token
  static Future<Map<String, String>> getHeaders({
    bool isMultipart = false,
  }) async {
    final FlutterSecureStorage storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'jwt_token');

    return {
      "Authorization": "Bearer $token",
      if (!isMultipart) "Content-Type": "application/json",
    };
  }

  ///create project
  Future<Map<String, dynamic>> createProject({
    required String projectName,
    required String createdBy,
    required String priority,
    required String category,
    required int teamId,
    String? description,
    String? startDate,
    String? teamName,
    String? status,
  }) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl/admin/employees/projects/create');

      final body = {
        "project_name": projectName,
        "start_date":
            startDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
        "created_by": createdBy,
        "priority": priority,
        "category": category,
        "team_id": teamId,
        if (description != null) "description": description,
        if (teamName != null) "team_name": teamName,
        "status": status ?? "Active",
      };

      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      final responseBody = jsonDecode(response.body);
      debugPrint("Create Project Status Code: ${response.statusCode}");
      debugPrint("Response Body: $responseBody");

      if (response.statusCode == 200) {
        return {"success": true, ...responseBody};
      } else if (response.statusCode == 403) {
        return {
          "success": false,
          "message": "You do not have permission to create a project.",
        };
      } else if (response.statusCode == 404) {
        return {
          "success": false,
          "message": "Required data not found (e.g. team or user).",
        };
      } else {
        return {
          "success": false,
          "message": "Project creation failed (code: ${response.statusCode})",
          "details": responseBody,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error creating project: $e"};
    }
  }

  ///Fetch project admin
  Future<Map<String, dynamic>> fetchAllProjects() async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl/admin/employees/projects/all');

      final response = await http.get(uri, headers: headers);
      final responseBody = jsonDecode(response.body);

      debugPrint("Fetch Projects Status Code: ${response.statusCode}");
      debugPrint("Response Body: $responseBody");

      if (response.statusCode == 200 && responseBody['success'] == true) {
        return {
          "success": true,
          "projects": List<Map<String, dynamic>>.from(responseBody['projects']),
        };
      } else {
        return {
          "success": false,
          "message": "Failed to fetch projects",
          "details": responseBody,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error fetching projects: $e"};
    }
  }

  /// Fetches all projects assigned to the authenticated employee's team(s)
  Future<Map<String, dynamic>> fetchMyProjects() async {
    try {
      // Retrieve JWT token from secure storage
      final headers = await getHeaders();

      final uri = Uri.parse('$baseUrl/admin/employees/projects/my');
      final response = await http.get(uri, headers: headers);

      final responseBody = jsonDecode(response.body);
      print("Fetch My Projects Status Code: ${response.statusCode}");
      print("Response Body: $responseBody");

      if (response.statusCode == 200 && responseBody['success'] == true) {
        return {
          "success": true,
          "projects": List<Map<String, dynamic>>.from(responseBody['projects']),
        };
      } else {
        return {
          "success": false,
          "message": responseBody['message'] ?? 'Failed to fetch projects',
          "details": responseBody,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error fetching projects: $e"};
    }
  }

  /// Deletes a project by its ID (admin-level roles only)
  Future<Map<String, dynamic>> deleteProjectById(String projectId) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse('$baseUrl/admin/employees/projects/$projectId');
      final response = await http.delete(uri, headers: headers);

      final responseBody = jsonDecode(response.body);
      print("Delete Project Status Code: ${response.statusCode}");
      print("Response Body: $responseBody");

      if (response.statusCode == 200 && responseBody['success'] == true) {
        return {
          "success": true,
          "message": responseBody['message'],
          "deletedProject": responseBody['deletedProject'],
        };
      } else {
        return {
          "success": false,
          "message": responseBody['message'] ?? 'Failed to delete project',
          "statusCode": response.statusCode,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error deleting project: $e"};
    }
  }
}
