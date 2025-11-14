part of 'join_meeting_bloc.dart';

class JoinMeetingState {
  final bool micEnabled;
  final bool cameraEnabled;
  final String? meetingId;
  final String? userId;
  final String? displayName;
  final String? errorMessage;
  final bool navigateToMeeting;
  final bool isLoading;

  const JoinMeetingState({
    this.micEnabled = true,
    this.cameraEnabled = true,
    this.meetingId,
    this.userId,
    this.displayName,
    this.errorMessage,
    this.navigateToMeeting = false,
    this.isLoading = false,
  });

  JoinMeetingState copyWith({
    bool? micEnabled,
    bool? cameraEnabled,
    String? meetingId,
    String? userId,
    String? displayName,
    String? errorMessage,
    bool? navigateToMeeting,
    bool? isLoading,
  }) {
    return JoinMeetingState(
      micEnabled: micEnabled ?? this.micEnabled,
      cameraEnabled: cameraEnabled ?? this.cameraEnabled,
      meetingId: meetingId ?? this.meetingId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      errorMessage: errorMessage,
      navigateToMeeting: navigateToMeeting ?? false,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
