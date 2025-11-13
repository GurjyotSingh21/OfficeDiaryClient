// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import '/controllers/router/router.dart';
// import '/blocs/auth/auth_bloc.dart';
// import '/view/pages/auth/password_validator.dart';
// import '/view/widgets/toast.dart';
// import 'package:toastification/toastification.dart';

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});

//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   late final TextEditingController _identifierController;
//   late final TextEditingController _otpController;
//   late final TextEditingController _passwordController;
//   late final TextEditingController _confirmPasswordController;
//   late final FocusNode _identifierFocusNode;
//   late final FocusNode _otpFocusNode;
//   late final FocusNode _passFocusNode;
//   late final FocusNode _confirmPassFocusNode;

//   bool _identifierVerified = false;
//   bool _otpVerified = false;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//   int _secondsRemaining = 0;
//   Timer? _timer;
//   late final PasswordValidator _passwordValidator;

//   static const _otpResendDuration = Duration(seconds: 60);

//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//     _passwordValidator = PasswordValidator(
//       controller: _passwordController,
//       onValidationChanged: _onPasswordValidationChanged,
//     );
//   }

//   void _initializeControllers() {
//     _identifierController = TextEditingController();
//     _otpController = TextEditingController();
//     _passwordController = TextEditingController();
//     _confirmPasswordController = TextEditingController();
//     _identifierFocusNode = FocusNode();
//     _otpFocusNode = FocusNode();
//     _passFocusNode = FocusNode();
//     _confirmPassFocusNode = FocusNode();
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     _passwordValidator.dispose();
//     for (var controller in [
//       _identifierController,
//       _otpController,
//       _passwordController,
//       _confirmPasswordController,
//     ]) {
//       controller.dispose();
//     }
//     for (var focusNode in [
//       _identifierFocusNode,
//       _otpFocusNode,
//       _passFocusNode,
//       _confirmPassFocusNode,
//     ]) {
//       focusNode.dispose();
//     }
//     super.dispose();
//   }

//   void _startResendTimer() {
//     setState(() => _secondsRemaining = _otpResendDuration.inSeconds);
//     _timer?.cancel();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_secondsRemaining > 0) {
//         setState(() => _secondsRemaining--);
//       } else {
//         timer.cancel();
//       }
//     });
//   }

//   void _onPasswordValidationChanged(PasswordValidationState state) {
//     if (mounted) {
//       setState(() {});
//     }
//   }

//   bool _isPasswordStrong() => _passwordValidator.isValid;

//   bool _canRequestOtp() => !_identifierVerified && _secondsRemaining == 0;

//   bool _canValidateOtp() => _identifierVerified && !_otpVerified;

//   String _getOtpButtonText() {
//     if (_otpVerified) return "Verified";
//     if (_secondsRemaining > 0) return "Resend in $_secondsRemaining s";
//     return "Get OTP";
//   }

//   void _handleIdentifierSubmit() {
//     final identifier = _identifierController.text.trim();
//     if (identifier.isEmpty) {
//       _showErrorToast("Please enter email or phone");
//       return;
//     }
//     context.read<AuthBloc>().add(ForgotPasswordIdentifierSubmitted(identifier));
//   }

//   void _handleOtpSubmit() {
//     final otp = _otpController.text.trim();
//     final identifier = _identifierController.text.trim();

//     if (otp.isEmpty) {
//       _showErrorToast("Please enter OTP");
//       return;
//     }

//     context.read<AuthBloc>().add(ForgotPasswordOtpSubmitted(identifier, otp));
//   }

//   void _handlePasswordReset() {
//     final newPass = _passwordController.text.trim();
//     final confirmPass = _confirmPasswordController.text.trim();
//     final identifier = _identifierController.text.trim();

//     if (newPass.isEmpty || confirmPass.isEmpty) {
//       _showErrorToast("Please fill all fields");
//       return;
//     }

//     if (newPass != confirmPass) {
//       _showErrorToast("Passwords do not match");
//       return;
//     }

//     if (!_isPasswordStrong()) {
//       _showErrorToast("Password does not meet requirements");
//       return;
//     }

//     context.read<AuthBloc>().add(
//       ForgotPasswordNewPasswordSubmitted(
//         identifier: identifier,
//         newPassword: newPass,
//       ),
//     );
//   }

