part of 'attendance_bloc.dart';

abstract class AttendanceState {}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceLoaded extends AttendanceState {
  final List<Map<String, dynamic>> clockedIn;
  final List<Map<String, dynamic>> clockedOut;
  final List<Map<String, dynamic>> notClockedIn;
  final List<Map<String, dynamic>> offlineTime;

  AttendanceLoaded({
    required this.clockedIn,
    required this.clockedOut,
    required this.notClockedIn,
    required this.offlineTime,
  });
}

class AttendanceError extends AttendanceState {
  final String message;
  AttendanceError(this.message);
}
