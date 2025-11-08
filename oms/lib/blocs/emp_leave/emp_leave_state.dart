part of 'emp_leave_bloc.dart';

abstract class LeaveState extends Equatable {
  const LeaveState();

  @override
  List<Object?> get props => [];
}

class LeaveInitial extends LeaveState {}

class LeaveLoading extends LeaveState {}

class LeaveLoaded extends LeaveState {
  final List<LeaveModel> leaves;
  final bool isLoading;

  const LeaveLoaded({
    required this.leaves,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [leaves, isLoading];
}

class LeaveFailure extends LeaveState {
  final String error;

  const LeaveFailure(this.error);

  @override
  List<Object?> get props => [error];
}