//   void _showErrorToast(String message) {
//     if (mounted) {
//       showToast(context, "Error", message, ToastificationType.error);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocConsumer<AuthBloc, AuthState>(
//       listener: _handleStateChanges,
//       builder: (context, state) => Scaffold(
//         appBar: AppBar(
//           title: const Text("Forgot Password"),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () => context.goNamed(PathName.auth),
//           ),
//         ),
//         body: _buildBody(state),
//       ),
//     );
//   }

//   void _handleStateChanges(BuildContext context, AuthState state) {
//     print("State runtime type: ${state.runtimeType}");
//     switch (state.runtimeType) {
//       case ForgotPasswordFailure _:
//         showToast(
//           context,
//           "Error",
//           (state as ForgotPasswordFailure).message,
//           ToastificationType.error,
//         );
//         break;
//       case ForgotPasswordIdentifierSent _:
//         if (mounted) {
//           _identifierVerified = true;
//           _startResendTimer();
//         }
//         _startResendTimer();
//         showToast(
//           context,
//           "Success",
//           "OTP sent successfully",
//           ToastificationType.success,
//         );
//         break;
//       case ForgotPasswordOtpVerified _:
//         setState(() => _otpVerified = true);
//         showToast(
//           context,
//           "Success",
//           "OTP verified successfully",
//           ToastificationType.success,
//         );
//         break;
//       case ForgotPasswordResetSuccess _:
//         showToast(
//           context,
//           "Success",
//           "Password reset successful",
//           ToastificationType.success,
//         );
//         context.goNamed(PathName.auth);
//         break;
//     }
//   }

//   Widget _buildBody(AuthState state) {
//     final isLoading = state is ForgotPasswordLoading;

//     return Padding(
//       padding: const EdgeInsets.all(24),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Reset your password",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 24),
//             _buildIdentifierSection(isLoading),
//             const SizedBox(height: 16),
//             if (_canValidateOtp()) _buildOtpSection(isLoading),
//             if (_otpVerified) ...[
//               const SizedBox(height: 16),
//               _buildPasswordSection(isLoading),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildIdentifierSection(bool isLoading) {
//     return Row(
//       children: [
//         Expanded(
//           child: TextFormField(
//             controller: _identifierController,
//             focusNode: _identifierFocusNode,
//             enabled: !_otpVerified,
//             decoration: const InputDecoration(
//               labelText: 'Enter Email or Phone Number',
//               border: OutlineInputBorder(),
//             ),
//             onTapOutside: (_) => FocusScope.of(context).unfocus(),
//           ),
//         ),
//         const SizedBox(width: 10),
//         ElevatedButton(
//           onPressed: isLoading || !_canRequestOtp()
//               ? null
//               : _handleIdentifierSubmit,
//           style: ElevatedButton.styleFrom(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//           ),
//           child: Text(_getOtpButtonText()),
//         ),
//       ],
//     );
//   }

//   Widget _buildOtpSection(bool isLoading) {
//     return Row(
//       children: [
//         Expanded(
//           child: TextFormField(
//             controller: _otpController,
//             focusNode: _otpFocusNode,
//             decoration: const InputDecoration(
//               labelText: 'Enter OTP',
//               border: OutlineInputBorder(),
//             ),
//             onTapOutside: (_) => FocusScope.of(context).unfocus(),
//           ),
//         ),
//         const SizedBox(width: 10),
//         ElevatedButton(
//           onPressed: isLoading ? null : _handleOtpSubmit,
//           style: ElevatedButton.styleFrom(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//           ),
//           child: const Text('Validate'),
//         ),
//       ],
//     );
//   }

//   Widget _buildPasswordSection(bool isLoading) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildPasswordField(),
//         const SizedBox(height: 8),
//         _buildPasswordValidationChecklist(),
//         const SizedBox(height: 16),
//         _buildConfirmPasswordField(),
//         const SizedBox(height: 8),
//         _buildPasswordMatchIndicator(),
//         const SizedBox(height: 24),
//         SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: isLoading ? null : _handlePasswordReset,
//             child: isLoading
//                 ? const SizedBox(
//                     height: 20,
//                     width: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                 : const Text(
//                     "Update Password",
//                     style: TextStyle(fontWeight: FontWeight.w600),
//                   ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPasswordField() {
//     return TextFormField(
//       controller: _passwordController,
//       focusNode: _passFocusNode,
//       obscureText: _obscurePassword,
//       decoration: InputDecoration(
//         labelText: "New Password",
//         border: const OutlineInputBorder(),
//         suffixIcon: IconButton(
//           icon: Icon(
//             _obscurePassword ? Icons.visibility_off : Icons.visibility,
//           ),
//           onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
//         ),
//       ),
//       onTapOutside: (_) => FocusScope.of(context).unfocus(),
//     );
//   }

