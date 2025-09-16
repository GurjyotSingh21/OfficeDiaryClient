import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TaskService {
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';

  //Common headers with Bearer token
  static Future<Map<String, String>> _getHeaders() async {
    final FlutterSecureStorage _storage = const FlutterSecureStorage();
    final token = await _storage.read(key: 'jwt_token');
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  //Create Task Api
  static Future<Map<String, dynamic>> createTask(
    Map<String, dynamic> taskData,
  ) async {
    final headers = await _getHeaders();

    final uri = Uri.parse("$baseUrl/api/tasks");

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(taskData),
      );

      print("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to create task: ${responseBody['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      print("Error creating task: $e");
      rethrow;
    }
  }

  //Get My Tasks (Grouped) Api
  static Future<Map<String, dynamic>> getMyTasks() async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/tasks");

    try {
      final response = await http.get(uri, headers: headers);
      final responseBody = jsonDecode(response.body);

      print("Status Code: ${response.statusCode}");
      print("Response Body: $responseBody");

      if (response.statusCode == 200 && responseBody["success"] == true) {
        return responseBody["data"] as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to fetch tasks: ${responseBody["message"] ?? "Unknown error"}",
        );
      }
    } catch (e) {
      print("Error fetching tasks: $e");
      rethrow;
    }
  }

  //Admin: Get All Tasks Api
  static Future<Map<String, dynamic>> getAllTasks() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse("$baseUrl/api/tasks/all"),
      headers: headers,
    );

    return jsonDecode(response.body);
  }

  //Update Task Status Api
  static Future<Map<String, dynamic>> updateTaskStatus(
    int taskId,
    String status,
  ) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/tasks/status");

    try {
      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode({"taskId": taskId, "status": status}),
      );

      print("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200 && responseBody["task"] != null) {
        return responseBody["task"] as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to update task: ${responseBody["message"] ?? "Unknown error"}",
        );
      }
    } catch (e) {
      print("Error updating task status: $e");
      rethrow;
    }
  }

  // 🔧 5. Submit Daily Log
  static Future<Map<String, dynamic>> submitDailyLog(
    int taskId,
    String log,
  ) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse("$baseUrl/api/tasks/log"),
      headers: headers,
      body: jsonEncode({"taskId": taskId, "log": log}),
    );

    return jsonDecode(response.body);
  }

  // 🔧 6. Get To-Do Tasks
  static Future<Map<String, dynamic>> getTodoTasks() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse("$baseUrl/api/tasks/todo"),
      headers: headers,
    );

    return jsonDecode(response.body);
  }

  // 🔧 7. Get In-Progress Tasks
  static Future<Map<String, dynamic>> getInProgressTasks() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse("$baseUrl/api/tasks/in-progress"),
      headers: headers,
    );

    return jsonDecode(response.body);
  }

  // 🔧 8. Get Completed Tasks
  static Future<Map<String, dynamic>> getCompletedTasks() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse("$baseUrl/api/tasks/completed"),
      headers: headers,
    );

    return jsonDecode(response.body);
  }
}
