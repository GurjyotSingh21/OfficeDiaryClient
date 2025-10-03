import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/controllers/router/go_router.dart';

class LeaveService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-934b.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final auth = AppGoRouter.authNotifier;
  late final String userId;
  late final String emailId;

  LeaveService() {
    print("The LeaveService Starts");
    userId = auth.user?['id'].toString() ?? '';
    emailId = auth.user?['email'].toString() ?? '';
  }

  Future<List<Map<String, dynamic>>?> getLeaveByEmpId() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("Email of user $userId is ${auth.user?['email']}");
      final url = Uri.parse("$baseUrl/api/leaves/$userId");

      final uri = url.replace(
        queryParameters: {'email': auth.user?['email'] ?? ''},
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        print("Body of leave ${body["leave"]}");

        if (body["leave"] != null && body["leave"] is List) {
          return List<Map<String, dynamic>>.from(body["leave"]);
        }
      }
      return null;
    } catch (e) {
      print("Error fetching leave: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getAllEmpLeaves() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      print("The JWT Token in getAllEmpLeaves: $token");
      // Create a GET request with a body
      final uri = Uri.parse("$baseUrl/api/leaves/");
      final request = http.Request('GET', uri);

      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Add the body
      request.body = json.encode({"role": "admin"});

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Status Code: ${response.statusCode}");
      print("Response Body of AllEmpLeaves: ${response.body}");

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        if (body["leaves"] != null) {
          return List<Map<String, dynamic>>.from(body["leaves"]);
        }
        if (body is List) {
          return List<Map<String, dynamic>>.from(body);
        }
      }
      return [];
    } catch (e) {
      print("Error fetching leaves: $e");
      return [];
    }
  }

  /// Admin update leave status
  Future<Map<String, dynamic>> updateLeaveStatus(
    String leaveId,
    String status,
  ) async {
    final url = Uri.parse("$baseUrl/api/leaves/statusapproved/$leaveId");
    final token = await _storage.read(key: 'jwt_token');
    final response = await http.patch(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"status": status}),
    );

    if (response.statusCode == 200) {
      print("Leave Status Update: ${response.body}");
      return jsonDecode(response.body);
    } else {
      print(
        "Leave Status Update Failed: ${response.statusCode} ${response.body}",
      );
      throw Exception(
        "Failed to update leave status: ${response.statusCode} ${response.body}",
      );
    }
  }

  ///Admin delete leave
  Future<Map<String, dynamic>> deleteLeave(String leaveId) async {
    print(leaveId);
    final url = Uri.parse("$baseUrl/api/leaves/delete/$leaveId");
    final token = await _storage.read(key: 'jwt_token');

    final response = await http.delete(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      print("Delete leave response: ${response.body}");
      return jsonDecode(response.body);
    } else {
      print("Delete leave exception: ${response.statusCode} ${response.body}");
      throw Exception(
        "Failed to delete leave: ${response.statusCode} ${response.body}",
      );
    }
  }
}
