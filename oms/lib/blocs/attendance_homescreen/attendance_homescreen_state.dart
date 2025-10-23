part of 'attendance_homescreen_bloc.dart';

abstract class AttendanceHomescreenState {}

class AttendanceHomescreenInitial extends AttendanceHomescreenState {}

class AttendanceHomescreenLoading extends AttendanceHomescreenState {}

class AttendanceHomescreenError extends AttendanceHomescreenState {
  final String message;
  AttendanceHomescreenError(this.message);
}

// ✅ Full data for home screen
class AttendanceHomescreenLoaded extends AttendanceHomescreenState {
  final List<Map<String, dynamic>> clockedIn;
  final List<Map<String, dynamic>> clockedOut;
  final List<Map<String, dynamic>> notClockedIn;
  final List<Map<String, dynamic>> offlineTime;

  AttendanceHomescreenLoaded({
    required this.clockedIn,
    required this.clockedOut,
    required this.notClockedIn,
    required this.offlineTime,
  });
}
