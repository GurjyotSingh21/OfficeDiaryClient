part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthInit extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String token;
  final String role;

  const LoginRequested({required this.token, required this.role});
}

class LogoutRequested extends AuthEvent {}

class FetchProfileRequested extends AuthEvent {}

class UpdateUserRequested extends AuthEvent {
  final Map<String, dynamic> userData;

  const UpdateUserRequested({required this.userData});
}

class SetResetRequired extends AuthEvent {
  final bool value;

  const SetResetRequired({required this.value});
}

class SetProfileSetupDone extends AuthEvent {
  final bool value;

  const SetProfileSetupDone({required this.value});
}

class LoginFailed extends AuthEvent {
  final String message;

  const LoginFailed({required this.message});
}

class ResetRequiredDetected extends AuthEvent {
  final String email;
  final String currentPassword;

  const ResetRequiredDetected({
    required this.email,
    required this.currentPassword,
  });

  @override
  List<Object?> get props => [email, currentPassword];
}

class ForgotPasswordIdentifierSubmitted extends AuthEvent {
  final String identifier;
  const ForgotPasswordIdentifierSubmitted(this.identifier);
}

class ForgotPasswordOtpSubmitted extends AuthEvent {
  final String identifier;
  final String otp;
  const ForgotPasswordOtpSubmitted(this.identifier, this.otp);
}

class ForgotPasswordNewPasswordSubmitted extends AuthEvent {
  final String identifier;
  final String newPassword;
  const ForgotPasswordNewPasswordSubmitted({
    required this.identifier,
    required this.newPassword,
  });
}
