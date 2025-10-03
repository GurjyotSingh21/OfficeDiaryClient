import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-934b.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Future<String?> login(String email, String password) async {
    print('Attempting login for $email and password $password'); // Debug log
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        print("The User is : ${response.body}");
        final data = jsonDecode(response.body);

        final token = data['token'];
        final role = data['user']['role'];

        await AppGoRouter.authNotifier.setLogin(token, role);

        return null; // success
      } else if (response.statusCode == 403) {
        final data = jsonDecode(response.body);
        if (data['resetRequired'] == true) {
          AppGoRouter.authNotifier.setResetRequired(true);
          AppGoRouter.authNotifier.setIsProfileSetupDone(false);
        }
        return '__RESET_REQUIRED__';
      } else if (response.statusCode == 402) {
        final data = jsonDecode(response.body);
        print("402 error message: ${response.body}");
        return data['message'];
      } else if (response.statusCode == 401) {
        final data = jsonDecode(response.body);
        print("402 error message: ${response.body}");
        return data['message'];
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
