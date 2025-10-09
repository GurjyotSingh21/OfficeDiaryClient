part of 'attendance_details_bloc.dart';

abstract class AttendanceDetailEvent {}

class LoadAttendanceStatus extends AttendanceDetailEvent {}

class LoadAttendanceSummary extends AttendanceDetailEvent {}

class ClockInRequested extends AttendanceDetailEvent {}

class ClockOutRequested extends AttendanceDetailEvent {}
