// import 'dart:async';
// import 'package:bloc/bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import '../../controllers/services/socket_service.dart';

// part 'in_meet_event.dart';
// part 'in_meet_state.dart';

// class InMeetBloc extends Bloc<InMeetEvent, InMeetState> {
//   final SocketService _socketService = SocketService();
//   Timer? _blinkTimer;

//   InMeetBloc() : super(const InMeetState()) {
//     on<ToggleMute>(_onToggleMute);
//     on<ToggleVideo>(_onToggleVideo);
//     on<ToggleHandRaise>(_onToggleHandRaise);
//     on<MuteParticipant>(_onMuteParticipant);
//     on<ToggleRecordingIndicator>(_onToggleRecording);
//     on<LeaveMeeting>(_onLeaveMeeting);
//     on<CopyMeetingId>((event, emit) {}); // handled by UI

//     // Participant-related events
//     on<ParticipantJoined>(_onParticipantJoined);
//     on<ParticipantLeft>(_onParticipantLeft);
//     on<AddCurrentUser>(_onAddCurrentUser);

//     // 🔴 Blink recording indicator every 600ms
//     _blinkTimer = Timer.periodic(
//       const Duration(milliseconds: 600),
//       (_) => add(ToggleRecordingIndicator()),
//     );

//     // 🧠 Attach backend socket listeners
//     _setupSocketListeners();
//   }

//   // ======================================================
//   // 🔹 UI Interaction Events
//   // ======================================================

//   void _onToggleMute(ToggleMute event, Emitter<InMeetState> emit) {
//     emit(state.copyWith(isMuted: !state.isMuted));
//   }

//   void _onToggleVideo(ToggleVideo event, Emitter<InMeetState> emit) {
//     emit(state.copyWith(isVideoOn: !state.isVideoOn));
//   }

//   void _onToggleHandRaise(ToggleHandRaise event, Emitter<InMeetState> emit) {
//     emit(state.copyWith(isHandRaised: !state.isHandRaised));
//   }

//   void _onToggleRecording(
//     ToggleRecordingIndicator event,
//     Emitter<InMeetState> emit,
//   ) {
//     emit(state.copyWith(isRecordingVisible: !state.isRecordingVisible));
//   }

//   void _onMuteParticipant(MuteParticipant event, Emitter<InMeetState> emit) {
//     _socketService.emit("MUTE_USER", {"userId": event.participantName});
//     debugPrint("🔇 Mute signal sent for ${event.participantName}");
//   }

//   void _onLeaveMeeting(LeaveMeeting event, Emitter<InMeetState> emit) {
//     _blinkTimer?.cancel();
//     _socketService.disconnect();
//     debugPrint("👋 Left meeting ${event.meetingId}");
//   }

//   // ======================================================
//   // 🔹 Real-Time Participant Handlers
//   // ======================================================

//   void _onParticipantJoined(
//     ParticipantJoined event,
//     Emitter<InMeetState> emit,
//   ) {
//     final exists = state.participants.any((p) => p["name"] == event.name);
//     if (exists) return;

//     final updated = List<Map<String, String>>.from(state.participants)
//       ..add({
//         "initials": event.name.isNotEmpty
//             ? event.name.characters.first.toUpperCase()
//             : "U",
//         "name": event.name,
//       });

//     emit(state.copyWith(participants: updated));
//     debugPrint("✅ ${event.name} added to participants list");
//   }

//   void _onParticipantLeft(ParticipantLeft event, Emitter<InMeetState> emit) {
//     final updated = state.participants
//         .where((p) => p["name"] != event.name)
//         .toList();
//     emit(state.copyWith(participants: updated));
//     debugPrint("🚪 ${event.name} removed from participants list");
//   }

//   /// 🔹 Adds the current user to participant list (locally)
//   void _onAddCurrentUser(AddCurrentUser event, Emitter<InMeetState> emit) {
//     final exists = state.participants.any((p) => p["name"] == event.userId);
//     if (exists) return;

//     final updated = List<Map<String, String>>.from(state.participants)
//       ..add({
//         "initials": event.userId.isNotEmpty
//             ? event.userId.characters.first.toUpperCase()
//             : "U",
//         "name": "${event.userId} (You)",
//       });

