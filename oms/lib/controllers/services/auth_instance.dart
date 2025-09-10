import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/pages/welcome_screen/homepage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthInstance extends StatefulWidget {
  const AuthInstance({super.key});

  @override
  State<AuthInstance> createState() => _AuthInstanceState();
}

class _AuthInstanceState extends State<AuthInstance> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _isLoggedIn = false;
  bool _checkedLogin = false;
  bool _seenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final token = await _storage.read(key: 'jwt_token');
    final seenOnboarding = await _storage.read(key: 'seen_onboarding');
    setState(() {
      _isLoggedIn = token != null;
      _checkedLogin = true;
      _seenOnboarding = seenOnboarding == 'true';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_checkedLogin) {
      return const SizedBox.shrink();
    }

    if (_isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.go(AppPath.home);
      });
      return const SizedBox.shrink();
    } else {
      if (!_seenOnboarding) {
        // First launch → Onboarding
        return const Showcase(title: "OMS"); // your onboarding screen
      } else {
        // Already seen onboarding → Login
        return const LoginScreen();
      }
    }
  }
}
