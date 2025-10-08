import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:oms/controllers/services/break_service.dart';
import 'package:oms/controllers/services/leave_service.dart';
import 'package:oms/model/leave_model.dart';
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
  List<Map<String, dynamic>>? _employeesNotClockIn;
  List<Map<String, dynamic>>? _employeesClockedIn;
  List<Map<String, dynamic>>? _employeesClockedOut;
  List<Map<String, dynamic>>? _employeesBreak;
  List<List<LeaveModel>>? _leaveEmployees;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchEmployeesNotClockIn();
    _fetchEmployeesClockIn();
    _fetchEmployeesClockOut();
    _fetchEmployeesBreak();
    _fetchEmployeesLeave();
  }

  Future<void> _fetchEmployeesClockIn() async {
    final employeesclockIn = await AttendanceService().getClockedInEmployees();

    if (!mounted) return;
    setState(() {
      _employeesClockedIn = employeesclockIn;
      _loading = false;
    });
  }

  Future<void> _fetchEmployeesLeave() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final employeeleave = await LeaveService(
        userId: authState.user?['id'].toString() ?? '',
        email: authState.user?['email'] ?? '',
      ).getAllEmpLeaves();

      if (!mounted) return;
      setState(() {
        // _employeesClockedIn = employeesclockIn;
        _leaveEmployees = [employeeleave];
        _loading = false;
      });
    }
  }

  Future<void> _fetchEmployeesClockOut() async {
    final employeesclockOut = await AttendanceService()
        .getClockedOutEmployees();

    setState(() {
      _employeesClockedOut = employeesclockOut;
      _loading = false;
    });
  }

  Future<void> _fetchEmployeesNotClockIn() async {
    final data = await AttendanceService().getNotClockedInEmployees();
    setState(() {
      _employeesNotClockIn = data;
      _loading = false;
    });
  }

  Future<void> _fetchEmployeesBreak() async {
    final employeesBreak = await BreakService().getAllBreaks();

    setState(() {
      _employeesBreak = employeesBreak;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusColors = Theme.of(context).extension<StatusColors>()!;

    final List<StatusCardData> statusCards = [
      StatusCardData(
        title: 'Not Clocked In',
        count: _employeesNotClockIn?.length ?? 0,
        color: statusColors.notClockedIn,
        userNames:
            _employeesNotClockIn?.map((e) => e["name"].toString()).toList() ??
            [],
      ),
      StatusCardData(
        title: 'Clocked In',
        count: _employeesClockedIn?.length ?? 0,
        color: statusColors.clockIn,
        userNames:
            _employeesClockedIn?.map((e) => e["name"].toString()).toList() ??
            [],
      ),
      StatusCardData(
        title: 'Leave',
        count: _leaveEmployees?.expand((list) => list).length ?? 0,
        color: statusColors.leave,
        userNames:
            _leaveEmployees
                ?.expand((list) => list)
                .map((leave) => leave.userName)
                .toList() ??
            [],
      ),
      StatusCardData(
        title: 'Break',
        count: _employeesBreak?.length ?? 0,
        color: statusColors.breakTime,
        userNames:
            _employeesBreak?.map((e) => e["name"].toString()).toList() ?? [],
      ),
      StatusCardData(
        title: 'After Break',
        count: 0,
        color: statusColors.afterBreak,
        userNames: [],
      ),
      StatusCardData(
        title: 'Clocked Out',
        count: _employeesClockedOut?.length ?? 0,
        color: statusColors.clockOut,
        userNames:
            _employeesClockedOut?.map((e) => e["name"].toString()).toList() ??
            [],
      ),
      StatusCardData(
        title: 'Overtime In',
        count: 0,
        color: statusColors.overtimeIn,
        userNames: [],
      ),
      StatusCardData(
        title: 'Overtime Out',
        count: 0,
        color: statusColors.overtimeOut,
        userNames: [],
      ),
    ];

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
        title: Text(
          'PrimeDesk',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_none_outlined,
              size: 27,
              color:
                  Theme.of(context).appBarTheme.foregroundColor ??
                  Theme.of(context).iconTheme.color,
            ),
            onPressed: () {},
          ),
        ],
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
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
                            // Navigate based on card title or index
                            switch (cardData.title) {
                              case "Not Clocked In":
                                context.goNamed(AppPath.notClockedIn);
                                break;
                              case "Clocked In":
                                context.goNamed(AppPath.clockIn);
                                break;
                              case "Clocked Out":
                                context.goNamed(AppPath.clockOut);
                                break;
                              case "Leave":
                                context.goNamed(AppPath.leave);
                                break;
                              case "Break":
                                context.goNamed(AppPath.breakTime);
                              case "Overtime In":
                                context.goNamed(AppPath.overtime);
                              // Add more cases as needed
                              default:
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Page not implemented yet"),
                                  ),
                                );
                            }
                          },
                          child: StatusCard(
                            title: cardData.title,
                            count: cardData.count,
                            color: cardData.color,
                            userNames: cardData.userNames,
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
              ),
            ),
    );
  }
}
