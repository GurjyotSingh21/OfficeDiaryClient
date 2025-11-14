import 'package:flutter_bloc/flutter_bloc.dart';
import '../../controllers/router/router.dart';
part 'meeting_event.dart';
part 'meeting_state.dart';

class MeetingBloc extends Bloc<MeetingEvent, MeetingState> {
  MeetingBloc() : super(const MeetingState()) {
    on<JoinMeetingEvent>((event, emit) {
      emit(
        state.copyWith(
          isNavigating: true,
          navigationTarget: event.userRole == 'admin'
              ? PathName.joinMeeting
              : PathName.empJoinMeeting,
        ),
      );
    });

    on<CreateMeetingEvent>((event, emit) {
      emit(
        state.copyWith(
          isNavigating: true,
          navigationTarget: event.userRole == 'admin'
              ? PathName.createMeeting
              : PathName.empCreateMeeting,
        ),
      );
    });
  }
}
