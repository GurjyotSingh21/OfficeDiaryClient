import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _identifierController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _identifierFocusNode = FocusNode();
  final _otpFocusNode = FocusNode();
  final _passFocusNode = FocusNode();
  final _confirmPassFocusNode = FocusNode();

  bool _identifierVerified = false;
  bool _otpVerified = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // OTP Timer
  int _secondsRemaining = 0;
  Timer? _timer;

  void _startResendTimer() {
    setState(() => _secondsRemaining = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _identifierController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _identifierFocusNode.dispose();
    _otpFocusNode.dispose();
    _confirmPassFocusNode.dispose();
    _passFocusNode.dispose();
    super.dispose();
  }

  bool _isPasswordStrong(String password) {
    final regex = RegExp(r'^(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$');
    return regex.hasMatch(password);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is ForgotPasswordFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }

        if (state is ForgotPasswordIdentifierSent) {
          setState(() => _identifierVerified = true);
          _startResendTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("OTP sent successfully")),
          );
        }

        if (state is ForgotPasswordOtpVerified) {
          setState(() => _otpVerified = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("OTP verified successfully")),
          );
        }

        if (state is ForgotPasswordResetSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Password reset successful")),
          );
          context.goNamed(PathName.auth);
        }
      },
      builder: (context, state) {
        final isLoading = state is ForgotPasswordLoading;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Forgot Password"),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.goNamed(PathName.auth),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Reset your password",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Email + Get OTP
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _identifierController,
                          focusNode: _identifierFocusNode,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: const InputDecoration(
                            labelText: 'Enter Email or Phone Number',
                            border: OutlineInputBorder(),
                          ),
                          readOnly: _otpVerified,
                          onTapOutside: (_) => FocusScope.of(context).unfocus(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: isLoading || _secondsRemaining > 0
                            ? null
                            : () {
                                final id = _identifierController.text.trim();
                                if (id.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Please enter email or phone",
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                context.read<AuthBloc>().add(
                                  ForgotPasswordIdentifierSubmitted(id),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        child: Text(
                          _otpVerified
                              ? "✅ Verified"
                              : _secondsRemaining > 0
                              ? "Resend in $_secondsRemaining s"
                              : "Get OTP",
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // OTP + Validate
                  if (!_otpVerified && _identifierVerified) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _otpController,
                            focusNode: _otpFocusNode,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            decoration: const InputDecoration(
                              labelText: 'Enter OTP',
                              border: OutlineInputBorder(),
                            ),
                            onTapOutside: (_) =>
                                FocusScope.of(context).unfocus(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  final otp = _otpController.text.trim();
                                  final id = _identifierController.text.trim();

                                  if (otp.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Please enter OTP"),
                                      ),
                                    );
                                    return;
                                  }

                                  context.read<AuthBloc>().add(
                                    ForgotPasswordOtpSubmitted(id, otp),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: const Text('Validate'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // New Password Fields
                  if (_otpVerified) ...[
                    TextFormField(
                      controller: _passwordController,
                      focusNode: _passFocusNode,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: "New Password",
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    ),
                    const SizedBox(height: 8),

                    // Password Strength Indicator
                    Builder(
                      builder: (_) {
                        final pass = _passwordController.text;
                        if (pass.isEmpty) return const SizedBox();
                        if (_isPasswordStrong(pass)) {
                          return const Text(
                            "✅ Strong password",
                            style: TextStyle(color: Colors.green),
                          );
                        } else {
                          return const Text(
                            "⚠️ Must be 8+ chars, include uppercase, number & symbol",
                            style: TextStyle(color: Colors.orange),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmPasswordController,
                      focusNode: _confirmPassFocusNode,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      obscureText: _obscureConfirmPassword,
                      decoration: InputDecoration(
                        labelText: "Confirm New Password",
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                        ),
                      ),
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    ),
                    const SizedBox(height: 8),

                    // Password Match Indicator
                    Builder(
                      builder: (_) {
                        final pass = _confirmPasswordController.text;
                        if (pass.isEmpty) return const SizedBox();
                        if (pass == _passwordController.text) {
                          return const Text(
                            "✅ Passwords Match",
                            style: TextStyle(color: Colors.green),
                          );
                        } else {
                          return const Text(
                            "⚠️ Confirm New Password must be same as New Password",
                            style: TextStyle(color: Colors.orange),
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                final newPass = _passwordController.text.trim();
                                final confirm = _confirmPasswordController.text
                                    .trim();
                                final id = _identifierController.text.trim();

                                if (newPass.isEmpty || confirm.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Please fill all fields"),
                                    ),
                                  );
                                  return;
                                }

                                if (newPass != confirm) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Passwords do not match"),
                                    ),
                                  );
                                  return;
                                }

                                if (!_isPasswordStrong(newPass)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Password too weak! Include uppercase, number, symbol",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                context.read<AuthBloc>().add(
                                  ForgotPasswordNewPasswordSubmitted(
                                    identifier: id,
                                    newPassword: newPass,
                                  ),
                                );
                              },
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "Update Password",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