//   Widget _buildPasswordValidationChecklist() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildValidationItem(
//           "At least 8 characters",
//           _passwordValidator.hasMinLength,
//         ),
//         _buildValidationItem(
//           "Contains uppercase letter",
//           _passwordValidator.hasUppercase,
//         ),
//         _buildValidationItem(
//           "Contains lowercase letter",
//           _passwordValidator.hasLowercase,
//         ),
//         _buildValidationItem("Contains a number", _passwordValidator.hasDigit),
//         _buildValidationItem(
//           "Contains a special character (@\$!%*?&)",
//           _passwordValidator.hasSpecialChar,
//         ),
//       ],
//     );
//   }

//   Widget _buildConfirmPasswordField() {
//     return TextFormField(
//       controller: _confirmPasswordController,
//       focusNode: _confirmPassFocusNode,
//       obscureText: _obscureConfirmPassword,
//       decoration: InputDecoration(
//         labelText: "Confirm New Password",
//         border: const OutlineInputBorder(),
//         suffixIcon: IconButton(
//           icon: Icon(
//             _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
//           ),
//           onPressed: () => setState(
//             () => _obscureConfirmPassword = !_obscureConfirmPassword,
//           ),
//         ),
//       ),
//       onTapOutside: (_) => FocusScope.of(context).unfocus(),
//     );
//   }

//   Widget _buildPasswordMatchIndicator() {
//     final confirmPass = _confirmPasswordController.text;
//     if (confirmPass.isEmpty) return const SizedBox();

