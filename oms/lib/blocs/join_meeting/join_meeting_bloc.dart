// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../controllers/services/meeting_service.dart';
// part 'join_meeting_event.dart';
// part 'join_meeting_state.dart';

// class JoinMeetingBloc extends Bloc<JoinMeetingEvent, JoinMeetingState> {
//   final MeetingService meetingService;

//   JoinMeetingBloc(this.meetingService) : super(const JoinMeetingState()) {
//     on<ToggleMicEvent>((event, emit) {
//       emit(state.copyWith(micEnabled: event.enabled));
//     });

//     on<ToggleCameraEvent>((event, emit) {
//       emit(state.copyWith(cameraEnabled: event.enabled));
//     });

//     on<SubmitJoinMeetingEvent>(_onSubmitJoinMeeting);
//   }

//   Future<void> _onSubmitJoinMeeting(
//     SubmitJoinMeetingEvent event,
//     Emitter<JoinMeetingState> emit,
//   ) async {
//     emit(state.copyWith(errorMessage: null, navigateToMeeting: false));

//     try {
//       final response = await meetingService.joinMeeting(
//         meetingId: event.meetingId,
//         userId: event.userId,
//       );

//       if (response['success'] == true) {
//         // success, proceed to meeting
//         emit(
//           state.copyWith(
//             meetingId: event.meetingId,
//             displayName: event.displayName,
//             navigateToMeeting: true,
//           ),
//         );
//       } else {
//         emit(state.copyWith(errorMessage: response['message']));
//       }
//     } catch (e) {
//       emit(state.copyWith(errorMessage: 'Failed to join meeting: $e'));
//     }
//   }
// }

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import '../../controllers/services/meeting_service.dart';
import '../../controllers/services/socket_service.dart';

part 'join_meeting_event.dart';
part 'join_meeting_state.dart';

class JoinMeetingBloc extends Bloc<JoinMeetingEvent, JoinMeetingState> {
  final MeetingService meetingService;
  final SocketService _socketService = SocketService(); // Singleton instance

  JoinMeetingBloc(this.meetingService) : super(const JoinMeetingState()) {
    on<ToggleMicEvent>((event, emit) {
      emit(state.copyWith(micEnabled: event.enabled));
    });

    on<ToggleCameraEvent>((event, emit) {
      emit(state.copyWith(cameraEnabled: event.enabled));
    });

    on<SubmitJoinMeetingEvent>(_onSubmitJoinMeeting);
  }

  Future<void> _onSubmitJoinMeeting(
    SubmitJoinMeetingEvent event,
    Emitter<JoinMeetingState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        navigateToMeeting: false,
      ),
    );

    try {
      debugPrint("🔹 Attempting to join meeting ${event.meetingId}...");

      final response = await meetingService.joinMeeting(
        meetingId: event.meetingId,
        userId: event.userId,
      );

      if (response['success'] == true) {
        debugPrint("✅ Backend join successful, connecting to socket...");

        //🔹 Connect to socket for real-time meeting events
        _socketService.connect(
          meetingId: event.meetingId,
          userId: event.userId,
          userName: event.displayName,
        );

        emit(
          state.copyWith(
            meetingId: event.meetingId,
            displayName: event.displayName,
            navigateToMeeting: true,
            isLoading: false,
          ),
        );
      } else {
        emit(
          state.copyWith(
            errorMessage: response['message'] ?? 'Unknown error occurred.',
            isLoading: false,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Join meeting failed: $e");
      emit(
        state.copyWith(
          errorMessage: 'Failed to join meeting: $e',
          isLoading: false,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    // Optional: disconnect socket when bloc closes
    _socketService.disconnect();
    return super.close();
  }
}
