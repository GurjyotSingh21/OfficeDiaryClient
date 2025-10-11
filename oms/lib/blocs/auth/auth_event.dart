part of 'auth_bloc.dart';

abstract class AuthEvent {}

class AuthInit extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String token;
  final String role;

  LoginRequested({required this.token, required this.role});
}

class LogoutRequested extends AuthEvent {}

class FetchProfileRequested extends AuthEvent {}

class UpdateUserRequested extends AuthEvent {
  final Map<String, dynamic> userData;

  UpdateUserRequested({required this.userData});
}

class SetResetRequired extends AuthEvent {
  final bool value;

  SetResetRequired({required this.value});
}

class SetProfileSetupDone extends AuthEvent {
  final bool value;

  SetProfileSetupDone({required this.value});
}

class LoginFailed extends AuthEvent {
  final String message;

  LoginFailed({required this.message});
}

class ResetRequiredDetected extends AuthEvent {
  final String email;
  final String currentPassword;

  ResetRequiredDetected({required this.email, required this.currentPassword});

  @override
  List<Object?> get props => [email, currentPassword];
}