//     final passwordsMatch = confirmPass == _passwordController.text;
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 2),
//       child: Row(
//         children: [
//           Icon(
//             passwordsMatch ? Icons.check_circle : Icons.cancel,
//             color: passwordsMatch ? Colors.green : Colors.red,
//             size: 16,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             passwordsMatch ? "Passwords Match" : "Passwords do not match",
//             style: TextStyle(
//               color: passwordsMatch ? Colors.green : Colors.red,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildValidationItem(String text, bool isValid) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 2),
//       child: Row(
//         children: [
//           Icon(
//             isValid ? Icons.check_circle : Icons.cancel,
//             color: isValid ? Colors.green : Colors.red,
//             size: 16,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             text,
//             style: TextStyle(
//               color: isValid ? Colors.green : Colors.red,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '/controllers/router/router.dart';
import '/blocs/auth/auth_bloc.dart';
import '/view/pages/auth/password_validator.dart';
import '/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final TextEditingController _identifierController;
  late final TextEditingController _otpController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  late final FocusNode _identifierFocusNode;
  late final FocusNode _otpFocusNode;
  late final FocusNode _passFocusNode;
  late final FocusNode _confirmPassFocusNode;

  bool _identifierVerified = false;
  bool _otpVerified = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _secondsRemaining = 0;
  Timer? _timer;
  late final PasswordValidator _passwordValidator;

  static const _otpResendDuration = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _passwordValidator = PasswordValidator(
      controller: _passwordController,
      onValidationChanged: _onPasswordValidationChanged,
    );
  }

  void _initializeControllers() {
    _identifierController = TextEditingController();
    _otpController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _identifierFocusNode = FocusNode();
    _otpFocusNode = FocusNode();
    _passFocusNode = FocusNode();
    _confirmPassFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _passwordValidator.dispose();
    for (var controller in [
      _identifierController,
      _otpController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.dispose();
    }
    for (var focusNode in [
      _identifierFocusNode,
      _otpFocusNode,
      _passFocusNode,
      _confirmPassFocusNode,
    ]) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    setState(() => _secondsRemaining = _otpResendDuration.inSeconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  void _onPasswordValidationChanged(PasswordValidationState state) {
    if (mounted) setState(() {});
  }

  bool _isPasswordStrong() => _passwordValidator.isValid;

  bool _canRequestOtp() => !_identifierVerified && _secondsRemaining == 0;

  bool _canValidateOtp() => _identifierVerified && !_otpVerified;

  String _getOtpButtonText() {
    if (_otpVerified) return "Verified";
    if (_secondsRemaining > 0) return "Resend in $_secondsRemaining s";
    return "Get OTP";
  }

  void _handleIdentifierSubmit() {
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      _showErrorToast("Please enter email or phone");
      return;
    }
    context.read<AuthBloc>().add(ForgotPasswordIdentifierSubmitted(identifier));
  }

  void _handleOtpSubmit() {
    final otp = _otpController.text.trim();
    final identifier = _identifierController.text.trim();

    if (otp.isEmpty) {
      _showErrorToast("Please enter OTP");
      return;
    }

    context.read<AuthBloc>().add(ForgotPasswordOtpSubmitted(identifier, otp));
  }

  void _handlePasswordReset() {
    final newPass = _passwordController.text.trim();
    final confirmPass = _confirmPasswordController.text.trim();
    final identifier = _identifierController.text.trim();

    if (newPass.isEmpty || confirmPass.isEmpty) {
      _showErrorToast("Please fill all fields");
      return;
    }

    if (newPass != confirmPass) {
      _showErrorToast("Passwords do not match");
      return;
    }

    if (!_isPasswordStrong()) {
      _showErrorToast("Password does not meet requirements");
      return;
    }

    context.read<AuthBloc>().add(
      ForgotPasswordNewPasswordSubmitted(
        identifier: identifier,
        newPassword: newPass,
      ),
    );
  }

  void _showErrorToast(String message) {
    if (mounted) {
      showToast(context, "Error", message, ToastificationType.error);
    }
  }

  // ✅ UPDATED BUILD METHOD
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _handleStateChanges,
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

                  // Step 1: Identifier
                  _buildIdentifierSection(isLoading),
                  const SizedBox(height: 16),

                  // Step 2: OTP
                  if (_identifierVerified) _buildOtpSection(isLoading),

                  // Step 3: New Password
                  if (_otpVerified) ...[
                    const SizedBox(height: 16),
                    _buildPasswordSection(isLoading),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ✅ UPDATED LISTENER
  void _handleStateChanges(BuildContext context, AuthState state) {
    debugPrint("🔄 Forgot Password State: ${state.runtimeType}");
    if (!mounted) return;

    if (state is ForgotPasswordFailure) {
      showToast(context, "Error", state.message, ToastificationType.error);
    } else if (state is ForgotPasswordIdentifierSent) {
      _identifierVerified = true;
      _startResendTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showToast(
          context,
          "Success",
          "OTP sent successfully",
          ToastificationType.success,
        );
      });
    } else if (state is ForgotPasswordOtpVerified) {
      _otpVerified = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showToast(
          context,
          "Success",
          "OTP verified successfully",
          ToastificationType.success,
        );
      });
    } else if (state is ForgotPasswordResetSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showToast(
          context,
          "Success",
          "Password reset successful",
          ToastificationType.success,
        );
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) context.goNamed(PathName.auth);
        });
      });
    }
  }

  // UI Builders
  Widget _buildIdentifierSection(bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _identifierController,
            focusNode: _identifierFocusNode,
            enabled: !_otpVerified,
            decoration: const InputDecoration(
              labelText: 'Enter Email or Phone Number',
              border: OutlineInputBorder(),
            ),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: isLoading || !_canRequestOtp()
              ? null
              : _handleIdentifierSubmit,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          child: Text(_getOtpButtonText()),
        ),
      ],
    );
  }

  Widget _buildOtpSection(bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _otpController,
            focusNode: _otpFocusNode,
            decoration: const InputDecoration(
              labelText: 'Enter OTP',
              border: OutlineInputBorder(),
            ),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: isLoading ? null : _handleOtpSubmit,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          child: const Text('Validate'),
        ),
      ],
    );
  }

  Widget _buildPasswordSection(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPasswordField(),
        const SizedBox(height: 8),
        _buildPasswordValidationChecklist(),
        const SizedBox(height: 16),
        _buildConfirmPasswordField(),
        const SizedBox(height: 8),
        _buildPasswordMatchIndicator(),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : _handlePasswordReset,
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
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      focusNode: _passFocusNode,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: "New Password",
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      focusNode: _confirmPassFocusNode,
      obscureText: _obscureConfirmPassword,
      decoration: InputDecoration(
        labelText: "Confirm New Password",
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () => setState(
            () => _obscureConfirmPassword = !_obscureConfirmPassword,
          ),
        ),
      ),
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

  Widget _buildPasswordMatchIndicator() {
    final confirmPass = _confirmPasswordController.text;
    if (confirmPass.isEmpty) return const SizedBox();

    final passwordsMatch = confirmPass == _passwordController.text;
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
          Text(
            passwordsMatch ? "Passwords Match" : "Passwords do not match",
            style: TextStyle(
              color: passwordsMatch ? Colors.green : Colors.red,
              fontSize: 14,
            ),
          ),
        ],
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
