part of 'create_employee_bloc.dart';

abstract class CreateEmployeeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CreateEmployeeRequested extends CreateEmployeeEvent {
  final String name;
  final String email;
  final String role;

  CreateEmployeeRequested({
    required this.name,
    required this.email,
    required this.role,
  });

  @override
  List<Object?> get props => [name, email, role];
}
