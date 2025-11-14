// part of 'in_meet_bloc.dart';

// abstract class InMeetEvent extends Equatable {
//   const InMeetEvent();

//   @override
//   List<Object?> get props => [];
// }

// /// 🔊 Toggle microphone mute/unmute
// class ToggleMute extends InMeetEvent {}

// /// 🎥 Toggle video on/off
// class ToggleVideo extends InMeetEvent {}

// /// ✋ Raise/lower hand
// class ToggleHandRaise extends InMeetEvent {}

// /// 🚪 Leave meeting
// class LeaveMeeting extends InMeetEvent {
//   final String meetingId;
//   final String userId;

//   const LeaveMeeting({required this.meetingId, required this.userId});

//   @override
//   List<Object?> get props => [meetingId, userId];
// }

// /// 📋 Copy meeting ID (handled by UI)
// class CopyMeetingId extends InMeetEvent {}

// /// 🔴 Blink recording indicator
// class ToggleRecordingIndicator extends InMeetEvent {}

// /// 🔇 Mute another participant
// class MuteParticipant extends InMeetEvent {
//   final String participantName;
//   const MuteParticipant(this.participantName);

//   @override
//   List<Object?> get props => [participantName];
// }

// /// 👥 Triggered when a participant joins (from socket)
// class ParticipantJoined extends InMeetEvent {
//   final String name;
//   const ParticipantJoined(this.name);

//   @override
//   List<Object?> get props => [name];
// }

// /// 🚪 Triggered when a participant leaves (from socket)
// class ParticipantLeft extends InMeetEvent {
//   final String name;
//   const ParticipantLeft(this.name);

//   @override
//   List<Object?> get props => [name];
// }

// class AddCurrentUser extends InMeetEvent {
//   final String userId;
//   const AddCurrentUser(this.userId);

//   @override
//   List<Object?> get props => [userId];
// }

part of 'in_meet_bloc.dart';

abstract class InMeetEvent extends Equatable {
  const InMeetEvent();

  @override
  List<Object?> get props => [];
}

class ToggleMute extends InMeetEvent {}

class ToggleVideo extends InMeetEvent {}

class ToggleHandRaise extends InMeetEvent {}

class MuteParticipant extends InMeetEvent {
  final String participantName;
  const MuteParticipant(this.participantName);
}

class ToggleRecordingIndicator extends InMeetEvent {}

class LeaveMeeting extends InMeetEvent {
  final String meetingId;
  final String userId;
  final String displayName;
  const LeaveMeeting({
    required this.meetingId,
    required this.userId,
    required this.displayName,
  });
}

class CopyMeetingId extends InMeetEvent {}

class AddCurrentUser extends InMeetEvent {
  final String userId;
  const AddCurrentUser(this.userId);
}

class ParticipantJoined extends InMeetEvent {
  final String userId;
  final String userName;
  const ParticipantJoined(this.userId, this.userName);

  @override
  List<Object?> get props => [userId, userName];
}

class ParticipantLeft extends InMeetEvent {
  final String userId;
  const ParticipantLeft(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LoadExistingParticipants extends InMeetEvent {
  final List<Map<String, String>> participants;
  const LoadExistingParticipants(this.participants);

  @override
  List<Object?> get props => [participants];
}
