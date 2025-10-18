import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:oms/view/widgets/threeBar_loading.dart';
import 'package:oms/view/widgets/CustomTextField.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // Main login content
          SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: IntrinsicHeight(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),
                        Text(
                          'Welcome to Office Diary',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Login to manage your tasks with ease',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(child: Image.asset("assets/login.png")),
                        const SizedBox(height: 48),

                        BlocListener<AuthBloc, AuthState>(
                          listener: (context, state) {
                            if (state is Authenticated) {
                              showAwesomeSnackBar(
                                context,
                                "Login Successful",
                                "Logged in successfully",
                                ContentType.success,
                              );
                              Future.delayed(const Duration(seconds: 2), () {
                                if (context.mounted) context.go(AppPath.home);
                              });
                            }

                            if (state is AuthError) {
                              print("Login failed: ${state.runtimeType}");
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                showAwesomeSnackBar(
                                  context,
                                  "Login Failed",
                                  state.message,
                                  ContentType.failure,
                                );
                              });
                            }

                            if (state is Unauthenticated) {
                              print("Login failed: ${state.runtimeType}");
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                showAwesomeSnackBar(
                                  context,
                                  "Login Failed",
                                  "Invalid credentials or session expired.",
                                  ContentType.failure,
                                );
                              });
                            }
                          },
                          child: const _LoginForm(),
                        ),

                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;
  bool _isLoading = false;

  late AuthService _authService;

  @override
  void initState() {
    super.initState();

    final authBloc = context.read<AuthBloc>();
    _authService = AuthService(authBloc: authBloc);

    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final res = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (res == '__RESET_REQUIRED__') {
        // ✅ Temporary password detected
        showAwesomeSnackBar(
          context,
          "First Login",
          res.toString(),
          ContentType.warning,
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.go(
            AppPath.firstReset,
            extra: {
              'email': _emailController.text.trim(),
              'currentPassword': _passwordController.text.trim(),
            },
          );
        });
      }

      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildLoadingOverlay(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Positioned.fill(
      child: Stack(
        children: [
          // Blur + adaptive dim background
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4) // darker for dark mode
                  : Colors.white.withValues(
                      alpha: 0.4,
                    ), // lighter for light mode
            ),
          ),

          // Centered text
          Center(
            child: Text(
              "Loading Your Workspace...",
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Loader pinned at bottom
          const Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(child: ThreeBarLoading()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _emailController,
                labelText: "Email",
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  final emailRegex = RegExp(
                    r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
                  );
                  if (!emailRegex.hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _passwordController,
                labelText: "Password",
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 3) {
                    return 'Password must be at least 3 characters long';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Login',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Spacer(),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      context.goNamed(PathName.forgotPassword);
                    },
                    child: Text(
                      "Forgot Password?",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Show blur overlay when loading
        if (_isLoading) _buildLoadingOverlay(context),
      ],
    );
  }
}
