import 'dart:async'; // Required for Future.delayed
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:cached_network_image/cached_network_image.dart';
// import 'package:oms/controllers/services/auth_service.dart';
// import 'package:oms/view/pages/Emp_User/breakInOut.dart';
// import 'package:oms/view/pages/Emp_User/emp_clock_in_screen.dart';
// import 'package:oms/view/pages/Emp_User/emp_clock_out_screen.dart';
// import 'package:oms/view/pages/Emp_User/emp_leaveScreen.dart';

// ==========================================================
// 1. DATA MODEL (Defines the structure of your task data)
// ==========================================================
class Task {
  final String title;
  final String status;
  final String priority;
  final double progress;

  Task({
    required this.title,
    required this.status,
    required this.priority,
    required this.progress,
  });

  // Example: A factory constructor to create a Task from a JSON map
  // You would adapt this to match your API's response structure
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'] ?? 'No Title',
      status: json['status'] ?? 'To Do',
      priority: json['priority'] ?? 'Low',
      // Convert progress from 0-100 to 0.0-1.0 if necessary
      progress: (json['progress'] ?? 0) / 100.0,
    );
  }
}

// ==========================================================
// 2. MAIN SCREEN WIDGET (Now a StatefulWidget)
// ==========================================================
class UserEmployeeScreen extends StatefulWidget {
  const UserEmployeeScreen({super.key});

  @override
  State<UserEmployeeScreen> createState() => _UserEmployeeScreenState();
}

class _UserEmployeeScreenState extends State<UserEmployeeScreen> {
  // This Future will hold the state of our API call
  // final AuthService _authService = AuthService();
  late Future<List<Task>> _tasksFuture;
  bool isLoading = true;