//     emit(state.copyWith(participants: updated));
//     debugPrint("🙋 Added current user (${event.userId}) to participants");
//   }

//   // ======================================================
//   // 🔹 Socket Listeners (Backend Events)
//   // ======================================================

//   void _setupSocketListeners() {
//     // Clear existing listeners (avoid duplicate bindings)
//     _socketService.socket?.off("USER_JOINED");
//     _socketService.socket?.off("disconnect");

//     // 🔸 Listen for USER_JOINED (backend event)
//     _socketService.onUserJoined((data) {
//       print("User Info: $data");
//       try {
//         final userName = data["userName"]?.toString() ?? "Unknown";
//         debugPrint("👋 USER_JOINED event received: $userName");
//         add(ParticipantJoined(userName));
//       } catch (e) {
//         debugPrint("⚠️ Error parsing USER_JOINED event: $e");
//       }
//     });

//     // 🔸 Listen for disconnect (user leaving)
//     _socketService.onDisconnect(() {
//       debugPrint("🚪 Disconnect event — a participant left");
//     });
//   }

//   // ======================================================
//   // 🔹 Cleanup
//   // ======================================================

//   @override
//   Future<void> close() {
//     _blinkTimer?.cancel();
//     _socketService.disconnect();
//     return super.close();
//   }
// }

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../controllers/services/socket_service.dart';

part 'in_meet_event.dart';
part 'in_meet_state.dart';

class InMeetBloc extends Bloc<InMeetEvent, InMeetState> {
  final SocketService _socketService = SocketService();
  Timer? _blinkTimer;

  InMeetBloc() : super(const InMeetState()) {
    on<ToggleMute>(_onToggleMute);
    on<ToggleVideo>(_onToggleVideo);
    on<ToggleHandRaise>(_onToggleHandRaise);
    on<MuteParticipant>(_onMuteParticipant);
    on<ToggleRecordingIndicator>(_onToggleRecording);
    on<LeaveMeeting>(_onLeaveMeeting);
    on<CopyMeetingId>((event, emit) {}); // handled by UI

    // Real-time participant handlers
    on<AddCurrentUser>(_onAddCurrentUser);
    on<ParticipantJoined>(_onParticipantJoined);
    on<ParticipantLeft>(_onParticipantLeft);
    on<LoadExistingParticipants>(_onLoadExistingParticipants);

    // 🔴 Blink recording indicator periodically
    _blinkTimer = Timer.periodic(
      const Duration(milliseconds: 600),
      (_) => add(ToggleRecordingIndicator()),
    );

    // 🧠 Attach backend socket listeners
    _setupSocketListeners();
  }

  // ======================================================
  // 🔹 UI Interaction Events
  // ======================================================

  void _onToggleMute(ToggleMute event, Emitter<InMeetState> emit) {
    emit(state.copyWith(isMuted: !state.isMuted));
  }

  void _onToggleVideo(ToggleVideo event, Emitter<InMeetState> emit) {
    emit(state.copyWith(isVideoOn: !state.isVideoOn));
  }

  void _onToggleHandRaise(ToggleHandRaise event, Emitter<InMeetState> emit) {
    emit(state.copyWith(isHandRaised: !state.isHandRaised));
  }

  void _onToggleRecording(
    ToggleRecordingIndicator event,
    Emitter<InMeetState> emit,
  ) {
    emit(state.copyWith(isRecordingVisible: !state.isRecordingVisible));
  }

  void _onMuteParticipant(MuteParticipant event, Emitter<InMeetState> emit) {
    _socketService.emit("MUTE_USER", {"userId": event.participantName});
    debugPrint("🔇 Mute signal sent for ${event.participantName}");
  }

  void _onLeaveMeeting(LeaveMeeting event, Emitter<InMeetState> emit) {
    _blinkTimer?.cancel();
    _socketService.emitLeaveMeeting(
      event.meetingId,
      event.userId,
      event.displayName,
    );
    _socketService.disconnect();
    debugPrint("👋 ${event.userId} left meeting ${event.meetingId}");
  }

  // ======================================================
  // 🔹 Participant Management
  // ======================================================

