// part of 'in_meet_bloc.dart';

// class InMeetState extends Equatable {
//   final bool isMuted;
//   final bool isVideoOn;
//   final bool isHandRaised;
//   final bool isRecordingVisible;
//   final List<Map<String, String>> participants;

//   const InMeetState({
//     this.isMuted = false,
//     this.isVideoOn = true,
//     this.isHandRaised = false,
//     this.isRecordingVisible = true,
//     this.participants = const [],
//   });

//   InMeetState copyWith({
//     bool? isMuted,
//     bool? isVideoOn,
//     bool? isHandRaised,
//     bool? isRecordingVisible,
//     List<Map<String, String>>? participants,
//   }) {
//     return InMeetState(
//       isMuted: isMuted ?? this.isMuted,
//       isVideoOn: isVideoOn ?? this.isVideoOn,
//       isHandRaised: isHandRaised ?? this.isHandRaised,
//       isRecordingVisible: isRecordingVisible ?? this.isRecordingVisible,
//       participants: participants ?? this.participants,
//     );
//   }

//   @override
//   List<Object?> get props => [
//     isMuted,
//     isVideoOn,
//     isHandRaised,
//     isRecordingVisible,
//     participants,
//   ];
// }

part of 'in_meet_bloc.dart';

class InMeetState extends Equatable {
  final bool isMuted;
  final bool isVideoOn;
  final bool isHandRaised;
  final bool isRecordingVisible;
  final List<Map<String, String>> participants;
  final bool isLoading;
  final String? errorMessage;

  const InMeetState({
    this.isMuted = false,
    this.isVideoOn = true,
    this.isHandRaised = false,
    this.isRecordingVisible = true,
    this.participants = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  InMeetState copyWith({
    bool? isMuted,
    bool? isVideoOn,
    bool? isHandRaised,
    bool? isRecordingVisible,
    List<Map<String, String>>? participants,
    bool? isLoading,
    String? errorMessage,
  }) {
    return InMeetState(
      isMuted: isMuted ?? this.isMuted,
      isVideoOn: isVideoOn ?? this.isVideoOn,
      isHandRaised: isHandRaised ?? this.isHandRaised,
      isRecordingVisible: isRecordingVisible ?? this.isRecordingVisible,
      participants: participants ?? this.participants,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isMuted,
    isVideoOn,
    isHandRaised,
    isRecordingVisible,
    participants,
    isLoading,
    errorMessage,
  ];
}
