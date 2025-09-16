import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:oms/model/statusCard.dart';
import 'package:oms/view/pages/Emp_User/user_employee.dart';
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

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchEmployeesClockOut();
    _fetchEmployeesClockIn();
  }

  Future<void> _fetchEmployeesClockIn() async {
    final employeesclockIn = await AttendanceService().getClockedInEmployees();

    setState(() {
      _employeesClockedIn = employeesclockIn;
      _loading = false;
    });
  }
    Future<void> _fetchEmployeesClockOut() async {
    final data = await AttendanceService().getNotClockedInEmployees();
    print("The home screen get employees were: $data");
    setState(() {
      _employeesNotClockIn = data;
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
      userNames: _employeesNotClockIn?.map((e) => e["name"].toString()).toList() ?? [],
      ),
      StatusCardData(
        title: 'Clocked In',
        count: _employeesClockedIn?.length ?? 0,
        color: statusColors.clockIn,
      userNames: _employeesClockedIn?.map((e) => e["name"].toString()).toList() ?? [],
      ),
      StatusCardData(
        title: 'Leave',
        count: 3,
        color: statusColors.leave,
      userNames: _employeesNotClockIn?.map((e) => e["name"].toString()).toList() ?? [],
      ),
      StatusCardData(
        title: 'Break',
        count: 2,
        color: statusColors.breakTime,
        userNames: []
      ),
      StatusCardData(
        title: 'After Break',
        count: 2,
        color: statusColors.afterBreak,
        userNames: []
      ),
      StatusCardData(
        title: 'Clocked Out',
        count: 1,
        color: statusColors.clockOut,
       userNames: []
      ),
      StatusCardData(
        title: 'Overtime In',
        count: 3,
        color: statusColors.overtimeIn,
        userNames: []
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
        leading: Image.asset("assets/logos/welcome_logo.png"),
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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

              // GridView.builder(
              //   shrinkWrap: true,
              //   physics: const NeverScrollableScrollPhysics(),
              //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              //     crossAxisCount: 2,
              //     mainAxisSpacing: 16.0,
              //     crossAxisSpacing: 16.0,
              //     childAspectRatio: 1.3,
              //   ),
              //   itemCount: statusCards.length,
              //   itemBuilder: (context, index) {
              //     final cardData = statusCards[index];
              //     return StatusCard(
              //       title: cardData.title,
              //       count: cardData.count,
              //       color: cardData.color,
              //       userImageUrls: cardData.userImageUrls,
              //     );
              //   },
              // ),
              const SizedBox(height: 16),
              const EmployeeGraph(),
              const SizedBox(height: 16),
              HoursWorkedCard(),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // context.goNamed(UserEmployeeScreen.routeName);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserEmployeeScreen(),
                    ),
                  );
                },
                child: const Text("Go to User Employee Screen"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
