import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TaskService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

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

  //Create Task Api
  static Future<Map<String, dynamic>> createTask(
    Map<String, dynamic> taskData,
  ) async {
    final headers = await getHeaders();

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
  static Future<Map<String, dynamic>> getMyTasks(String projectId) async {
    final headers = await getHeaders();
    final uri = Uri.parse("$baseUrl/api/tasks?projectId=$projectId");

    try {
      final response = await http.get(uri, headers: headers);
      final responseBody = jsonDecode(response.body);

      debugPrint("My Task Status Code: ${response.statusCode}");
      debugPrint("My Task Response Body: $responseBody");

      if (response.statusCode == 200 && responseBody["success"] == true) {
        return responseBody["data"] as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to fetch tasks: ${responseBody["message"] ?? "Unknown error"}",
        );
      }
    } catch (e) {
      debugPrint("Error fetching tasks: $e");
      rethrow;
    }
  }

  //Admin: Get All Tasks Api
  static Future<Map<String, dynamic>> getAllTasks(String projectId) async {
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse("$baseUrl/api/tasks/all?projectId=$projectId"),
      headers: headers,
    );
    debugPrint("All Task ${response.body}");
    return jsonDecode(response.body);
  }

  // Delete Task (By Admin)
  static Future<Map<String, dynamic>> deleteTask(String taskId) async {
    try {
      final headers = await getHeaders();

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

  // Upload image for logs
  static Future<Map<String, dynamic>> uploadLogsImage(XFile file) async {
    final headers = await getHeaders(isMultipart: true);
    final uri = Uri.parse("$baseUrl/api/tasks/upload-image");

    final mimeType = lookupMimeType(file.path);
    final fileSize = await file.length();
    if (mimeType != 'image/jpeg' &&
        mimeType != 'image/png' &&
        fileSize > 2 * 1024 * 1024) {
      throw Exception('Only JPG and PNG files under 2MB are allowed');
    }

    final request = http.MultipartRequest("POST", uri)
      ..headers.addAll(headers)
      ..files.add(
        await http.MultipartFile.fromPath(
          'image',
          file.path,
          contentType: MediaType.parse(mimeType!),
        ),
      );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    debugPrint("Log Image UPLOAD RESPONSE: ${response.statusCode}");
    debugPrint("Log Image UPLOAD MESSAGE: $responseBody");

    if (response.statusCode == 200) {
      final data = jsonDecode(responseBody);
      return {"url": data["imageUrl"]};
    } else {
      throw Exception("Failed to upload profile pic: $responseBody");
    }
  }

  static Future<Map<String, dynamic>> submitDailyLog({
    required String taskId,
    required String log,
    required String projectId,
    required double hoursWorked,
    required List<Map<String, dynamic>> imagesWithGPS, // must include imageUrl
  }) async {
    final headers = await getHeaders(); // includes auth token
    final uri = Uri.parse("$baseUrl/api/tasks/log");

    final body = {
      "taskId": taskId,
      "log": log,
      "hoursWorked": hoursWorked,
      "photos": imagesWithGPS
          .map(
            (img) => {
              "imageUrl": img["imageUrl"],
              "latitude": img["latitude"],
              "longitude": img["longitude"],
              "capturedAt": img["capturedAt"],
            },
          )
          .toList(),
    };

    final response = await http.post(
      uri,
      headers: {...headers, "Content-Type": "application/json"},
      body: jsonEncode(body),
    );
    debugPrint("Log Submit Response Status Code: ${response.statusCode}");
    debugPrint("Log Submit Response Body: ${response.body}");
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      switch (response.statusCode) {
        case 400:
          throw Exception("Missing required fields");
        case 401:
          throw Exception("Unauthorized");
        case 403:
          throw Exception("Forbidden");
        case 404:
          throw Exception("Task not found");
        case 500:
          throw Exception("Server error");
        default:
          throw Exception("Failed: ${response.body}");
      }
    }
  }

  //Get daily Logs Admin & Employees
  static Future<List<Map<String, dynamic>>> fetchTaskLogs(
    String token,
    String projectId,
  ) async {
    final url = Uri.parse("$baseUrl/api/tasks/logs?projectId=$projectId");

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $token", // ✅ Required header
      },
    );

    debugPrint('Log response: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["success"] == true && data["logs"] is List) {
        return List<Map<String, dynamic>>.from(data["logs"]);
      } else {
        throw Exception("Unexpected response format or no logs found.");
      }
    } else {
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
    final headers = await getHeaders();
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
