// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:od_office_diary/controllers/services/meeting_service.dart';
// import 'package:toastification/toastification.dart';
// import '/controllers/router/router.dart';
// import '/view/widgets/media_toggle_tile.dart';
// import '/view/widgets/toast.dart';
// import '/blocs/create_meeting/create_meeting_bloc.dart';

// class CreateMeeting extends StatelessWidget {
//   const CreateMeeting({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => CreateMeetingBloc(MeetingService()),
//       child: BlocListener<CreateMeetingBloc, CreateMeetingState>(
//         listener: (context, state) {
//           if (state.copied) {
//             showToast(
//               context,
//               "Copied",
//               "Meeting ID copied",
//               ToastificationType.info,
//             );
//           }
//           if (state.navigate) {
//             context.pushNamed(PathName.inMeet);
//           }
//         },
//         child: Scaffold(
//           backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//           appBar: AppBar(
//             title: const Text('Create Meeting'),
//             elevation: 0,
//             centerTitle: true,
//             leading: IconButton(
//               tooltip: "Back",
//               icon: const Icon(Icons.arrow_back),
//               onPressed: () => context.pop(),
//             ),
//           ),
//           body: SingleChildScrollView(
//             padding: const EdgeInsets.all(24.0),
//             child: BlocBuilder<CreateMeetingBloc, CreateMeetingState>(
//               builder: (context, state) {
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Meeting ID',
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Share this ID with participants',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 16,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Theme.of(context).colorScheme.surface,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(
//                           color: Theme.of(
//                             context,
//                           ).colorScheme.outline.withValues(alpha: 0.4),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               state.meetingId,
//                               style: Theme.of(context).textTheme.titleMedium
//                                   ?.copyWith(fontWeight: FontWeight.w600),
//                             ),
//                           ),
//                           GestureDetector(
//                             onTap: () => context.read<CreateMeetingBloc>().add(
//                               CopyMeetingIdEvent(),
//                             ),
//                             child: Icon(
//                               Icons.copy,
//                               color: Theme.of(context).colorScheme.primary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 32),
//                     Text(
//                       'Meeting Settings',
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _buildTextField(context, 'Meeting Owner', 'Enter Name'),
//                     const SizedBox(height: 16),
//                     _buildDropdown(context, state.maxParticipants),
//                     const SizedBox(height: 32),
//                     Text(
//                       'Media Settings',
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Configure your audio and video before joining',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                     const SizedBox(height: 16),
//                     MediaToggleTile(
//                       icon: Icons.mic,
//                       label: 'Microphone',
//                       enabled: state.micEnabled,
//                       onChanged: (val) => context.read<CreateMeetingBloc>().add(
//                         ToggleMicEvent(val),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     MediaToggleTile(
//                       icon: Icons.videocam,
//                       label: 'Camera',
//                       enabled: state.cameraEnabled,
//                       onChanged: (val) => context.read<CreateMeetingBloc>().add(
//                         ToggleCameraEvent(val),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     MediaToggleTile(
//                       icon: Icons.lock_open,
//                       label: 'Open to all',
//                       enabled: state.openToAll,
//                       onChanged: (val) => context.read<CreateMeetingBloc>().add(
//                         ToggleOpenToAllEvent(val),
//                       ),
//                     ),
//                     const SizedBox(height: 32),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: () => context.read<CreateMeetingBloc>().add(
//                           SubmitCreateMeetingEvent(
//                             hostId: 'Host123',
//                             topic: 'Testing',
//                           ),
//                         ),
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           backgroundColor: Theme.of(
//                             context,
//                           ).colorScheme.primary,
//                           foregroundColor: Colors.white,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         child: const Text(
//                           'Join Meeting',
//                           style: TextStyle(fontSize: 16),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField(BuildContext context, String label, String hintText) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: DefaultTextStyle.of(
//               context,
//             ).style.copyWith(fontWeight: FontWeight.w500),
//             children: const [
//               TextSpan(
//                 text: ' *',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 6),
//         TextField(
//           decoration: InputDecoration(
//             hintText: hintText,
//             filled: true,
//             fillColor: Theme.of(context).colorScheme.surface,
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 14,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: Theme.of(
//                   context,
//                 ).colorScheme.outline.withValues(alpha: 0.4),
//               ),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: Theme.of(
//                   context,
//                 ).colorScheme.outline.withValues(alpha: 0.4),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDropdown(BuildContext context, int selected) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Max Participants',
//           style: Theme.of(
//             context,
//           ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
//         ),
//         const SizedBox(height: 6),
//         DropdownButtonFormField<int>(
//           value: selected,
//           decoration: InputDecoration(
//             filled: true,
//             fillColor: Theme.of(context).colorScheme.surface,
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 14,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: Theme.of(
//                   context,
//                 ).colorScheme.outline.withValues(alpha: 0.4),
//               ),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(
//                 color: Theme.of(
//                   context,
//                 ).colorScheme.outline.withValues(alpha: 0.4),
//               ),
//             ),
//           ),
//           items: [5, 10, 25, 50, 100]
//               .map(
//                 (int value) =>
//                     DropdownMenuItem<int>(value: value, child: Text('$value')),
//               )
//               .toList(),
//           onChanged: (int? newValue) {
//             if (newValue != null) {
//               context.read<CreateMeetingBloc>().add(
//                 UpdateMaxParticipantsEvent(newValue),
//               );
//             }
//           },
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:od_office_diary/blocs/auth/auth_bloc.dart';
import 'package:od_office_diary/controllers/services/meeting_service.dart';
import 'package:toastification/toastification.dart';
import '/controllers/router/router.dart';
import '/view/widgets/media_toggle_tile.dart';
import '/view/widgets/toast.dart';
import '/blocs/create_meeting/create_meeting_bloc.dart';

class CreateMeeting extends StatefulWidget {
  const CreateMeeting({super.key});

  @override
  State<CreateMeeting> createState() => _CreateMeetingState();
}

class _CreateMeetingState extends State<CreateMeeting> {
  final TextEditingController _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateMeetingBloc(MeetingService()),
      child: BlocConsumer<CreateMeetingBloc, CreateMeetingState>(
        listener: (context, state) {
          if (state is CreateMeetingFailure) {
            showToast(
              context,
              "Error",
              state.message,
              ToastificationType.error,
            );
          }

          if (state is CreateMeetingSuccess) {
            showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text("Meeting Created"),
                content: Text(
                  "Meeting ID: ${state.meetingId}\n\nLink: ${state.meetingLink}",
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Navigator.pop(context);
                    },
                    child: const Text("Close"),
                  ),
                  // ElevatedButton.icon(
                  //   icon: const Icon(Icons.video_call),
                  //   label: const Text("Join Now"),
                  //   onPressed: () {
                  //     Navigator.of(dialogContext).pop();

                  //     final meetingId = state.meetingId.toString();
                  //     final userId = context
                  //         .read<AuthBloc>()
                  //         .state
                  //         .userId
                  //         .toString();
                  //     final displayName =
                  //         context.read<AuthBloc>().user!['user_name'] ?? "User";

                  //     // ✅ Navigate to InMeetScreen
                  //     context.goNamed(
                  //       PathName.inMeet,
                  //       pathParameters: {
                  //         "meetingId": meetingId,
                  //         "userId": userId,
                  //         "displayName": displayName,
                  //       },
                  //     );
                  //   },
                  // ),
                ],
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is CreateMeetingLoading;
          final meetingId = state is CreateMeetingSuccess
              ? state.meetingId
              : "Not generated";
          final hostId = context.read<AuthBloc>().state.userId;

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              title: const Text('Create Meeting'),
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                tooltip: "Back",
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text(
                  //   'Meeting ID',
                  //   style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  //     fontWeight: FontWeight.w600,
                  //   ),
                  // ),
                  // const SizedBox(height: 8),
                  // Text(
                  //   'Share this ID with participants',
                  //   style: Theme.of(context).textTheme.bodyMedium,
                  // ),
                  // const SizedBox(height: 12),
                  // Container(
                  //   padding: const EdgeInsets.symmetric(
                  //     horizontal: 12,
                  //     vertical: 16,
                  //   ),
                  //   decoration: BoxDecoration(
                  //     color: Theme.of(context).colorScheme.surface,
                  //     borderRadius: BorderRadius.circular(8),
                  //     border: Border.all(
                  //       color: Theme.of(
                  //         context,
                  //       ).colorScheme.outline.withValues(alpha: 0.4),
                  //     ),
                  //   ),
                  //   child: Row(
                  //     children: [
                  //       Expanded(
                  //         child: Text(
                  //           meetingId,
                  //           style: Theme.of(context).textTheme.titleMedium
                  //               ?.copyWith(fontWeight: FontWeight.w600),
                  //         ),
                  //       ),
                  //       GestureDetector(
                  //         onTap: () {
                  //           if (state is CreateMeetingSuccess) {
                  //             showToast(
                  //               context,
                  //               "Copied",
                  //               "Meeting ID copied",
                  //               ToastificationType.info,
                  //             );
                  //           }
                  //         },
                  //         child: Icon(
                  //           Icons.copy,
                  //           color: Theme.of(context).colorScheme.primary,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  //const SizedBox(height: 32),
                  Text(
                    'Meeting Settings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Meeting Title',
                          style: DefaultTextStyle.of(
                            context,
                          ).style.copyWith(fontWeight: FontWeight.w500),
                          children: const [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          hintText: 'Enter title',
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.4),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // _buildDropdown(context, 10),
                  // const SizedBox(height: 32),
                  Text(
                    'Media Settings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Configure your audio and video before joining',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  MediaToggleTile(
                    icon: Icons.mic,
                    label: 'Microphone',
                    enabled: true,
                    onChanged: (val) {},
                  ),
                  const SizedBox(height: 12),
                  MediaToggleTile(
                    icon: Icons.videocam,
                    label: 'Camera',
                    enabled: true,
                    onChanged: (val) {},
                  ),
                  const SizedBox(height: 12),
                  MediaToggleTile(
                    icon: Icons.lock_open,
                    label: 'Open to all',
                    enabled: true,
                    onChanged: (val) {},
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              final title = _titleController.text.trim();
                              if (title.isEmpty) {
                                showToast(
                                  context,
                                  "Missing Info",
                                  "Please enter a meeting title",
                                  ToastificationType.warning,
                                );
                                return;
                              }

                              context.read<CreateMeetingBloc>().add(
                                CreateMeetingRequested(
                                  hostId: hostId ?? 'user123',
                                  title: title,
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Create Meeting',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(BuildContext context, String label, String hintText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: DefaultTextStyle.of(
              context,
            ).style.copyWith(fontWeight: FontWeight.w500),
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.4),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(BuildContext context, int selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Max Participants',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          value: selected,
          decoration: InputDecoration(
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.4),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.4),
              ),
            ),
          ),
          items: [5, 10, 25, 50, 100]
              .map(
                (int value) =>
                    DropdownMenuItem<int>(value: value, child: Text('$value')),
              )
              .toList(),
          onChanged: (_) {},
        ),
      ],
    );
  }
}
