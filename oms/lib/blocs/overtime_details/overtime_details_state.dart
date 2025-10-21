part of 'overtime_details_bloc.dart';

abstract class OvertimeDetailState {}

class OvertimeDetailLoading extends OvertimeDetailState {}

class OvertimeDetailLoaded extends OvertimeDetailState {
  final bool isOvertimeIn;
  final bool isOvertimeOut;
  final List<dynamic> records;
  final String timeToday;
  final Map<String, dynamic> workedHours;
  OvertimeDetailLoaded({
    required this.isOvertimeIn,
    required this.isOvertimeOut,
    required this.records,
    required this.timeToday,
    required this.workedHours,
  });
}

class OvertimeDetailError extends OvertimeDetailState {
  final String message;
  OvertimeDetailError(this.message);
}

class OvertimeInSuccess extends OvertimeDetailState {}

class OvertimeInFailure extends OvertimeDetailState {
  final String message;
  OvertimeInFailure(this.message);
}

class OvertimeOutSuccess extends OvertimeDetailState {}

class OvertimeOutFailure extends OvertimeDetailState {
  final String message;
  OvertimeOutFailure(this.message);
}
