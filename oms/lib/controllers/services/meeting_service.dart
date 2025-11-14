import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MeetingService {
  final String baseUrl =
      "https://omsshopcarddserver-production-3962.up.railway.app/api";

  /// Common headers with Bearer token
  static Future<Map<String, String>> getHeaders({
    bool isMultipart = false,
  }) async {
    final FlutterSecureStorage storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'jwt_token');

    if (token == null || token.isEmpty) {
      throw Exception("Missing JWT token");
    }

    return {
      "Authorization": "Bearer $token",
      if (!isMultipart) "Content-Type": "application/json",
    };
  }

  /// Create a new meeting and return meeting details
  Future<Map<String, dynamic>> createMeeting({
    String? hostId,
    String? title,
  }) async {
    final url = Uri.parse('$baseUrl/meetings/meetings/create-meeting');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'hostId': hostId,
          'title': title ?? 'Untitled Meeting',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'meetingLink': data['meetingLink'],
          'meetingId': data['meetingId'],
          'title': data['title'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to create meeting. Please try again.',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// 🔹 Join an existing meeting
  Future<Map<String, dynamic>> joinMeeting({
    required String meetingId,
    required String userId,
  }) async {
    final url = Uri.parse('$baseUrl/meetings/meetings/$meetingId/join');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return {'success': true, 'data': data['data']};
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Meeting not found. Please check the meeting ID.',
        };
      } else {
        return {
          'success': false,
          'message': 'Server error. Unable to join meeting.',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
