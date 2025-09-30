import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

class FirstPasswordResetPage extends StatefulWidget {
  final String email;
  final String currentPassword;

  const FirstPasswordResetPage({
    super.key,
    required this.email,
    required this.currentPassword,
  });

  @override
  State<FirstPasswordResetPage> createState() => _FirstPasswordResetPageState();
}

class _FirstPasswordResetPageState extends State<FirstPasswordResetPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _currentPassword;
  final _newPassword = TextEditingController();
  final _confirmNewPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
    _currentPassword = TextEditingController(text: widget.currentPassword);
  }

  bool get _isFormValid =>
      _emailController.text.isNotEmpty &&
      _currentPassword.text.isNotEmpty &&
      _newPassword.text.isNotEmpty &&
      _confirmNewPassword.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    final _authService = AuthService();

    return Scaffold(
      appBar: AppBar(title: const Text("Reset Password")),
      body: Container(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Password & Authentication",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Set your new password",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),

            Form(
              key: _formKey,
              onChanged: () => setState(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: "Email",
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    readOnly: true,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),

                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _currentPassword,
                    decoration: InputDecoration(
                      labelText: "Current Password",
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    readOnly: true,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _newPassword,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      labelText: "Enter New Password",
                      prefixIcon: const Icon(Icons.lock_reset),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters long';
                      }
                      return null;
                    },
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _confirmNewPassword,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      labelText: "Confirm New Password",
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters long';
                      }
                      return null;
                    },
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isFormValid
                          ? () async {
                              if (_formKey.currentState!.validate()) {
                                if (_newPassword.text !=
                                    _confirmNewPassword.text) {
                                  showAwesomeSnackBar(
                                    context,
                                    "Error",
                                    "Passwords do not match",
                                    ContentType.failure,
                                  );
                                  return;
                                }

                                final result = await _authService
                                    .resetFirstLoginPassword(
                                      email: _emailController.text.trim(),
                                      currentPassword: _currentPassword.text
                                          .trim(),
                                      newPassword: _newPassword.text.trim(),
                                    );

                                if (result == null) {
                                  if (!context.mounted) return;
                                  AppGoRouter.authNotifier.setResetRequired(
                                    false,
                                  );
                                  showAwesomeSnackBar(
                                    context,
                                    "Success",
                                    "Password updated. Please login again.",
                                    ContentType.success,
                                  );
                                  context.go(
                                    AppPath.auth,
                                  ); // 👈 send to login page
                                } else {
                                  showAwesomeSnackBar(
                                    context,
                                    "Error",
                                    result,
                                    ContentType.failure,
                                  );
                                }
                              }
                            }
                          : null,
                      style: ButtonStyle(
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              12,
                            ), // match fields
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.resolveWith<Color>(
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
    );
  }
}
