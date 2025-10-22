import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:oms/view/widgets/CustomTextField.dart';
import 'package:oms/controllers/router/router.dart';

class PasswordResetPage extends StatefulWidget {
  const PasswordResetPage({super.key});

  @override
  State<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends State<PasswordResetPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmNewPassword = TextEditingController();

  bool get _isFormValid =>
      _currentPassword.text.isNotEmpty &&
      _newPassword.text.isNotEmpty &&
      _confirmNewPassword.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final authBloc = context.read<AuthBloc>();
    final AuthService authService = AuthService(authBloc: authBloc);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBackNavigation();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text("Change Password"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBackNavigation,
          ),
        ),
        body: Container(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Password & Authentication",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Update your account password",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 20),

              Form(
                key: _formKey,
                onChanged: () => setState(() {}),
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _currentPassword,
                      labelText: "Current Password",
                      prefixIcon: Icons.lock_reset,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your current password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters long';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: _newPassword,
                      labelText: "New Password",
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your new password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters long';
                        }
                        if (value == _currentPassword.text) {
                          return 'Cannot be the same as current password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: _confirmNewPassword,
                      labelText: "Confirm New Password",
                      prefixIcon: Icons.lock,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your new password';
                        }
                        if (value != _newPassword.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isFormValid
                            ? () async {
                                if (_formKey.currentState!.validate()) {
                                  final result = await authService
                                      .changePassword(
                                        oldPassword: _currentPassword.text
                                            .trim(),
                                        newPassword: _newPassword.text.trim(),
                                      );

                                  if (!context.mounted) return;
                                  if (result == null) {
                                    showAwesomeSnackBar(
                                      context,
                                      "Success",
                                      "Password updated successfully.",
                                      ContentType.success,
                                    );
                                    _handleBackNavigation();
                                  } else {
                                    showAwesomeSnackBar(
                                      context,
                                      "Cannot Change Password",
                                      result,
                                      ContentType.failure,
                                    );
                                  }
                                }
                              }
                            : null,
                        style: ButtonStyle(
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color>(
                                (states) => _isFormValid
                                    ? primary
                                    : primary.withValues(alpha: 0.5),
                              ),
                        ),
                        child: Text(
                          "Update Password",
                          style: TextStyle(
                            color: _isFormValid
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBackNavigation() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(PathName.settings);
    }
  }
}
