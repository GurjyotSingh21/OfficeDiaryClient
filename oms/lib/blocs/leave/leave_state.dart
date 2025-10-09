part of 'leave_bloc.dart';

abstract class LeaveState {}

class LeaveInitial extends LeaveState {}

class LeaveLoading extends LeaveState {}

class LeaveLoaded extends LeaveState {
  final List<LeaveModel> leaves;
  LeaveLoaded(this.leaves);
}

class LeaveError extends LeaveState {
  final String message;
  LeaveError(this.message);
}
