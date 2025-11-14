part of 'create_meeting_bloc.dart';

abstract class CreateMeetingState extends Equatable {
  const CreateMeetingState();

  @override
  List<Object?> get props => [];
}

class CreateMeetingInitial extends CreateMeetingState {}

class CreateMeetingLoading extends CreateMeetingState {}

class CreateMeetingSuccess extends CreateMeetingState {
  final String meetingLink;
  final String meetingId;
  final String title;

  const CreateMeetingSuccess({
    required this.meetingLink,
    required this.meetingId,
    required this.title,
  });

  @override
  List<Object?> get props => [meetingLink, meetingId, title];
}

class CreateMeetingFailure extends CreateMeetingState {
  final String message;
  const CreateMeetingFailure(this.message);

  @override
  List<Object?> get props => [message];
}
