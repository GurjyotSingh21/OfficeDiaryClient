import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/blocs/auth/auth_bloc.dart';
import '/blocs/attendance_details/attendance_details_bloc.dart';
import '/controllers/router/router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class UserEmployeeScreen extends StatefulWidget {
  const UserEmployeeScreen({super.key});

  @override
  State<UserEmployeeScreen> createState() => _UserEmployeeScreenState();
}

class _UserEmployeeScreenState extends State<UserEmployeeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AttendanceDetailBloc>().add(LoadAttendanceStatus());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          final user = state.user;
          final displayName = user?['name'] ?? "User";
          final profilePic = user?['profilePic'] ?? "";
          final role = state.role.toUpperCase();
          final isClockedIn = context.select<AttendanceDetailBloc, bool>((
            bloc,
          ) {
            final state = bloc.state;
            if (state is AttendanceDetailLoaded) {
              return state.isClockedIn == true && state.isClockedOut != true;
            }
            return false;
          });
          final isClockedOut = context.select<AttendanceDetailBloc, bool>((
            bloc,
          ) {
            final state = bloc.state;
            if (state is AttendanceDetailLoaded) {
              return state.isClockedIn == true && state.isClockedOut == true;
            }
            return false;
          });

          return Scaffold(
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              automaticallyImplyLeading: false,
              titleSpacing: 0,
              title: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    // Gradient "Office Diary" Text
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          colors: [Color(0xFFF8A03C), Color(0xFF5F8CDD)],
                        ).createShader(bounds);
                      },
                      child: const Text(
                        "Office Diary",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white, // masked by gradient shader
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Builder(
                  builder: (context) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Row(
                        children: [
                          // Rounded " + Meeting " button
                          GestureDetector(
                            onTap: () => context.goNamed(PathName.empMeeting),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Theme.of(context).cardColor,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.add, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Meeting",
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Bell icon
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.notifications_none_rounded),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundImage: profilePic.isNotEmpty
                            ? CachedNetworkImageProvider(profilePic)
                            : const AssetImage('assets/default.jpg')
                                  as ImageProvider,
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            role,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 1.5,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildActionButton(
                        context,
                        'Attendance',
                        Colors.green,
                        Colors.green,
                        onTap: () => context.pushNamed(AppPath.empAttendance),
                      ),
                      _buildActionButton(
                        context,
                        'Break',
                        Colors.orange,
                        Colors.orange,
                        onTap: () {
                          if (isClockedIn) {
                            context.pushNamed(PathName.breakInOut);
                          } else {
                            showToast(
                              context,
                              "Cannot Take Break",
                              "You must be Clocked In to take a break.",
                              ToastificationType.warning,
                            );
                          }
                        },
                      ),
                      _buildActionButton(
                        context,
                        'Leave',
                        Colors.red,
                        Colors.red,
                        onTap: () => context.pushNamed(AppPath.empLeavePage),
                      ),
                      _buildActionButton(
                        context,
                        'Overtime',
                        Colors.purple,
                        Colors.purple,
                        onTap: () {
                          if (isClockedOut) {
                            context.pushNamed(PathName.empOvertime);
                          } else {
                            showToast(
                              context,
                              "Cannot Start Overtime",
                              "You must be Clocked Out to work Overtime.",
                              ToastificationType.warning,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Upcoming Feature",
                    style: TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  TodayMeetingWidget(
                    meetings: [
                      Meeting(
                        title: 'Client Meeting',
                        time: '10:00 AM - 11:00 AM',
                      ),
                      Meeting(title: 'Team Standup', time: '1:00 PM - 1:30 PM'),
                      Meeting(
                        title: 'Project Review',
                        time: '3:00 PM - 4:00 PM',
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    Color borderColor,
    Color textColor, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: () {
        onTap?.call();
        debugPrint('$title tapped');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor.withAlpha(180), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(25),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class Meeting {
  final String title;
  final String time;

  Meeting({required this.title, required this.time});
}

class TodayMeetingWidget extends StatelessWidget {
  final List<Meeting> meetings;
  const TodayMeetingWidget({super.key, required this.meetings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18.0),
      margin: const EdgeInsets.only(bottom: 1.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Today Meeting',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  meetings.length.toString(),
                  style: TextStyle(
                    color: Color(0xFF4F46E5),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Your schedule for the day',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          // Meeting cards
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: meetings.length,
            itemBuilder: (context, index) {
              final m = meetings[index];
              return Container(
                margin: EdgeInsets.only(
                  bottom: index == meetings.length - 1 ? 0 : 12,
                ),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.circle,
                        color: Color(0xFF3783F7),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            m.time,
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF4F46E5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.symmetric(horizontal: 15),
                        ),
                        child: Text(
                          'Notify me',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onPressed: () {
                          // Notification logic here
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
