part of 'attendance_bloc.dart';

abstract class AttendanceState {}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceError extends AttendanceState {
  final String message;
  AttendanceError(this.message);
}

// ✅ Full data for home screen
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

// ✅ Partial states for individual screens
class ClockedInLoaded extends AttendanceState {
  final List<Map<String, dynamic>> clockedIn;
  ClockedInLoaded(this.clockedIn);
}

class ClockedOutLoaded extends AttendanceState {
  final List<Map<String, dynamic>> clockedOut;
  ClockedOutLoaded(this.clockedOut);
}

class NotClockedInLoaded extends AttendanceState {
  final List<Map<String, dynamic>> notClockedIn;
  NotClockedInLoaded(this.notClockedIn);
}

class OfflineTimeLoaded extends AttendanceState {
  final List<Map<String, dynamic>> offlineTime;
  OfflineTimeLoaded(this.offlineTime);
}
