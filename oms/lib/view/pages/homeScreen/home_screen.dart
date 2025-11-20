import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '/blocs/attendance_homescreen/attendance_homescreen_bloc.dart';
import '/blocs/overtime/overtime_bloc.dart';
import '/blocs/break/break_bloc.dart';
import '/blocs/leave/leave_bloc.dart';
import '/blocs/auth/auth_bloc.dart';
import '/controllers/router/router.dart';
import '/model/statusCard.dart';
import '/view/pages/homeScreen/employee_graph.dart';
import '/view/pages/homeScreen/hoursWorkedCard.dart';
import '/view/widgets/status_card.dart';
import '/themes/theme.dart';
import '/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';
import '/view/widgets/skeleton/home_skeleton.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasInitialized) {
        _dispatchInitialEvents(context);
        _hasInitialized = true;
      }
    });
  }

  void _dispatchInitialEvents(BuildContext context) {
    debugPrint("HomeScreen: Dispatching initial events");
    context.read<AttendanceHomescreenBloc>().add(
      FetchAttendanceHomescreenData(period: "today"),
    );
    context.read<BreakBloc>().add(FetchBreakData());
    context.read<OvertimeBloc>().add(FetchOvertimeData());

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

  int getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width >= 1200) return 4; // Large desktop
    if (width >= 900) return 3; // Small desktop/tablet landscape
    if (width >= 600) return 2; // Tablet
    return 2; // Mobile
  }

  @override
  Widget build(BuildContext context) {
    final statusColors = Theme.of(context).extension<StatusColors>()!;
    bool isDesktop(BuildContext context) =>
        MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      // appBar: AppBar(
      //   leadingWidth: 90,
      //   leading: Padding(
      //     padding: const EdgeInsets.only(left: 12),
      //     child: Image.asset(
      //       "assets/logos/OfficeDiaryHeader.png",
      //       fit: BoxFit.contain,
      //     ),
      //   ),
      //   // title: const Text(
      //   //   'Office Diary',
      //   //   style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
      //   // ),
      //   // centerTitle: true,
      //   actions: [
      //     Builder(
      //       builder: (context) {
      //         final authState = context.read<AuthBloc>().state;
      //         final String? role = authState.userRole;
      //         if (role == 'admin') {
      //           return IconButton(
      //             tooltip: 'Meetings',
      //             onPressed: () => context.goNamed(PathName.meeting),
      //             icon: const Icon(Icons.video_call_outlined),
      //           );
      //         }
      //         return const SizedBox.shrink();
      //       },
      //     ),
      //   ],
      // ),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        automaticallyImplyLeading: false,
        titleSpacing: isDesktop(context) ? 32 : 0,
        title: Padding(
          padding: EdgeInsets.only(left: isDesktop(context) ? 32 : 16),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (bounds) {
                  return const LinearGradient(
                    colors: [Color(0xFFF8A03C), Color(0xFF5F8CDD)],
                  ).createShader(bounds);
                },
                child: Text(
                  "Office Diary",
                  style: TextStyle(
                    fontSize: isDesktop(context) ? 30 : 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              if (isDesktop(context)) const Spacer(),
            ],
          ),
        ),

        actions: [
          Builder(
            builder: (context) {
              final authState = context.read<AuthBloc>().state;
              final String? role = authState.userRole;

              if (role == 'admin') {
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Row(
                    children: [
                      // Rounded " + Meeting " button
                      GestureDetector(
                        onTap: () => context.goNamed(PathName.meeting),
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
                                color: Colors.black.withOpacity(0.05),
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
                                style: Theme.of(context).textTheme.labelLarge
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
              }

              return const SizedBox.shrink();
            },
          ),
        ],
      ),

      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<AttendanceHomescreenBloc, AttendanceHomescreenState>(
        builder: (context, attendanceState) {
          return BlocBuilder<BreakBloc, BreakState>(
            builder: (context, breakState) {
              return BlocBuilder<LeaveBloc, LeaveState>(
                builder: (context, leaveState) {
                  return BlocBuilder<OvertimeBloc, OvertimeState>(
                    builder: (context, overtimeState) {
                      final isLoading =
                          attendanceState is AttendanceHomescreenLoading ||
                          breakState is BreakLoading ||
                          leaveState is LeaveLoading ||
                          overtimeState is OvertimeLoading;

                      final hasError =
                          attendanceState is AttendanceHomescreenError ||
                          breakState is BreakError ||
                          leaveState is LeaveError ||
                          overtimeState is OvertimeError;

                      if (isLoading) {
                        return const HomeSkeleton();
                      } else if (hasError) {
                        return const Center(
                          child: Text("Failed to load dashboard data"),
                        );
                      } else if (attendanceState
                              is AttendanceHomescreenLoaded &&
                          breakState is BreakLoaded &&
                          leaveState is LeaveLoaded &&
                          overtimeState is OvertimeLoaded) {
                        final overtimeInList =
                            overtimeState.overtimeIn['overtimeIn']
                                as List<dynamic>? ??
                            [];
                        final overtimeOutList =
                            overtimeState.overtimeOut['overtimeOut']
                                as List<dynamic>? ??
                            [];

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
                            count: overtimeInList.length,
                            color: statusColors.overtimeIn,
                            userNames: overtimeInList
                                .map((e) => e["name"].toString())
                                .toList(),
                            userProfile: overtimeInList
                                .map((e) => e["profilepic"].toString())
                                .toList(),
                          ),
                          StatusCardData(
                            title: 'Overtime Out',
                            count: overtimeOutList.length,
                            color: statusColors.overtimeOut,
                            userNames: overtimeOutList
                                .map((e) => e["name"].toString())
                                .toList(),
                            userProfile: overtimeOutList
                                .map((e) => e["profilepic"].toString())
                                .toList(),
                          ),
                        ];
                        return SingleChildScrollView(
                          // padding: const EdgeInsets.all(16.0),
                          child: responsiveBody(
                            Column(
                              children: [
                                // Status Cards Grid
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: getCrossAxisCount(
                                          context,
                                        ),
                                        mainAxisSpacing: 16.0,
                                        crossAxisSpacing: 16.0,
                                        childAspectRatio: isDesktop(context)
                                            ? 1.6
                                            : 1.3,
                                      ),
                                  itemCount: statusCards.length,
                                  itemBuilder: (context, index) {
                                    final cardData = statusCards[index];
                                    return GestureDetector(
                                      onTap: () {
                                        switch (cardData.title) {
                                          case "Not Clock In":
                                            context.goNamed(
                                              AppPath.notClockedIn,
                                            );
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
                                            context.goNamed(AppPath.overtimeIn);
                                            break;
                                          case "Overtime Out":
                                            context.goNamed(
                                              AppPath.overtimeOut,
                                            );
                                            break;
                                          case "Offline Time":
                                            context.goNamed(
                                              AppPath.offlineTime,
                                            );
                                            break;
                                          default:
                                            showToast(
                                              context,
                                              "Info",
                                              "Page not implemented yet",
                                              ToastificationType.info,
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
                                EmployeeGraph(),
                                const SizedBox(height: 16),
                                HoursWorkedCard(),
                              ],
                            ),
                          ),
                        );
                      }

                      return const HomeSkeleton();
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget responsiveBody(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: child,
        ),
      ),
    );
  }
}
