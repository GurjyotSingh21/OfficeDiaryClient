part of 'join_meeting_bloc.dart';

abstract class JoinMeetingEvent {}

class ToggleMicEvent extends JoinMeetingEvent {
  final bool enabled;
  ToggleMicEvent(this.enabled);
}

class ToggleCameraEvent extends JoinMeetingEvent {
  final bool enabled;
  ToggleCameraEvent(this.enabled);
}

class SubmitJoinMeetingEvent extends JoinMeetingEvent {
  final String meetingId;
  final String userId;
  final String displayName;

  SubmitJoinMeetingEvent({
    required this.meetingId,
    required this.userId,
    required this.displayName,
  });
}
