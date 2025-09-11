import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/controllers/router/go_router.dart';

class AuthService {
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';

  /// Login API call
  Future<String?> login(String email, String password) async {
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

        // await _storage.write(key: tokenKey, value: token);
        // await _storage.write(key: 'user_role', value: role);

        await AppGoRouter.authNotifier.setLogin(token, role); // 👈 FIXED

        return null; // success
      } else if (response.statusCode == 403) {
        final data = jsonDecode(response.body);
        return data['message'] ?? 'Password reset required';
      } else if (response.statusCode == 401) {
        return 'Invalid credentials';
      } else {
        return 'Login failed: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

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
