import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:od_office_diary/blocs/in_meet/in_meet_bloc.dart';
import 'package:od_office_diary/controllers/services/meeting_service.dart';
import 'package:od_office_diary/blocs/auth/auth_bloc.dart';
import '/controllers/router/router.dart';
import '/view/widgets/media_toggle_tile.dart';
import '/view/widgets/toast.dart';
import '/blocs/join_meeting/join_meeting_bloc.dart';
import 'package:toastification/toastification.dart';

class EmpJoinMeeting extends StatefulWidget {
  const EmpJoinMeeting({super.key});

  @override
  State<EmpJoinMeeting> createState() => _EmpJoinMeetingState();
}

class _EmpJoinMeetingState extends State<EmpJoinMeeting> {
  final TextEditingController _meetingIdController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();

  @override
  void dispose() {
    _meetingIdController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => JoinMeetingBloc(MeetingService()),
      child: BlocConsumer<JoinMeetingBloc, JoinMeetingState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            showToast(
              context,
              "Error",
              state.errorMessage!,
              ToastificationType.error,
            );
          }

          if (state.navigateToMeeting) {
            showToast(
              context,
              "Success",
              "Joined meeting successfully",
              ToastificationType.success,
            );
            final authState = context.read<AuthBloc>().state;
            String userId = "";
            String userRole = "";
            if (authState is Authenticated) {
              userId = authState.user?["id"]?.toString() ?? "";
              userRole = authState.userRole?.toString() ?? "";
            }
            final meetingId = _meetingIdController.text.trim();
            final displayName = _displayNameController.text.trim();

            userRole == 'admin'
                ? context.pushNamed(
                    PathName.inMeet,
                    pathParameters: {
                      'meetingId': meetingId,
                      'userId': userId,
                      'displayName': displayName,
                    },
                  )
                : context.pushNamed(
                    PathName.empInMeet,
                    pathParameters: {
                      'meetingId': meetingId,
                      'userId': userId,
                      'displayName': displayName,
                    },
                  );
          }
        },
        builder: (context, state) {
          final isLoading = state.isLoading;
          final theme = Theme.of(context);

          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: AppBar(
              title: const Text('Join Meeting'),
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                tooltip: "Back",
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meeting Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fill in the details to join the meeting',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),

                    /// 🆕 Meeting ID input
                    _buildTextField(
                      context,
                      'Meeting ID',
                      'Enter meeting ID (e.g., 1)',
                      controller: _meetingIdController,
                    ),
                    const SizedBox(height: 16),

                    /// 🆕 Display Name input
                    _buildTextField(
                      context,
                      'Display Name',
                      'Enter your display name',
                      controller: _displayNameController,
                    ),
                    const SizedBox(height: 32),

                    Text(
                      'Media Settings',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Configure your audio and video before joining',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),

                    BlocBuilder<JoinMeetingBloc, JoinMeetingState>(
                      builder: (context, state) => MediaToggleTile(
                        icon: Icons.mic,
                        label: 'Microphone',
                        enabled: state.micEnabled,
                        onChanged: (val) => context.read<JoinMeetingBloc>().add(
                          ToggleMicEvent(val),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    BlocBuilder<JoinMeetingBloc, JoinMeetingState>(
                      builder: (context, state) => MediaToggleTile(
                        icon: Icons.videocam,
                        label: 'Camera',
                        enabled: state.cameraEnabled,
                        onChanged: (val) => context.read<JoinMeetingBloc>().add(
                          ToggleCameraEvent(val),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    /// 🧠 Join Meeting Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                final meetingId = _meetingIdController.text
                                    .trim();
                                final displayName = _displayNameController.text
                                    .trim();

                                if (meetingId.isEmpty || displayName.isEmpty) {
                                  showToast(
                                    context,
                                    "Missing Info",
                                    "Please fill all required fields",
                                    ToastificationType.warning,
                                  );
                                  return;
                                }

                                // 🟢 Fetch logged-in user ID from AuthBloc
                                final authState = context
                                    .read<AuthBloc>()
                                    .state;
                                String userId = "";
                                if (authState is Authenticated) {
                                  userId =
                                      authState.user?["id"]?.toString() ?? "";
                                }

                                context.read<JoinMeetingBloc>().add(
                                  SubmitJoinMeetingEvent(
                                    meetingId: meetingId,
                                    displayName: displayName,
                                    userId: userId,
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Join Meeting',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context,
    String label,
    String hint, {
    TextEditingController? controller,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: DefaultTextStyle.of(
              context,
            ).style.copyWith(fontWeight: FontWeight.w500),
            children: required
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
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
}
