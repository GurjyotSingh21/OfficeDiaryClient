part of 'create_employee_bloc.dart';

abstract class CreateEmployeeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CreateEmployeeInitial extends CreateEmployeeState {}

class CreateEmployeeLoading extends CreateEmployeeState {}

class CreateEmployeeSuccess extends CreateEmployeeState {
  final String email;
  final String generatedPassword;

  CreateEmployeeSuccess({required this.email, required this.generatedPassword});

  @override
  List<Object?> get props => [email, generatedPassword];
}

class CreateEmployeeFailure extends CreateEmployeeState {
  final String message;
  CreateEmployeeFailure(this.message);

  @override
  List<Object?> get props => [message];
}
