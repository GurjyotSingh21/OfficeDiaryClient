part of 'create_meeting_bloc.dart';

abstract class CreateMeetingEvent extends Equatable {
  const CreateMeetingEvent();

  @override
  List<Object?> get props => [];
}

class CreateMeetingRequested extends CreateMeetingEvent {
  final String? hostId;
  final String? title;

  const CreateMeetingRequested({this.hostId, this.title});

  @override
  List<Object?> get props => [hostId, title];
}
