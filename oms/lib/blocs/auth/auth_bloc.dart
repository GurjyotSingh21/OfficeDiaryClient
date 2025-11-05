import 'dart:async';
import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:oms/controllers/services/auth_service.dart';
import 'package:oms/controllers/services/profile_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  static const String _tokenKey = 'jwt_token';
  static const String _roleKey = 'user_role';
  static const String _userProfileKey = 'user_profile';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthBloc() : super(AuthInitial()) {
    on<AuthInit>(_onAuthInit);
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<FetchProfileRequested>(_onFetchProfileRequested);
    on<UpdateUserRequested>(_onUpdateUserRequested);
    on<SetResetRequired>(_onSetResetRequired);
    on<SetProfileSetupDone>(_onSetProfileSetupDone);
    on<LoginFailed>(_onLoginFailed);
    on<ResetRequiredDetected>((event, emit) {
      emit(
        PasswordResetRequired(
          email: event.email,
          currentPassword: event.currentPassword,
        ),
      );
    });
    // Forgot Password Events
    on<ForgotPasswordIdentifierSubmitted>(_onForgotPasswordIdentifierSubmitted);
    on<ForgotPasswordOtpSubmitted>(_onForgotPasswordOtpSubmitted);
    on<ForgotPasswordNewPasswordSubmitted>(
      _onForgotPasswordNewPasswordSubmitted,
    );
  }

  Future<void> _onAuthInit(AuthInit event, Emitter<AuthState> emit) async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final role = await _storage.read(key: _roleKey);

      if (token != null && role != null) {
        // Decode token
        final decoded = JwtDecoder.decode(token);
        Map<String, dynamic> user = {
          "id": decoded["id"],
          "name": decoded["name"],
          "email": decoded["email"],
          "role": decoded["role"],
          "phoneNumber": decoded["phoneNumber"],
          "permanentAddress": decoded["permanentAddress"],
          "currentAddress": decoded["currentAddress"],
        };

        // Load saved profile
        final savedProfile = await _storage.read(key: _userProfileKey);
        if (savedProfile != null) {
          try {
            final profileData =
                jsonDecode(savedProfile) as Map<String, dynamic>;
            user = {...user, ...profileData};
          } catch (e) {
            debugPrint("Error loading saved profile: $e");
          }
        }

        // Fetch latest profile
        try {
          final profile = await ProfileService.getProfile();
          user = {
            ...user,
            "id": profile["id"] ?? user["id"],
            "name": profile["name"] ?? user["name"],
            "email": profile["email"] ?? user["email"],
            "role": profile["role"] ?? user["role"],
            "dateOfBirth": profile["dateOfBirth"] ?? user["dateOfBirth"],
            "dateOfJoining": profile["dateOfJoining"] ?? user["dateOfJoining"],
            "phoneNumber": profile["phoneNumber"] ?? user["phoneNumber"],
            "permanentAddress":
                profile["permanentAddress"] ?? user["permanentAddress"],
            "currentAddress":
                profile["currentAddress"] ?? user["currentAddress"],
            "profileCompleted":
                profile["profileCompleted"] ?? user["profileCompleted"],
            "phoneVerified": profile["phoneVerified"] ?? user["phoneVerified"],
            "profilePic": profile["profilepic"],
            "photoIdUrl": profile["photoidurl"],
          };
        } catch (e) {
          debugPrint("Failed to fetch profile on init: $e");
        }

        emit(
          Authenticated(
            token: token,
            role: role,
            user: user,
            resetRequired: false, // Assume not, or load from somewhere
            isProfileSetupDone: user["profileCompleted"] == true,
          ),
        );
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  // FORGOT PASSWORD - STEP 1: Send OTP
  Future<void> _onForgotPasswordIdentifierSubmitted(
    ForgotPasswordIdentifierSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(ForgotPasswordLoading());
    try {
      final result = await AuthService.sendOtp(event.identifier);
      final status = result['status'];
      final data = result['data'];

      if (status == 200) {
        emit(ForgotPasswordIdentifierSent());
      } else {
        emit(ForgotPasswordFailure(data['message'] ?? 'Failed to send OTP'));
      }
    } catch (e) {
      emit(ForgotPasswordFailure('Error: $e'));
    }
  }

  // FORGOT PASSWORD - STEP 2: Verify OTP
  Future<void> _onForgotPasswordOtpSubmitted(
    ForgotPasswordOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(ForgotPasswordLoading());
    try {
      final result = await AuthService.verifyOtp(event.identifier, event.otp);
      final status = result['status'];
      final data = result['data'];

      if (status == 200) {
        emit(ForgotPasswordOtpVerified());
      } else {
        emit(ForgotPasswordFailure(data['message'] ?? 'Invalid OTP'));
      }
    } catch (e) {
      emit(ForgotPasswordFailure('Error: $e'));
    }
  }

  // FORGOT PASSWORD - STEP 3: Reset Password
  Future<void> _onForgotPasswordNewPasswordSubmitted(
    ForgotPasswordNewPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(ForgotPasswordLoading());
    try {
      final result = await AuthService.resetPassword(
        event.identifier,
        event.newPassword,
      );
      final status = result['status'];
      final data = result['data'];

      if (status == 200) {
        emit(ForgotPasswordResetSuccess());
      } else {
        emit(
          ForgotPasswordFailure(data['message'] ?? 'Failed to reset password'),
        );
      }
    } catch (e) {
      emit(ForgotPasswordFailure('Error: $e'));
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _storage.write(key: _tokenKey, value: event.token);
      await _storage.write(key: _roleKey, value: event.role);

      final decoded = JwtDecoder.decode(event.token);
      Map<String, dynamic> user = {
        "id": decoded["id"],
        "name": decoded["name"],
        "email": decoded["email"],
        "role": decoded["role"],
        "phoneNumber": decoded["phoneNumber"],
        "permanentAddress": decoded["permanentAddress"],
        "currentAddress": decoded["currentAddress"],
      };

      // Fetch profile
      try {
        final profile = await ProfileService.getProfile();
        user = {
          ...user,
          "id": profile["id"] ?? user["id"],
          "name": profile["name"] ?? user["name"],
          "email": profile["email"] ?? user["email"],
          "role": profile["role"] ?? user["role"],
          "dateOfBirth": profile["dateOfBirth"],
          "dateOfJoining": profile["dateOfJoining"],
          "phoneNumber": profile["phoneNumber"],
          "permanentAddress": profile["permanentAddress"],
          "currentAddress": profile["currentAddress"],
          "profileCompleted": profile["profileCompleted"],
          "phoneVerified": profile["phoneVerified"],
          "profilePic": profile["profilepic"],
          "photoIdUrl": profile["photoidurl"],
        };
      } catch (e) {
        emit(Unauthenticated());
        debugPrint("Failed to fetch profile on login: $e");
      }

      emit(
        Authenticated(
          token: event.token,
          role: event.role,
          user: user,
          resetRequired: false,
          isProfileSetupDone: user["profileCompleted"] == true,
        ),
      );
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  void _onLoginFailed(LoginFailed event, Emitter<AuthState> emit) async {
    debugPrint("Login failed recieved");

    // 🧹 Ensure old/stale tokens are cleared
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _userProfileKey);

    if (state is AuthError) {
      emit(Unauthenticated());
    } else {
      emit(AuthError(message: event.message));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _userProfileKey);
    emit(Unauthenticated());
  }

  Future<void> _onFetchProfileRequested(
    FetchProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is Authenticated) {
      final current = state as Authenticated;
      try {
        final profile = await ProfileService.getProfile();
        final updatedUser = {
          ...?current.user,
          "id": profile["id"] ?? current.user?["id"],
          "name": profile["name"] ?? current.user?["name"],
          "email": profile["email"] ?? current.user?["email"],
          "role": profile["role"] ?? current.user?["role"],
          "dateOfBirth": profile["dateOfBirth"] ?? current.user?["dateOfBirth"],
          "dateOfJoining":
              profile["dateOfJoining"] ?? current.user?["dateOfJoining"],
          "phoneNumber": profile["phoneNumber"] ?? current.user?["phoneNumber"],
          "permanentAddress":
              profile["permanentAddress"] ?? current.user?["permanentAddress"],
          "currentAddress":
              profile["currentAddress"] ?? current.user?["currentAddress"],
          "profileCompleted":
              profile["profileCompleted"] ?? current.user?["profileCompleted"],
          "phoneVerified":
              profile["phoneVerified"] ?? current.user?["phoneVerified"],
          "profilePic": profile["profilepic"],
          "photoIdUrl": profile["photoidurl"],
        };

        emit(
          Authenticated(
            token: current.token,
            role: current.role,
            user: updatedUser,
            resetRequired: current.resetRequired,
            isProfileSetupDone: profile["profileCompleted"] == true,
          ),
        );
      } catch (e) {
        emit(AuthError(message: e.toString()));
      }
    }
  }

  Future<void> _onUpdateUserRequested(
    UpdateUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is Authenticated) {
      final current = state as Authenticated;
      final updatedUser = {...?current.user, ...event.userData};
      final role = event.userData['role'] ?? current.role;
      final isProfileSetupDone = event.userData['profileCompleted'] == true
          ? true
          : current.isProfileSetupDone;

      // Save to storage
      final profileToSave = Map<String, dynamic>.from(updatedUser);
      profileToSave.removeWhere(
        (key, value) => value == null || (value is String && value.isEmpty),
      );
      await _storage.write(
        key: _userProfileKey,
        value: jsonEncode(profileToSave),
      );
      debugPrint(
        "UpdateUserRequested: profileCompleted = ${event.userData['profileCompleted']}",
      );
      debugPrint("Emitting isProfileSetupDone = $isProfileSetupDone");

      emit(
        Authenticated(
          token: current.token,
          role: role,
          user: updatedUser,
          resetRequired: current.resetRequired,
          isProfileSetupDone: isProfileSetupDone,
        ),
      );
    }
  }

  void _onSetResetRequired(SetResetRequired event, Emitter<AuthState> emit) {
    if (state is Authenticated) {
      final current = state as Authenticated;
      if (event.value == false) {
        emit(Unauthenticated()); // ✅ force logout
      } else {
        emit(
          Authenticated(
            token: current.token,
            role: current.role,
            user: current.user,
            resetRequired: event.value,
            isProfileSetupDone: current.isProfileSetupDone,
          ),
        );
      }
    } else {
      // Handle unauthenticated state (first login requires reset)
      emit(
        Authenticated(
          token: '',
          role: 'employee', // or default role if known
          user: {},
          resetRequired: event.value,
          isProfileSetupDone: false,
        ),
      );
    }
  }

  void _onSetProfileSetupDone(
    SetProfileSetupDone event,
    Emitter<AuthState> emit,
  ) {
    if (state is Authenticated) {
      final current = state as Authenticated;
      emit(
        Authenticated(
          token: current.token,
          role: current.role,
          user: current.user,
          resetRequired: current.resetRequired,
          isProfileSetupDone: event.value,
        ),
      );
    }
  }

  String? getToken() {
    if (state is Authenticated) {
      return (state as Authenticated).token;
    }
    return null;
  }

  bool isLoggedIn() {
    return state is Authenticated;
  }

  String? get userRole =>
      state is Authenticated ? (state as Authenticated).role : null;

  Map<String, dynamic>? get user =>
      state is Authenticated ? (state as Authenticated).user : null;

  bool get resetRequired =>
      state is Authenticated ? (state as Authenticated).resetRequired : false;

  bool get isProfileSetupDone => state is Authenticated
      ? (state as Authenticated).isProfileSetupDone
      : true;
}
