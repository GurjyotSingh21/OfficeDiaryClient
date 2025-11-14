import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '/controllers/services/meeting_service.dart';

part 'create_meeting_event.dart';
part 'create_meeting_state.dart';

class CreateMeetingBloc extends Bloc<CreateMeetingEvent, CreateMeetingState> {
  final MeetingService meetingService;

  CreateMeetingBloc(this.meetingService) : super(CreateMeetingInitial()) {
    on<CreateMeetingRequested>(_onCreateMeetingRequested);
  }

  Future<void> _onCreateMeetingRequested(
    CreateMeetingRequested event,
    Emitter<CreateMeetingState> emit,
  ) async {
    emit(CreateMeetingLoading());

    final response = await meetingService.createMeeting(
      hostId: event.hostId,
      title: event.title,
    );

    if (response['success'] == true) {
      emit(
        CreateMeetingSuccess(
          meetingLink: response['meetingLink'],
          meetingId: response['meetingId'].toString(),
          title: response['title'],
        ),
      );
    } else {
      emit(CreateMeetingFailure(response['message']));
    }
  }
}