  @override
  @override
  void initState() {
    super.initState();
    //_tasksFuture = _fetchTasksFromApi();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => isLoading = false);
    });
  }

  // =================================================================
  // 3. SIMULATED API CALL (REPLACE THIS WITH YOUR ACTUAL API LOGIC)
  // =================================================================
  // Future<List<Task>> _fetchTasksFromApi() async {
  //   // Simulate a 2-second network delay
  //   await Future.delayed(const Duration(seconds: 2));

  // In a real app, you would use http, dio, or another package:
  // final response = await http.get(Uri.parse('https://api.yourdomain.com/tasks'));
  // if (response.statusCode == 200) {
  //   final List<dynamic> data = json.decode(response.body);
  //   return data.map((json) => Task.fromJson(json)).toList();
  // } else {
  //   throw Exception('Failed to load tasks from API');
  // }

  // --- Start of Mock Data (for demonstration) ---
  // This is what your API might return as a JSON list
  // final mockApiData = [
  //   {
  //     "title": "Wiring Dashboard Analytics",
  //     "status": "In Progress",
  //     "priority": "High",
  //     "progress": 85,
  //   },
  //   {
  //     "title": "Create User Flow for App",
  //     "status": "To Do",
  //     "priority": "Medium",
  //     "progress": 20,
  //   },
  //   {
  //     "title": "Deploy to Production",
  //     "status": "Done",
  //     "priority": "Low",
  //     "progress": 100,
  //   },
  // ];
  // --- End of Mock Data ---

  // Convert the mock JSON data into a list of Task objects
  //   return mockApiData.map((json) => Task.fromJson(json)).toList();
  // }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          final user = state.user;
          final displayName = user?['name'] ?? "User";
          final profilePic = user?['profilePic'] ?? "";
          final role = state.role.toUpperCase();

          return Scaffold(
            appBar: AppBar(
              leadingWidth: 35,
              leading: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: SizedBox(
                  child: Image.asset(
                    "assets/logos/primedesk_logo.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              title: const Text(
                'PrimeDesk',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  tooltip: "Notifications",
                  icon: const Icon(Icons.notifications_none_outlined, size: 27),
                  onPressed: () {},
                ),
              ],
            ),
            body: isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 10.0,
                      ),
                      child: Column(
                        children: [
                          // User Profile Section (Your existing code)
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
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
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
                            shrinkWrap: true, // Important for scroll view
                            physics:
                                const NeverScrollableScrollPhysics(), // Important
                            children: [
                              _buildActionButton(
                                context,
                                'Attendance',
                                Colors.green,
                                Colors.green,
                                onTap: () {
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder: (context) => const EmployeeClockInScreen(),
                                  //   ),
                                  // );
                                  context.pushNamed(AppPath.empClockIn);
                                },
                              ),
                              _buildActionButton(
                                context,
                                'Break',
                                Colors.orange,
                                Colors.orange,
                                onTap: () {
                                  // Navigator.push(context, MaterialPageRoute(
                                  //   builder: (context) => const BreakInOutScreen(),
                                  // ));
                                  context.pushNamed(PathName.breakInOut);
                                },
                              ),
                              _buildActionButton(
                                context,
                                'Leave',
                                Colors.red,
                                Colors.red,
                                onTap: () {
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder: (context) => EmpLeaveScreen(),
                                  //   ),
                                  // );

                                  context.pushNamed(AppPath.empLeavePage);
                                },
                              ),
                              _buildActionButton(
                                context,
                                'Overtime',
                                Colors.purple,
                                Colors.purple,
                                onTap: () {
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder: (context) => const EmployeeClockOutScreen(),
                                  //   ),
                                  // );
                                  // context.pushNamed(AppPath.empClockOut);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Page not implemented yet"),
                                    ),
                                  );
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
                              Meeting(
                                title: 'Team Standup',
                                time: '1:00 PM - 1:30 PM',
                              ),
                              Meeting(
                                title: 'Project Review',
                                time: '3:00 PM - 4:00 PM',
                              ),
                            ],
                          ),
                          SizedBox(height: 30),
                          // // =================================================================
                          // // 4. TASK WIDGET INTEGRATION using FutureBuilder
                          // // =================================================================
                          // FutureBuilder<List<Task>>(
                          //   future:
                          //       _tasksFuture, // It listens to our API call future
                          //   builder: (context, snapshot) {
                          //     // State 1: Loading
                          //     if (snapshot.connectionState ==
                          //         ConnectionState.waiting) {
                          //       return const Center(
                          //         child: CircularProgressIndicator(),
                          //       );
                          //     }
                          //     // State 2: Error
                          //     else if (snapshot.hasError) {
                          //       return Center(
                          //         child: Text('Error: ${snapshot.error}'),
                          //       );
                          //     }
                          //     // State 3: Success, but no data
                          //     else if (!snapshot.hasData ||
                          //         snapshot.data!.isEmpty) {
                          //       return const Center(
                          //         child: Text('No tasks assigned for today.'),
                          //       );
                          //     }
                          //     // State 4: Success, with data
                          //     else {
                          //       final tasks = snapshot.data!;
                          //       return TodayTaskWidget(tasks: tasks);
                          //     }
                          //   },
                          // ),
                          const SizedBox(height: 30),
                          // Today Meeting Widget (Your existing code)
                          // Action Buttons Grid (Your existing code, modified for scrolling)
                          const SizedBox(
                            height: 20,
                          ), // Added some padding at the bottom
                        ],
                      ),
                    ),
                  ),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  // Helper widget to build the action buttons (Your existing code)
  Widget _buildActionButton(
    BuildContext context,
    String title,
    Color borderColor,
    Color textColor, {
    VoidCallback? onTap,
  }) {
    // ... (Your existing _buildActionButton code remains unchanged)
    return GestureDetector(
      onTap: () {
        onTap?.call();
        print('$title tapped');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor.withValues(alpha: 0.7),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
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
// =================================================================
// 5. THE TASK WIDGETS (Copied from the previous answer)
// =================================================================

// The Main "Today Task" Widget
class TodayTaskWidget extends StatelessWidget {
  final List<Task> tasks;
  const TodayTaskWidget({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // Use theme color
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: Colors.grey.shade200,
        ), // Added a subtle border
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == tasks.length - 1 ? 0 : 12.0,
                ),
                child: TaskItemCard(task: tasks[index]),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Today Task',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tasks.where((t) => t.status != 'Done').length.toString(),
                style: const TextStyle(
                  color: Color(0xFF4F46E5),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'The tasks assigned to you for today',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}

// The Custom Widget for a Single Task Item
class TaskItemCard extends StatelessWidget {
  final Task task;
  const TaskItemCard({super.key, required this.task});

  // All the helper methods and build method for TaskItemCard...
  // ... (This code is identical to the previous answer's TaskItemCard)

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).scaffoldBackgroundColor, // A slightly different background
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFF4F46E5),
                child: Icon(Icons.flash_on, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _getStatusTag(task.status),
              const SizedBox(width: 8),
              _getPriorityTag(task.priority),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: task.progress,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF4F46E5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(
    String text,
    Color backgroundColor,
    Color textColor,
    IconData iconData,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, color: textColor, size: 12),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getPriorityTag(String priority) {
    switch (priority) {
      case 'High':
        return _buildTag(
          'High',
          const Color(0xFFFEE2E2),
          const Color(0xFFEF4444),
          Icons.flag,
        );
      case 'Medium':
        return _buildTag(
          'Medium',
          const Color(0xFFFEF3C7),
          const Color(0xFFD97706),
          Icons.flag,
        );
      case 'Low':
        return _buildTag(
          'Low',
          const Color(0xFFD1FAE5),
          const Color(0xFF059669),
          Icons.flag,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _getStatusTag(String status) {
    switch (status) {
      case 'In Progress':
        return _buildTag(
          'In Progress',
          const Color(0xFFE0E7FF),
          const Color(0xFF4338CA),
          Icons.sync,
        );
      case 'To Do':
        return _buildTag(
          'To Do',
          const Color(0xFFF3F4F6),
          const Color(0xFF4B5563),
          Icons.hourglass_top,
        );
      case 'Done':
        return _buildTag(
          'Done',
          const Color(0xFFD1FAE5),
          const Color(0xFF059669),
          Icons.check_circle,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
