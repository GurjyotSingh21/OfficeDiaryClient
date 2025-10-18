import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/attendance/attendance_bloc.dart';
import 'package:oms/blocs/break/break_bloc.dart';
import 'package:oms/blocs/leave/leave_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/model/statusCard.dart';
import 'package:oms/view/pages/homeScreen/employee_graph.dart';
import 'package:oms/view/pages/homeScreen/hoursWorkedCard.dart';
import 'package:oms/view/widgets/status_card.dart';
import 'package:oms/themes/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _dispatchInitialEvents(BuildContext context) {
    context.read<AttendanceBloc>().add(FetchAttendanceData(period: "today"));
    context.read<BreakBloc>().add(FetchBreakData());

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<LeaveBloc>().add(
        FetchLeaveData(
          userId: authState.user?['id'].toString() ?? '',
          email: authState.user?['email'] ?? '',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _dispatchInitialEvents(context);
    final statusColors = Theme.of(context).extension<StatusColors>()!;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 35,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Image.asset(
            "assets/logos/officediary_logo.png",
            fit: BoxFit.contain,
          ),
        ),
        title: const Text(
          'Office Diary',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none_outlined, size: 27),
            onPressed: () {},
          ),
        ],
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<AttendanceBloc, AttendanceState>(
        builder: (context, attendanceState) {
          return BlocBuilder<BreakBloc, BreakState>(
            builder: (context, breakState) {
              return BlocBuilder<LeaveBloc, LeaveState>(
                builder: (context, leaveState) {
                  final isLoading =
                      attendanceState is AttendanceLoading ||
                      breakState is BreakLoading ||
                      leaveState is LeaveLoading;

                  final hasError =
                      attendanceState is AttendanceError ||
                      breakState is BreakError ||
                      leaveState is LeaveError;

                  if (isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (hasError) {
                    return const Center(
                      child: Text("Failed to load dashboard data"),
                    );
                  }

                  if (attendanceState is AttendanceLoaded &&
                      breakState is BreakLoaded &&
                      leaveState is LeaveLoaded) {
                    final statusCards = [
                      StatusCardData(
                        title: 'Not Clock In',
                        count: attendanceState.notClockedIn.length,
                        color: statusColors.notClockedIn,
                        userNames: attendanceState.notClockedIn
                            .map((e) => e["name"].toString())
                            .toList(),
                        userProfile: attendanceState.notClockedIn
                            .map((e) => e["profilepic"].toString())
                            .toList(),
                      ),
                      StatusCardData(
                        title: 'Clock In',
                        count: attendanceState.clockedIn.length,
                        color: statusColors.clockIn,
                        userNames: attendanceState.clockedIn
                            .map((e) => e["name"].toString())
                            .toList(),
                        userProfile: attendanceState.clockedIn
                            .map((e) => e["profilepic"].toString())
                            .toList(),
                      ),
                      StatusCardData(
                        title: 'Leave',
                        count: leaveState.leaves.length,
                        color: statusColors.leave,
                        userNames: leaveState.leaves
                            .map((e) => e.userName)
                            .toList(),
                        userProfile: leaveState.leaves
                            .map((e) => e.profileImage.toString())
                            .toList(),
                      ),
                      StatusCardData(
                        title: 'Break',
                        count: breakState.breaks.length,
                        color: statusColors.breakTime,
                        userNames: breakState.breaks
                            .map((e) => e["name"].toString())
                            .toList(),
                        userProfile: breakState.breaks
                            .map((e) => e["profilepic"].toString())
                            .toList(),
                      ),
                      StatusCardData(
                        title: 'Offline Time',
                        count: attendanceState.offlineTime.length,
                        color: statusColors.afterBreak,
                        userNames: attendanceState.offlineTime
                            .map((e) => e["name"].toString())
                            .toList(),
                        userProfile: attendanceState.offlineTime
                            .map((e) => e["profilepic"].toString())
                            .toList(),
                      ),
                      StatusCardData(
                        title: 'Clock Out',
                        count: attendanceState.clockedOut.length,
                        color: statusColors.clockOut,
                        userNames: attendanceState.clockedOut
                            .map((e) => e["name"].toString())
                            .toList(),
                        userProfile: attendanceState.clockedOut
                            .map((e) => e["profilepic"].toString())
                            .toList(),
                      ),
                      StatusCardData(
                        title: 'Overtime In',
                        count: 0,
                        color: statusColors.overtimeIn,
                        userNames: [],
                        userProfile: [],
                      ),
                      StatusCardData(
                        title: 'Overtime Out',
                        count: 0,
                        color: statusColors.overtimeOut,
                        userNames: [],
                        userProfile: [],
                      ),
                    ];

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 16.0,
                                  crossAxisSpacing: 16.0,
                                  childAspectRatio: 1.3,
                                ),
                            itemCount: statusCards.length,
                            itemBuilder: (context, index) {
                              final cardData = statusCards[index];
                              return GestureDetector(
                                onTap: () {
                                  switch (cardData.title) {
                                    case "Not Clock In":
                                      context.goNamed(AppPath.notClockedIn);
                                      break;
                                    case "Clock In":
                                      context.goNamed(AppPath.clockIn);
                                      break;
                                    case "Clock Out":
                                      context.goNamed(AppPath.clockOut);
                                      break;
                                    case "Leave":
                                      context.goNamed(AppPath.leave);
                                      break;
                                    case "Break":
                                      context.goNamed(AppPath.breakTime);
                                      break;
                                    case "Overtime In":
                                      context.goNamed(AppPath.overtime);
                                      break;
                                    case "Offline Time":
                                      context.goNamed(AppPath.offlineTime);
                                      break;
                                    default:
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Page not implemented yet",
                                          ),
                                        ),
                                      );
                                  }
                                },
                                child: StatusCard(
                                  title: cardData.title,
                                  count: cardData.count,
                                  color: cardData.color,
                                  userNames: cardData.userNames,
                                  userProfile: cardData.userProfile,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          const EmployeeGraph(),
                          const SizedBox(height: 16),
                          HoursWorkedCard(),
                        ],
                      ),
                    );
                  }

                  return const SizedBox(); // fallback
                },
              );
            },
          );
        },
      ),
    );
  }
}
