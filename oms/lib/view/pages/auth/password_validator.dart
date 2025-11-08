import 'dart:async';
import 'package:flutter/material.dart';

class PasswordValidator {
  final TextEditingController controller;
  final void Function(PasswordValidationState) onValidationChanged;
  Timer? _debounceTimer;
  static const _debounceDuration = Duration(milliseconds: 300);
  static const _minPasswordLength = 8;

  bool hasMinLength = false;
  bool hasUppercase = false;
  bool hasLowercase = false;
  bool hasDigit = false;
  bool hasSpecialChar = false;

  PasswordValidator({required this.controller, required this.onValidationChanged}) {
    controller.addListener(validateLive);
  }

  bool get isValid => hasMinLength && hasUppercase && hasLowercase && hasDigit && hasSpecialChar;

  void validateLive() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, _validate);
  }

  void _validate() {
    final password = controller.text;
    final newState = PasswordValidationState(
      hasMinLength: password.length >= _minPasswordLength,
      hasUppercase: RegExp(r'[A-Z]').hasMatch(password),
      hasLowercase: RegExp(r'[a-z]').hasMatch(password),
      hasDigit: RegExp(r'\d').hasMatch(password),
      hasSpecialChar: RegExp(r'[@$!%*?&]').hasMatch(password),
    );

    hasMinLength = newState.hasMinLength;
    hasUppercase = newState.hasUppercase;
    hasLowercase = newState.hasLowercase;
    hasDigit = newState.hasDigit;
    hasSpecialChar = newState.hasSpecialChar;

    onValidationChanged(newState);
  }

  void dispose() {
    _debounceTimer?.cancel();
    controller.removeListener(validateLive);
  }
}

class PasswordValidationState {
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecialChar;

  PasswordValidationState({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });
}