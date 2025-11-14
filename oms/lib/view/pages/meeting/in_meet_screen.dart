// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import '/controllers/router/router.dart';
// import '/view/widgets/toast.dart';
// import 'package:toastification/toastification.dart';
// import '/blocs/in_meet/in_meet_bloc.dart';

// class InMeetScreen extends StatefulWidget {
//   final String meetingId;
//   final String userId;

//   const InMeetScreen({
//     super.key,
//     required this.meetingId,
//     required this.userId,
//   });

//   @override
//   State<InMeetScreen> createState() => _InMeetScreenState();
// }

// class _InMeetScreenState extends State<InMeetScreen> {
//   late InMeetBloc bloc;

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) {
//         final blocInstance = InMeetBloc();
//         // // ✅ Add current user AFTER bloc is initialized
//         // WidgetsBinding.instance.addPostFrameCallback((_) {
//         //   blocInstance.add(AddCurrentUser(widget.userId));
//         // });
//         return blocInstance;
//       },
//       child: BlocBuilder<InMeetBloc, InMeetState>(
//         builder: (context, state) {
//           final theme = Theme.of(context);
//           final isDark = theme.brightness == Brightness.dark;
//           bloc = context.read<InMeetBloc>();

//           return Scaffold(
//             appBar: AppBar(
//               leading: IconButton(
//                 icon: const Icon(Icons.arrow_back),
//                 onPressed: () {
//                   bloc.add(
//                     LeaveMeeting(
//                       meetingId: widget.meetingId,
//                       userId: widget.userId,
//                     ),
//                   );
//                   context.go(AppPath.home);
//                 },
//               ),
//               title: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   AnimatedOpacity(
//                     opacity: state.isRecordingVisible ? 1.0 : 0.3,
//                     duration: const Duration(milliseconds: 300),
//                     child: const Icon(
//                       Icons.fiber_manual_record,
//                       color: Colors.red,
//                       size: 16,
//                     ),
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Live Meeting (${state.participants.length})',
//                     style: const TextStyle(fontSize: 14),
//                   ),
//                 ],
//               ),
//               actions: [
//                 IconButton(
//                   icon: const Icon(Icons.share),
//                   tooltip: 'Copy Meeting ID',
//                   onPressed: () {
//                     Clipboard.setData(ClipboardData(text: widget.meetingId));
//                     showToast(
//                       context,
//                       "Copied",
//                       "Meeting ID copied",
//                       ToastificationType.info,
//                     );
//                   },
//                 ),
//                 PopupMenuButton<int>(
//                   icon: const Icon(Icons.settings),
//                   itemBuilder: (context) => [
//                     const PopupMenuItem(value: 0, child: Text('Screen share')),
//                     const PopupMenuItem(value: 1, child: Text('Participants')),
//                     const PopupMenuItem(value: 2, child: Text('Open Chats')),
//                   ],
//                 ),
//               ],
//             ),

//             // ─────────────── Participant List ───────────────
//             body: state.participants.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const CircularProgressIndicator(),
//                         const SizedBox(height: 16),
//                         Text(
//                           "Waiting for participants to join...",
//                           style: theme.textTheme.bodyMedium,
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(8),
//                     itemCount: state.participants.length,
//                     itemBuilder: (context, i) {
//                       final p = state.participants[i];
//                       return GestureDetector(
//                         onLongPress: () =>
//                             _showParticipantPopup(context, p['name']!, bloc),
//                         child: Container(
//                           margin: const EdgeInsets.symmetric(vertical: 8),
//                           height: 180,
//                           decoration: BoxDecoration(
//                             color: isDark
//                                 ? Colors.grey[900]
//                                 : theme.colorScheme.onSurfaceVariant,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Stack(
//                             children: [
//                               Center(
//                                 child: Text(
//                                   p['initials'] ?? 'U',
//                                   style: TextStyle(
//                                     color: isDark
//                                         ? Colors.white
//                                         : Colors.black87,
//                                     fontSize: 48,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                               Positioned(
//                                 bottom: 8,
//                                 left: 12,
//                                 child: Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: isDark
//                                         ? Colors.black54
//                                         : Colors.white70,
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   child: Text(
//                                     p['name'] ?? 'Unknown',
//                                     style: TextStyle(
//                                       color: isDark
//                                           ? Colors.white
//                                           : Colors.black87,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),

//             // ─────────────── Controls ───────────────
//             bottomNavigationBar: BottomAppBar(
//               color: theme.colorScheme.surface,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   IconButton(
//                     icon: Icon(state.isMuted ? Icons.mic_off : Icons.mic),
//                     color: _iconColor(
//                       context,
//                       state.isMuted,
//                       activeColor: theme.colorScheme.error,
//                     ),
//                     onPressed: () => bloc.add(ToggleMute()),
//                   ),
//                   IconButton(
//                     icon: Icon(
//                       state.isVideoOn
//                           ? Icons.videocam
//                           : Icons.videocam_off_rounded,
//                     ),
//                     color: _iconColor(
//                       context,
//                       !state.isVideoOn,
//                       activeColor: theme.colorScheme.error,
//                     ),
//                     onPressed: () => bloc.add(ToggleVideo()),
//                   ),
//                   IconButton(
//                     icon: Icon(
//                       Icons.pan_tool,
//                       color: state.isHandRaised ? Colors.blue : null,
//                     ),
//                     tooltip: "Raise Hand",
//                     onPressed: () => bloc.add(ToggleHandRaise()),
//                   ),
//                   ElevatedButton.icon(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(
//                         vertical: 12,
//                         horizontal: 16,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     onPressed: () {
//                       bloc.add(
//                         LeaveMeeting(
//                           meetingId: widget.meetingId,
//                           userId: widget.userId,
//                         ),
//                       );
//                       context.go(AppPath.home);
//                     },
//                     icon: const Icon(Icons.call_end),
//                     label: const Text("Leave"),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Color _iconColor(BuildContext context, bool active, {Color? activeColor}) {
//     final theme = Theme.of(context);
//     final baseColor = theme.iconTheme.color ?? theme.colorScheme.onSurface;
//     if (!active && theme.brightness == Brightness.light) {
//       return baseColor.withValues(alpha: 0.75);
//     }
//     return active ? (activeColor ?? theme.colorScheme.error) : baseColor;
//   }

//   void _showParticipantPopup(BuildContext ctx, String name, InMeetBloc bloc) {
//     final theme = Theme.of(ctx);
//     final isDark = theme.brightness == Brightness.dark;

//     showMenu<String>(
//       context: ctx,
//       position: const RelativeRect.fromLTRB(100, 100, 100, 100),
//       color: isDark ? Colors.grey[850] : Colors.white,
//       items: [
//         const PopupMenuItem(
//           value: 'message',
//           child: Row(
//             children: [
//               Icon(Icons.message),
//               SizedBox(width: 12),
//               Text('Message'),
//             ],
//           ),
//         ),
//         PopupMenuItem(
//           value: 'mute',
//           child: Row(
//             children: [
//               const Icon(Icons.volume_off),
//               const SizedBox(width: 12),
//               Text('Mute $name'),
//             ],
//           ),
//         ),
//       ],
//     ).then((action) {
//       if (action == 'mute') bloc.add(MuteParticipant(name));
//     });
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '/controllers/router/router.dart';
import '/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';
import '/blocs/in_meet/in_meet_bloc.dart';

class InMeetScreen extends StatefulWidget {
  final String meetingId;
  final String userId;
  final String displayName;

  const InMeetScreen({
    super.key,
    required this.meetingId,
    required this.userId,
    required this.displayName,
  });

  @override
  State<InMeetScreen> createState() => _InMeetScreenState();
}

class _InMeetScreenState extends State<InMeetScreen> {
  @override
  void initState() {
    super.initState();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   // Just add current user to participants
    //   context.read<InMeetBloc>().add(AddCurrentUser(widget.userId));
    // });
  }

  Color _iconColor(BuildContext context, bool active, {Color? activeColor}) {
    final theme = Theme.of(context);
    final baseColor = theme.iconTheme.color ?? theme.colorScheme.onSurface;
    if (!active && theme.brightness == Brightness.light) {
      return baseColor.withValues(alpha: 0.75);
    }
    return active ? (activeColor ?? theme.colorScheme.error) : baseColor;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InMeetBloc(),
      child: BlocBuilder<InMeetBloc, InMeetState>(
        builder: (context, state) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final bloc = context.read<InMeetBloc>();

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  bloc.add(
                    LeaveMeeting(
                      meetingId: widget.meetingId,
                      userId: widget.userId,
                      displayName: widget.displayName,
                    ),
                  );
                  context.go(AppPath.home);
                },
              ),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedOpacity(
                    opacity: state.isRecordingVisible ? 1.0 : 0.3,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(
                      Icons.fiber_manual_record,
                      color: Colors.red,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text('00:12:11', style: TextStyle(fontSize: 14)),
                      Text('Live Meeting', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share),
                  tooltip: 'Copy Meeting ID',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: widget.meetingId));
                    showToast(
                      context,
                      "Copied",
                      "Meeting ID copied",
                      ToastificationType.info,
                    );
                  },
                ),
                PopupMenuButton<int>(
                  icon: const Icon(Icons.settings),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 0, child: Text('Screen share')),
                    const PopupMenuItem(value: 1, child: Text('Participants')),
                    const PopupMenuItem(value: 2, child: Text('Open Chats')),
                  ],
                ),
              ],
            ),

            // ─────────────────────────── Meeting Participants ───────────────────────────
            body: state.participants.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          "Waiting for participants to join...",
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: state.participants.length,
                    itemBuilder: (context, i) {
                      final p = state.participants[i];
                      return GestureDetector(
                        onLongPress: () =>
                            _showParticipantPopup(context, p['name']!, bloc),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          height: 180,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.grey[900]
                                : theme.colorScheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Text(
                                  p['initials'] ?? 'U',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.black54
                                        : Colors.white70,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    p['name'] ?? 'Unknown',
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // ─────────────────────────── Meeting Controls ───────────────────────────
            bottomNavigationBar: BottomAppBar(
              color: theme.colorScheme.surface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(state.isMuted ? Icons.mic_off : Icons.mic),
                    color: _iconColor(
                      context,
                      state.isMuted,
                      activeColor: theme.colorScheme.error,
                    ),
                    onPressed: () => bloc.add(ToggleMute()),
                  ),
                  IconButton(
                    icon: Icon(
                      state.isVideoOn
                          ? Icons.videocam
                          : Icons.videocam_off_rounded,
                    ),
                    color: _iconColor(
                      context,
                      !state.isVideoOn,
                      activeColor: theme.colorScheme.error,
                    ),
                    onPressed: () => bloc.add(ToggleVideo()),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.pan_tool,
                      color: state.isHandRaised ? Colors.blue : null,
                    ),
                    tooltip: "Raise Hand",
                    onPressed: () => bloc.add(ToggleHandRaise()),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      bloc.add(
                        LeaveMeeting(
                          meetingId: widget.meetingId,
                          userId: widget.userId,
                          displayName: widget.displayName,
                        ),
                      );
                      context.go(AppPath.home);
                    },
                    icon: const Icon(Icons.call_end),
                    label: const Text("Leave"),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showParticipantPopup(BuildContext ctx, String name, InMeetBloc bloc) {
    final theme = Theme.of(ctx);
    final isDark = theme.brightness == Brightness.dark;

    showMenu<String>(
      context: ctx,
      position: const RelativeRect.fromLTRB(100, 100, 100, 100),
      color: isDark ? Colors.grey[850] : Colors.white,
      items: [
        const PopupMenuItem(
          value: 'message',
          child: Row(
            children: [
              Icon(Icons.message),
              SizedBox(width: 12),
              Text('Message'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'mute',
          child: Row(
            children: [
              const Icon(Icons.volume_off),
              const SizedBox(width: 12),
              Text('Mute $name'),
            ],
          ),
        ),
      ],
    ).then((action) {
      if (action == 'mute') bloc.add(MuteParticipant(name));
    });
  }
}
