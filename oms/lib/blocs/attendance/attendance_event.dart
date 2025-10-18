part of 'attendance_bloc.dart';

abstract class AttendanceEvent {}

class FetchAttendanceData extends AttendanceEvent {
  final String? period; // e.g. "today", "yesterday", "week", "month"

  FetchAttendanceData({this.period});
}
