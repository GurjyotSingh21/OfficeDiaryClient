part of 'meeting_bloc.dart';

class MeetingState {
  final bool isNavigating;
  final String? navigationTarget;

  const MeetingState({this.isNavigating = false, this.navigationTarget});

  MeetingState copyWith({bool? isNavigating, String? navigationTarget}) {
    return MeetingState(
      isNavigating: isNavigating ?? this.isNavigating,
      navigationTarget: navigationTarget ?? this.navigationTarget,
    );
  }
}
