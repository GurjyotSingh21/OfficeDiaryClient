part of 'leave_bloc.dart';

abstract class LeaveEvent {}

class FetchLeaveData extends LeaveEvent {
  final String userId;
  final String email;

  FetchLeaveData({required this.userId, required this.email});
}
