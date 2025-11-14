part of 'meeting_bloc.dart';

abstract class MeetingEvent {}

class JoinMeetingEvent extends MeetingEvent {
  final String userRole;

  JoinMeetingEvent({required this.userRole});
}

class CreateMeetingEvent extends MeetingEvent {
  final String userRole;

  CreateMeetingEvent({required this.userRole});
}
