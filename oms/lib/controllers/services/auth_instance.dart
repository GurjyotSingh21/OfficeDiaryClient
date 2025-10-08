import 'package:flutter/material.dart';
import 'package:oms/view/pages/auth/login_screen.dart';
import 'package:oms/view/pages/welcome_screen/homepage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';

class AuthInstance extends StatefulWidget {
  const AuthInstance({super.key});

  @override
  State<AuthInstance> createState() => _AuthInstanceState();
}

class _AuthInstanceState extends State<AuthInstance> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  bool _seenOnboarding = false;
  bool _checkedOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final seenOnboarding = await _storage.read(key: 'seen_onboarding');
    setState(() {
      _seenOnboarding = seenOnboarding == 'true';
      _checkedOnboarding = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_checkedOnboarding) {
      return const SizedBox.shrink(); // wait for onboarding check
    }

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return const SizedBox.shrink(); // still initializing
        }
        if (!_seenOnboarding) {
          return const Showcase(title: "OMS");
        }

        return const LoginScreen();
      },
    );
  }
}
