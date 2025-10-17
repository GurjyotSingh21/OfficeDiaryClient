part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  bool get isLoggedIn => this is Authenticated;

  String? get userRole =>
      this is Authenticated ? (this as Authenticated).role : null;

  bool get resetRequired =>
      this is Authenticated ? (this as Authenticated).resetRequired : false;

  bool get isProfileSetupDone =>
      this is Authenticated ? (this as Authenticated).isProfileSetupDone : true;
  String? get userId {
    if (this case Authenticated(:final user)) {
      return user?["id"]?.toString();
    }
    return null;
  }

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final String token;
  final String role;
  final Map<String, dynamic>? user;
  @override
  final bool resetRequired;
  @override
  final bool isProfileSetupDone;

  Authenticated({
    required this.token,
    required this.role,
    this.user,
    this.resetRequired = false,
    this.isProfileSetupDone = true,
  });
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  AuthError({required this.message});
}

class PasswordResetRequired extends AuthState {
  final String email;
  final String currentPassword;

  PasswordResetRequired({required this.email, required this.currentPassword});

  @override
  List<Object?> get props => [email, currentPassword];
}

class ForgotPasswordLoading extends AuthState {}

class ForgotPasswordFailure extends AuthState {
  final String message;
  ForgotPasswordFailure(this.message);
}

class ForgotPasswordIdentifierSent extends AuthState {}

class ForgotPasswordOtpVerified extends AuthState {}

class ForgotPasswordResetSuccess extends AuthState {}
