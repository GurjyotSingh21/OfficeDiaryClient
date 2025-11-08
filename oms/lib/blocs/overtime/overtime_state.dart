part of 'overtime_bloc.dart';

abstract class OvertimeState {}

class OvertimeLoading extends OvertimeState {}

class OvertimeError extends OvertimeState {
  final String message;
  OvertimeError(this.message);
}

class OvertimeLoaded extends OvertimeState {
  final Map<String, dynamic> overtimeIn;
  final Map<String, dynamic> overtimeOut;

  OvertimeLoaded({required this.overtimeIn, required this.overtimeOut});
}