  /// Add current user to the participant list
  void _onAddCurrentUser(AddCurrentUser event, Emitter<InMeetState> emit) {
    final exists = state.participants.any((p) => p["id"] == event.userId);
    if (exists) return;

    final updated = List<Map<String, String>>.from(state.participants)
      ..add({
        "initials": event.userId.characters.first.toUpperCase(),
        "name": "${event.userId} (You)",
      });

    emit(state.copyWith(participants: updated));
    debugPrint("🙋 Added current user (${event.userId}) to participants");
  }

  /// Add a new participant when USER_JOINED is received
  void _onParticipantJoined(
    ParticipantJoined event,
    Emitter<InMeetState> emit,
  ) {
    final exists = state.participants.any((p) => p["id"] == event.userId);
    if (exists) return;

    final updated = List<Map<String, String>>.from(state.participants)
      ..add({
        "id": event.userId,
        "name": event.userName,
        "initials": event.userName.isNotEmpty
            ? event.userName.characters.first.toUpperCase()
            : "U",
      });

    emit(state.copyWith(participants: updated));
    debugPrint(
      "✅ ${event.userName} (ID: ${event.userId}) added to participants",
    );
  }

  /// Remove participant when USER_LEFT is received
  void _onParticipantLeft(ParticipantLeft event, Emitter<InMeetState> emit) {
    final updated = state.participants
        .where((p) => p["id"] != event.userId)
        .toList();

    emit(state.copyWith(participants: updated));
    debugPrint("🚪 User ID ${event.userId} removed from participants list");
  }

  /// Load all existing participants sent by the backend
  void _onLoadExistingParticipants(
    LoadExistingParticipants event,
    Emitter<InMeetState> emit,
  ) {
    final existing = List<Map<String, String>>.from(state.participants);

    for (final user in event.participants) {
      final alreadyExists = existing.any((p) => p["id"] == user["id"]);
      if (!alreadyExists) {
        existing.add(user);
      }
    }

    emit(state.copyWith(participants: existing));
    debugPrint("👥 Loaded existing participants (merged): $existing");
  }

  // ======================================================
  // 🔹 Socket Listeners
  // ======================================================

  void _setupSocketListeners() {
    // Remove any existing event listeners
    _socketService.socket?.off("EXISTING_PARTICIPANTS");
    _socketService.socket?.off("USER_JOINED");
    _socketService.socket?.off("USER_LEFT");

    // 🟡 Existing Participants
    _socketService.onExistingParticipants((data) {
      try {
        if (data is List) {
          final List<Map<String, String>> existingUsers = [];

          for (final item in data) {
            if (item is Map) {
              final userId = item["userId"]?.toString() ?? "Unknown";
              final userName = item["userName"]?.toString() ?? userId;
              final initials = (userName.isNotEmpty
                  ? userName.characters.first.toUpperCase()
                  : "U");

              existingUsers.add({
                "id": userId,
                "name": userName,
                "initials": initials,
              });
            }
          }

          debugPrint("👥 Parsed existing participants: $existingUsers");
          add(LoadExistingParticipants(existingUsers));
        } else {
          debugPrint("⚠️ Unexpected EXISTING_PARTICIPANTS format: $data");
        }
      } catch (e, stack) {
        debugPrint("❌ Error parsing EXISTING_PARTICIPANTS: $e");
        debugPrint(stack.toString());
      }
    });

    // 🟢 User Joined
    _socketService.onUserJoined((data) {
      try {
        final userId = data["userId"]?.toString() ?? "Unknown";
        final userName = data["userName"]?.toString() ?? userId;
        add(ParticipantJoined(userId, userName));
      } catch (e) {
        debugPrint("⚠️ Error parsing USER_JOINED event: $e");
      }
    });

    // 🔴 User Left
    _socketService.onUserLeft((data) {
      try {
        final userId = data["userId"]?.toString() ?? "";
        if (userId.isNotEmpty) add(ParticipantLeft(userId));
      } catch (e) {
        debugPrint("⚠️ Error parsing USER_LEFT event: $e");
      }
    });

    // 🚪 Disconnect Event
    _socketService.onDisconnect(() {
      debugPrint("⚠️ Socket disconnected unexpectedly.");
    });
  }

  // ======================================================
  // 🔹 Cleanup
  // ======================================================

  @override
  Future<void> close() {
    _blinkTimer?.cancel();
    _socketService.disconnect();
    return super.close();
  }
}
