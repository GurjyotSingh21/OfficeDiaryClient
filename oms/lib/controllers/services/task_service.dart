import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TaskService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-934b.up.railway.app';

  //Common headers with Bearer token
  static Future<Map<String, String>> _getHeaders() async {
    final FlutterSecureStorage storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'jwt_token');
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

      //print("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);
      //print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to create task: ${responseBody['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      //print("Error creating task: $e");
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

      //print("My Task Status Code: ${response.statusCode}");
      //print("My Task Response Body: $responseBody");

      if (response.statusCode == 200 && responseBody["success"] == true) {
        return responseBody["data"] as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to fetch tasks: ${responseBody["message"] ?? "Unknown error"}",
        );
      }
    } catch (e) {
      //print("Error fetching tasks: $e");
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
    //print("All Task ${response.body}");
    return jsonDecode(response.body);
  }

  // Delete Task (By Admin)
  static Future<Map<String, dynamic>> deleteTask(String taskId) async {
    try {
      final headers = await _getHeaders();

      final response = await http.delete(
        Uri.parse("$baseUrl/api/tasks/$taskId"),
        headers: headers,
      );

      if (response.statusCode == 200) {
        // ✅ Success case
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        // ❌ Task not found
        return {"success": false, "message": "Task not found"};
      } else {
        // 🚨 Other errors
        return {
          "success": false,
          "message": "Failed to delete task (code: ${response.statusCode})",
          "details": jsonDecode(response.body),
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error deleting task: $e"};
    }
  }

  // Daily Log Submit by Employees
  static Future<Map<String, dynamic>> submitDailyLog(
    String taskId,
    String log,
  ) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse("$baseUrl/api/tasks/log"),
      headers: headers,
      body: jsonEncode({"taskId": taskId, "log": log}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      //print(response.statusCode);
      switch (response.statusCode) {
        case 400:
          throw Exception("taskId and log are required");
        case 401:
          throw Exception("Missing or invalid token");
        case 403:
          throw Exception("You are not allowed to submit logs for this task");
        case 404:
          throw Exception("Task not found");
        case 409:
          throw Exception("Log already submitted today");
        case 500:
          throw Exception("Internal server error");
        default:
          throw Exception("Failed to submit log: ${response.body}");
      }
    }
  }

  //Get daily Logs Admin & Employees
  static Future<List<Map<String, dynamic>>> fetchTaskLogs(String token) async {
    final url = Uri.parse("$baseUrl/api/tasks/logs");

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      //print('Log response: ${response.body}');

      if (data["success"] == true && data["logs"] != null) {
        return List<Map<String, dynamic>>.from(data["logs"]);
      } else {
        throw Exception("No logs found.");
      }
    } else {
      /*print(
        'Failed to fetch logs. Status: ${response.statusCode}, Body: ${response.body}',
      );*/
      throw Exception(
        "Failed to fetch logs. Status: ${response.statusCode}, Body: ${response.body}",
      );
    }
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

      //print("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200 && responseBody["task"] != null) {
        return responseBody["task"] as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to update task: ${responseBody["message"] ?? "Unknown error"}",
        );
      }
    } catch (e) {
      //print("Error updating task status: $e");
      rethrow;
    }
  }
}
