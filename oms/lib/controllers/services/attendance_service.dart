import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AttendanceService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-934b.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  //Clock-In Api
  Future<Map<String, dynamic>> clockIn() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      debugPrint("Using token: $token");

      final response = await http.post(
        Uri.parse("$baseUrl/api/attendance/check-in"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: json.encode({
          "timestamp": DateTime.now().toLocal().toIso8601String(),
        }),
      );

      if (response.statusCode == 201) {
        debugPrint("Status: ${response.statusCode}");
        debugPrint("Body: ${response.body}");
        return json.decode(response.body);
      } else {
        debugPrint("Status: ${response.statusCode}");
        debugPrint("Body: ${response.body}");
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
      debugPrint("Using token: $token");

      final response = await http.get(
        Uri.parse("$baseUrl/api/settings/clocked-in"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        debugPrint("The getClockedInEmployees response body: $body");

        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["data"]);
        }
      }
      debugPrint("Status: ${response.statusCode}");
      debugPrint("Body: ${response.body}");
      return [];
    } catch (e) {
      debugPrint("Error fetching employees: $e");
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
        final body = json.decode(response.body);
        debugPrint("The getClockedOutEmployees response body: $body");
        if (body["success"] == true) {
          return List<Map<String, dynamic>>.from(body["data"]);
        }
      }
      // print("Status: ${response.statusCode}");
      // print("Body: ${response.body}");
      return [];
    } catch (e) {
      debugPrint("Error fetching employees: $e");
      return [];
    }
  }

  //Clock-Out Api
  Future<Map<String, dynamic>> clockOut() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      debugPrint("Using token: $token");

      final url = "$baseUrl/api/attendance/check-out";
      final timestamp = DateTime.now().toLocal().toIso8601String();
      debugPrint("Calling clock-out endpoint: $url");
      debugPrint("Payload: {timestamp: $timestamp}");

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: json.encode({"timestamp": timestamp}),
      );

      debugPrint("Clock-out response status: ${response.statusCode}");
      debugPrint("Clock-out response body: ${response.body}");

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("Exception in clockOut(): $e");
      throw Exception("Error during clock-out: $e");
    }
  }

  //Not-clockedIn status
  Future<List<Map<String, dynamic>>> getNotClockedInEmployees() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      debugPrint("Using token: $token");

      final response = await http.get(
        Uri.parse('$baseUrl/api/settings/not-clocked-in'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("The getNotClockedInEmployees response body: $data");
        if (data["success"] == true && data["data"] is List) {
          return List<Map<String, dynamic>>.from(data["data"]);
        }
        return [];
      } else {
        throw Exception("Failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching not clocked in employees: $e");
      return [];
    }
  }

  //Offline Employees status
  Future<List<Map<String, dynamic>>> getOfflineEmployees(String period) async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      debugPrint("Using token: $token");

      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/attendance/admin/offline-time-summary?period=$period',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("The getOfflineEmployees response body: $data");
        if (data["logs"] is List) {
          return List<Map<String, dynamic>>.from(data["logs"]);
        }
        return [];
      } else {
        throw Exception("Failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching Offline employees: $e");
      return [];
    }
  }

  //Get Today's Employee Attendance Status
  Future<Map<String, dynamic>> getTodayStatus() async {
    final token = await _storage.read(key: 'jwt_token');

    final response = await http.get(
      Uri.parse('$baseUrl/api/attendance/status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      debugPrint("Get Today Attendance: $data");
      return data;
    } else {
      debugPrint(
        "Failed to fetch today's attendance: ${response.statusCode}, ${response.body}",
      );
      throw Exception(
        "Failed to fetch today's attendance: ${response.statusCode}, ${response.body}",
      );
    }
  }

  //Get Employee Attendance summary
  Future<List<Map<String, dynamic>>> getAttendanceSummary() async {
    final token = await _storage.read(key: 'jwt_token');

    final response = await http.get(
      Uri.parse('$baseUrl/api/attendance/daily-summary'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final records = data['records'] as List<dynamic>;
      debugPrint("Attendance Summary: $records");

      // Ensure each record is a Map<String, dynamic>
      return records.map((record) => record as Map<String, dynamic>).toList();
    } else if (response.statusCode == 401) {
      throw Exception("Unauthorized: Missing or invalid token");
    } else if (response.statusCode == 404) {
      throw Exception("Not Found: No attendance data available");
    } else {
      debugPrint(
        "Failed to fetch attendance summary: ${response.statusCode}, ${response.body}",
      );
      throw Exception(
        "Failed to fetch attendance summary: ${response.statusCode}",
      );
    }
  }

  //get Employees Worked Hours (Employee Side)
  Future<Map<String, dynamic>> getEmployeeWorkedHours() async {
    final token = await _storage.read(key: 'jwt_token');

    final response = await http.get(
      Uri.parse('$baseUrl/api/attendance/timer'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['running']) {
        // Active session: return hours and minutes
        debugPrint("Worked Hours: $data");
        return {
          'running': true,
          'hours': data['hours'],
          'minutes': data['minutes'],
          'weekly': data['weekly'],
        };
      } else if (!data['running']) {
        // No active session
        debugPrint("No active session: $data");
        return {
          'running': false,
          'lastSession': data['lastSession'],
          'weekly': data['weekly'],
        };
      } else {
        throw Exception("Unexpected response format");
      }
    } else if (response.statusCode == 401) {
      throw Exception("Unauthorized: Missing or invalid token");
    } else {
      debugPrint("Failed to fetch worked hours: ${response.body}");
      throw Exception("There was some trouble fetching worked hours summary");
    }
  }

  //get Employees Worked Hours (Admin Side)
  Future<List<dynamic>> getAdminWorkedHours(String period) async {
    final token = await _storage.read(key: 'jwt_token');

    final response = await http.get(
      Uri.parse('$baseUrl/api/attendance/admin/summary?period=$period'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint("Hours Worked Response: $data");
      return data['summary'] ?? [];
    } else {
      throw Exception("Failed to fetch hours worked: ${response.statusCode}");
    }
  }

  // // ✅ Start Overtime
  // Future<Map<String, dynamic>> startOvertime() async {
  //   try {
  //     final token = await _storage.read(key: 'jwt_token');
  //     final response = await http.post(
  //       Uri.parse("$baseUrl/api/attendance/start-overtime"),
  //       headers: {
  //         "Content-Type": "application/json",
  //         "Authorization": "Bearer $token",
  //       },
  //     );

  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       print("Overtime IN success:${response.body} ");
  //       return json.decode(response.body);
  //     } else {
  //       print("Overtime IN failed:${response.body} ");
  //       throw Exception("Failed to start overtime: ${response.body}");
  //     }
  //   } catch (e) {
  //     print("Overtime IN Exception ");
  //     throw Exception("Error during startOvertime: $e");
  //   }
  // }

  // // ✅ End Overtime
  // Future<Map<String, dynamic>> endOvertime() async {
  //   try {
  //     final token = await _storage.read(key: 'jwt_token');
  //     final response = await http.post(
  //       Uri.parse("$baseUrl/api/attendance/end-overtime"),
  //       headers: {
  //         "Content-Type": "application/json",
  //         "Authorization": "Bearer $token",
  //       },
  //     );

  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       print("Overtime OUT:${response.body} ");
  //       return json.decode(response.body);
  //     } else {
  //       print("Overtime OUT failed:${response.body} ");
  //       throw Exception("Failed to end overtime: ${response.body}");
  //     }
  //   } catch (e) {
  //     throw Exception("Error during endOvertime: $e");
  //   }
  // }

  // // ✅ Get My Overtime Summary
  // Future<List<dynamic>> getMyOvertimeSummary() async {
  //   try {
  //     final token = await _storage.read(key: 'jwt_token');
  //     final response = await http.get(
  //       Uri.parse("$baseUrl/api/attendance/my-overtime-summary"),
  //       headers: {"Authorization": "Bearer $token"},
  //     );

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       print("Overtime Summary: $data");
  //       return data["logs"] ?? [];
  //     } else {
  //       throw Exception("Failed to fetch overtime summary: ${response.body}");
  //     }
  //   } catch (e) {
  //     throw Exception("Error during getMyOvertimeSummary: $e");
  //   }
  // }

  // // ✅ Get Overtime Timer
  // Future<Map<String, dynamic>> getOvertimeTimer() async {
  //   try {
  //     final token = await _storage.read(key: 'jwt_token');
  //     final response = await http.get(
  //       Uri.parse("$baseUrl/api/attendance/overtime-timer"),
  //       headers: {"Authorization": "Bearer $token"},
  //     );

  //     if (response.statusCode == 200) {
  //       print("Overtime timer:${response.body} ");
  //       return json.decode(response.body);
  //     } else {
  //       throw Exception("Failed to fetch overtime timer: ${response.body}");
  //     }
  //   } catch (e) {
  //     throw Exception("Error during getOvertimeTimer: $e");
  //   }
  // }

  // // ✅ Get Overtime Status
  // Future<Map<String, dynamic>> getOvertimeStatus() async {
  //   try {
  //     final token = await _storage.read(key: 'jwt_token');
  //     final response = await http.get(
  //       Uri.parse("$baseUrl/api/attendance/overtime-status"),
  //       headers: {"Authorization": "Bearer $token"},
  //     );

  //     if (response.statusCode == 200) {
  //       print("Overtime Status:${response.body} ");
  //       return json.decode(response.body);
  //     } else {
  //       throw Exception("Failed to fetch overtime status: ${response.body}");
  //     }
  //   } catch (e) {
  //     throw Exception("Error during getOvertimeStatus: $e");
  //   }
  // }
}
