part of 'attendance_bloc.dart';

abstract class AttendanceEvent {}

class FetchAttendanceData extends AttendanceEvent {
  final String? period; // e.g. "today", "yesterday", "week", "month"

  FetchAttendanceData({this.period});
}

class FetchClockedIn extends AttendanceEvent {}

class FetchClockedOut extends AttendanceEvent {}

class FetchNotClockedIn extends AttendanceEvent {}

class FetchOfflineTime extends AttendanceEvent {
  final String period;
  FetchOfflineTime(this.period);
}
