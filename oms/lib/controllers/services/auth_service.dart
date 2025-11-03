import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';

class AuthService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final AuthBloc authBloc;

  AuthService({required this.authBloc});

  Future<String?> login(String email, String password) async {
    debugPrint('Attempting login for $email and password $password');
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final role = data['user']['role'];

        await _storage.write(key: 'jwt_token', value: token); // ✅ Save token
        await _storage.write(key: 'user_role', value: role); // ✅ Save role

        // Dispatch login event to AuthBloc
        authBloc.add(LoginRequested(token: token, role: role));
        return null; // success
      } else if (response.statusCode == 403) {
        final data = jsonDecode(response.body);
        if (data['resetRequired'] == true) {
          authBloc.add(
            ResetRequiredDetected(email: email, currentPassword: password),
          );
        }
        return '__RESET_REQUIRED__';
      } else if (response.statusCode == 402 || response.statusCode == 401) {
        debugPrint("Login error ${response.body}");
        final data = jsonDecode(response.body);
        authBloc.add(
          LoginFailed(message: data['message'] ?? 'Invalid credentials'),
        );
        return data['message'];
      } else {
        debugPrint(response.statusCode.toString());
        final data = jsonDecode(response.body);
        authBloc.add(
          LoginFailed(message: data['message'] ?? 'Invalid credentials'),
        );
        return 'Login failed: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Login error: $e');
      return 'Error: $e';
    }
  }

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
        authBloc.add(SetResetRequired(value: false));
        return null;
      } else {
        final data = jsonDecode(response.body);
        return data['message'] ?? 'Password reset failed';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  ///Forgot password Send OTP
  static Future<Map<String, dynamic>> sendOtp(String identifier) async {
    final url = Uri.parse("$baseUrl/api/auth/send-forgot-otp");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier}),
    );
    final data = jsonDecode(response.body);
    debugPrint("Data response: $data");
    return {'status': response.statusCode, 'data': data};
  }

  /// Forgot Password Verify OTP
  static Future<Map<String, dynamic>> verifyOtp(
    String identifier,
    String otp,
  ) async {
    final url = Uri.parse("$baseUrl/api/auth/verify-forgot-otp");
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier, 'otp': otp}),
    );

    final data = jsonDecode(response.body);
    return {'status': response.statusCode, 'data': data};
  }

  /// Forgot Password Reset Password
  static Future<Map<String, dynamic>> resetPassword(
    String identifier,
    String newPassword,
  ) async {
    final url = Uri.parse("$baseUrl/api/auth/reset-password");
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier, 'newPassword': newPassword}),
    );

    final data = jsonDecode(response.body);
    debugPrint("Reset-pass Response: $data");
    return {'status': response.statusCode, 'data': data};
  }

  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final token = await _storage.read(key: 'jwt_token');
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
        if (data["user"] != null) {
          authBloc.add(
            UpdateUserRequested(
              userData: Map<String, dynamic>.from(data["user"]),
            ),
          );
        }
        return null;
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
      authBloc.add(LogoutRequested());
      return null;
    } catch (e) {
      return 'Error logging out: $e';
    }
  }

  Future<String?> getToken() async {
    return authBloc.getToken();
  }

  Future<bool> isLoggedIn() async {
    return authBloc.isLoggedIn();
  }

  Future<String?> signup(String email, String password) async {
    return 'Signup not implemented via API. Contact admin.';
  }
}
