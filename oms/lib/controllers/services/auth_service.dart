import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  /// Login API call
  // Future<String?> login(String email, String password) async {
  //   print(  'Attempting login for $email and password $password'); // Debug log
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$baseUrl/api/auth/login'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({'email': email, 'password': password}),
  //     );

  //     if (response.statusCode == 200) {
  //       print("The User is : ${response.body}");
  //       final data = jsonDecode(response.body);
  //       final token = data['token'];
  //       final role = data['user']['role'];

  //       // await _storage.write(key: tokenKey, value: token);
  //       // await _storage.write(key: 'user_role', value: role);

  //       await AppGoRouter.authNotifier.setLogin(token, role); // 👈 FIXED

  //       return null; // success
  //     } else if (response.statusCode == 403) {
  //       final data = jsonDecode(response.body);
  //       if (data['resetRequired'] == true) {
  //         AppGoRouter.authNotifier.setResetRequired(true);
  //       }
  //       return '__RESET_REQUIRED__';
  //     } else if (response.statusCode == 401) {
  //       return 'Invalid credentials';
  //     } else {
  //       return 'Login failed: ${response.statusCode}';
  //     }
  //   } catch (e) {
  //     print('Login error: $e');
  //     return 'Error: $e';
  //   }
  // }

  Future<String?> login(String email, String password) async {
    print('Attempting login for $email and password $password'); // Debug log
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        print("The User is : ${response.body}"); // ✅ Log response
        final data = jsonDecode(response.body);

        final token = data['token'];
        final role = data['user']['role'];

        await AppGoRouter.authNotifier.setLogin(token, role);

        return null; // success
      } else if (response.statusCode == 403) {
        final data = jsonDecode(response.body);
        if (data['resetRequired'] == true) {
          AppGoRouter.authNotifier.setResetRequired(true);
        }
        return '__RESET_REQUIRED__';
      } else if (response.statusCode == 401) {
        return 'Invalid credentials';
      } else {
        return 'Login failed: ${response.statusCode}';
      }
    } catch (e) {
      print('Login error: $e');
      return 'Error: $e';
    }
  }

  ///Reset First Password Helper
  Future<String?> resetFirstLoginPassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/reset-password/first-login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return null; // ✅ success
      } else {
        final data = jsonDecode(response.body);
        return data['message'] ?? 'Password reset failed';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  ///Change Password Helper
  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      // Retrieve the auth token from storage or notifier
      final token = await _storage.read(key: 'jwt_token');
      print("Using token: $token");
      if (token == null || token.isEmpty) {
        return "No auth token found. Please login again.";
      }
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Optionally update user in AuthNotifier
        if (data["user"] != null) {
          AppGoRouter.authNotifier
              .fetchUserProfile(); //will discuss with kaushal wheter to keep it or not.
        }

        return null; // ✅ success, no error message
      } else {
        final errorData = jsonDecode(response.body);
        return errorData["message"] ?? "Failed to change password";
      }
    } catch (e) {
      return "Error: ${e.toString()}";
    }
  }

  // ///Get All ClockedIn Employees
  // Future<List<Map<String, dynamic>>?> getClockedInEmployees() async {
  //   try {
  //     final token = await getToken();
  //     if (token == null) return null;

  //     final response = await http.get(
  //       Uri.parse('$baseUrl/api/attendance/clocked-in'),
  //       headers: {
  //         'Content-Type': 'application/json',
  //         'Authorization': 'Bearer $token',
  //       },
  //     );

  //     if (response.statusCode == 200) {
  //       final List data = jsonDecode(response.body);
  //       return data.cast<Map<String, dynamic>>(); // ✅ list of employees
  //     } else {
  //       print("Failed to fetch clocked-in employees: ${response.body}");
  //       return null;
  //     }
  //   } catch (e) {
  //     print("Error fetching clocked-in employees: $e");
  //     return null;
  //   }
  // }

  /// Logout helper

  Future<String?> logout() async {
    try {
      await AppGoRouter.authNotifier.logout();
      return null; // success
    } catch (e) {
      return 'Error logging out: $e';
    }
  }

  /// Deprecated but kept for convenience if needed
  Future<String?> getToken() async {
    return AppGoRouter.authNotifier.user?['token'] ??
        await AppGoRouter.authNotifier.user?['jwt_token'];
  }

  Future<bool> isLoggedIn() async {
    return AppGoRouter.authNotifier.isLoggedIn;
  }

  // Placeholder for signup - backend may not have signup endpoint
  Future<String?> signup(String email, String password) async {
    return 'Signup not implemented via API. Contact admin.';
  }
}
