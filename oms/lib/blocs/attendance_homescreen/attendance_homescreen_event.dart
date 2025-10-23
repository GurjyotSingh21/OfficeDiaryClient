part of 'attendance_homescreen_bloc.dart';

abstract class AttendanceHomescreenEvent {}

class FetchAttendanceHomescreenData extends AttendanceHomescreenEvent {
  final String? period; // e.g. "today", "yesterday", "week", "month"

  FetchAttendanceHomescreenData({this.period});
}
