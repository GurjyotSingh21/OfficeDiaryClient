part of 'attendance_details_bloc.dart';

abstract class AttendanceDetailState {}

class AttendanceDetailLoading extends AttendanceDetailState {}

class AttendanceDetailLoaded extends AttendanceDetailState {
  final bool isClockedIn;
  final bool isClockedOut;
  final List<Map<String, dynamic>> records;
  final String timeToday;
  final Map<String, dynamic> workedHours;
  AttendanceDetailLoaded({
    required this.isClockedIn,
    required this.isClockedOut,
    required this.records,
    required this.timeToday,
    required this.workedHours,
  });
}

class AttendanceDetailError extends AttendanceDetailState {
  final String message;
  AttendanceDetailError(this.message);
}

class ClockInSuccess extends AttendanceDetailState {}

class ClockInFailure extends AttendanceDetailState {
  final String message;
  ClockInFailure(this.message);
}

class ClockOutSuccess extends AttendanceDetailState {}

class ClockOutFailure extends AttendanceDetailState {
  final String message;
  ClockOutFailure(this.message);
}
