import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:oms/view/pages/auth/password_validator.dart';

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
  late final TextEditingController _currentPasswordController;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;
  late final FocusNode _newPasswordFocusNode;
  late final FocusNode _confirmPasswordFocusNode;
  late final PasswordValidator _passwordValidator;

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  static const _borderRadius = 12.0;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _passwordValidator = PasswordValidator(
      controller: _newPasswordController,
      onValidationChanged: _onPasswordValidationChanged,
    );
  }

  void _initializeControllers() {
    _emailController = TextEditingController(text: widget.email);
    _currentPasswordController = TextEditingController(
      text: widget.currentPassword,
    );
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _newPasswordFocusNode = FocusNode();
    _confirmPasswordFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _passwordValidator.dispose();
    for (var controller in [
      _emailController,
      _currentPasswordController,
      _newPasswordController,
      _confirmPasswordController,
    ]) {
      controller.dispose();
    }
    for (var focusNode in [_newPasswordFocusNode, _confirmPasswordFocusNode]) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onPasswordValidationChanged(PasswordValidationState state) {
    if (mounted) {
      setState(() {});
    }
  }

  bool _isFormValid() =>
      _emailController.text.isNotEmpty &&
      _currentPasswordController.text.isNotEmpty &&
      _newPasswordController.text.isNotEmpty &&
      _confirmPasswordController.text.isNotEmpty &&
      _newPasswordController.text == _confirmPasswordController.text &&
      _passwordValidator.isValid;

  void _handlePasswordReset(AuthService authService) async {
    if (!_formKey.currentState!.validate()) return;

    final result = await authService.resetFirstLoginPassword(
      email: _emailController.text.trim(),
      currentPassword: _currentPasswordController.text.trim(),
      newPassword: _newPasswordController.text.trim(),
    );

    if (result == null && mounted) {
      context.read<AuthBloc>().add(SetResetRequired(value: false));
    }
  }

  void _showErrorSnackBar(String message, ContentType type) {
    if (mounted) {
      showAwesomeSnackBar(context, "Error", message, type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final authService = AuthService(authBloc: context.read<AuthBloc>());

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          showAwesomeSnackBar(
            context,
            "Success",
            "Password updated. Please login again.",
            ContentType.success,
          );
          context.go(AppPath.auth);
        } else if (state is AuthError) {
          _showErrorSnackBar(state.message, ContentType.failure);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Reset Password")),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _buildForm(context, primary, authService),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    Color primary,
    AuthService authService,
  ) {
    return Form(
      key: _formKey,
      onChanged: () => setState(() {}),
      child: SingleChildScrollView(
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
            _buildEmailField(),
            const SizedBox(height: 20),
            _buildCurrentPasswordField(),
            const SizedBox(height: 20),
            _buildNewPasswordField(),
            const SizedBox(height: 8),
            _buildPasswordValidationChecklist(),
            const SizedBox(height: 20),
            _buildConfirmPasswordField(),
            const SizedBox(height: 8),
            _buildPasswordMatchIndicator(),
            const SizedBox(height: 20),
            _buildSubmitButton(primary, authService),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      readOnly: true,
      enableInteractiveSelection: false,
      decoration: InputDecoration(
        labelText: "Email",
        prefixIcon: const Icon(Icons.person_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }

  Widget _buildCurrentPasswordField() {
    return TextFormField(
      controller: _currentPasswordController,
      readOnly: true,
      enableInteractiveSelection: false,
      decoration: InputDecoration(
        labelText: "Current Password",
        prefixIcon: const Icon(Icons.lock_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }

  Widget _buildNewPasswordField() {
    return TextFormField(
      controller: _newPasswordController,
      focusNode: _newPasswordFocusNode,
      obscureText: _obscureNewPassword,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: "Enter New Password",
        prefixIcon: const Icon(Icons.lock_reset),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () =>
              setState(() => _obscureNewPassword = !_obscureNewPassword),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter your password';
        if (!_passwordValidator.isValid) {
          return 'Password does not meet requirements';
        }
        return null;
      },
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }

  Widget _buildPasswordValidationChecklist() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValidationItem(
          "At least 8 characters",
          _passwordValidator.hasMinLength,
        ),
        _buildValidationItem(
          "Contains uppercase letter",
          _passwordValidator.hasUppercase,
        ),
        _buildValidationItem(
          "Contains lowercase letter",
          _passwordValidator.hasLowercase,
        ),
        _buildValidationItem("Contains a number", _passwordValidator.hasDigit),
        _buildValidationItem(
          "Contains a special character (@\$!%*?&)",
          _passwordValidator.hasSpecialChar,
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocusNode,
      obscureText: _obscureConfirmPassword,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: "Confirm New Password",
        prefixIcon: const Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () => setState(
            () => _obscureConfirmPassword = !_obscureConfirmPassword,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter your password';
        if (value != _newPasswordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }

  Widget _buildPasswordMatchIndicator() {
    final confirmPass = _confirmPasswordController.text;
    if (confirmPass.isEmpty) return const SizedBox();

    final passwordsMatch = confirmPass == _newPasswordController.text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            passwordsMatch ? Icons.check_circle : Icons.cancel,
            color: passwordsMatch ? Colors.green : Colors.red,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              passwordsMatch ? "Passwords Match" : "Passwords do not match",
              style: TextStyle(
                color: passwordsMatch ? Colors.green : Colors.red,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(Color primary, AuthService authService) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _isFormValid()
            ? () => _handlePasswordReset(authService)
            : null,
        style: ButtonStyle(
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_borderRadius),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>(
            (states) =>
                _isFormValid() ? primary : primary.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          "Update Password",
          style: TextStyle(
            color: _isFormValid()
                ? Colors.white
                : Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildValidationItem(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isValid ? Icons.check_circle : Icons.cancel,
            color: isValid ? Colors.green : Colors.red,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: isValid ? Colors.green : Colors.red,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
