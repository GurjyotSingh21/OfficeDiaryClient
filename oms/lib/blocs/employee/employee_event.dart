part of 'employee_bloc.dart';

abstract class EmployeeEvent extends Equatable {
  const EmployeeEvent();
  @override
  List<Object?> get props => [];
}

class FetchEmployees extends EmployeeEvent {}

class BlockEmployeeEvent extends EmployeeEvent {
  final int userId;
  const BlockEmployeeEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UnblockEmployeeEvent extends EmployeeEvent {
  final int userId;
  const UnblockEmployeeEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class DeleteEmployeeEvent extends EmployeeEvent {
  final int userId;
  const DeleteEmployeeEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
