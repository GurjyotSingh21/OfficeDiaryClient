import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/controllers/router/go_router.dart';

class AuthService {
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';
  static const String tokenKey = 'jwt_token';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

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
        await _storage.write(key: tokenKey, value: token);
        await _storage.write(key: 'user_role', value: role);
        AppGoRouter.authNotifier.updateLoginStatus(true, role);

        return null; // Success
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

  Future<String?> logout() async {
    try {
      await _storage.delete(key: tokenKey);
      await _storage.delete(key: 'user_role');
      AppGoRouter.authNotifier.updateLoginStatus(false, '');
      return null;
    } catch (e) {
      return 'Error logging out: $e';
    }
  }

  Future<String?> getToken() async {
    return await _storage.read(key: tokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Placeholder for signup - backend may not have signup endpoint, or use admin create user
  Future<String?> signup(String email, String password) async {
    return 'Signup not implemented via API. Contact admin.';
  }
}
