import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '/blocs/attendance/attendance_bloc.dart';
import '/view/widgets/skeleton/employee_list_skeleton.dart';

class ClockInPage extends StatefulWidget {
  const ClockInPage({super.key});

  @override
  State<ClockInPage> createState() => _ClockInPageState();
}

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;
}

class _ClockInPageState extends State<ClockInPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isAscending = true;

  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(FetchClockedIn());
    _searchController.addListener(() => setState(() {}));
  }

  int getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width >= 1600) return 4; // Ultra-wide desktop
    if (width >= 1200) return 3; // Large desktop
    if (width >= 900) return 2; // Tablet landscape / small desktop
    return 1; // Mobile
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        title: BlocBuilder<AttendanceBloc, AttendanceState>(
          builder: (context, state) {
            if (state is ClockedInLoaded) {
              return Text(
                "Clock In (${state.clockedIn.length})",
                style: const TextStyle(fontWeight: FontWeight.w600),
              );
            }
            return const Text("Clock In");
          },
        ),
        centerTitle: true,
        leading: IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
        actions: [
          IconButton(
            tooltip: "Sort",
            icon: Icon(_isAscending ? Icons.sort_by_alpha : Icons.sort),
            onPressed: () => setState(() => _isAscending = !_isAscending),
          ),
        ],
      ),
      body: _responsiveBody(
        context,
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search by name or role",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<AttendanceBloc, AttendanceState>(
                builder: (context, state) {
                  if (state is AttendanceLoading) {
                    return const EmployeeListSkeleton();
                  } else if (state is AttendanceError) {
                    return Center(child: Text("Error: ${state.message}"));
                  } else if (state is ClockedInLoaded) {
                    List<Map<String, dynamic>> employees = state.clockedIn;

                    // Filter by search
                    final query = _searchController.text.toLowerCase();
                    employees = employees.where((emp) {
                      final name = emp["name"].toString().toLowerCase();
                      final role = emp["role"].toString().toLowerCase();
                      return name.contains(query) || role.contains(query);
                    }).toList();

                    // Sort
                    employees.sort((a, b) {
                      final nameA = a["name"].toString().toLowerCase();
                      final nameB = b["name"].toString().toLowerCase();
                      return _isAscending
                          ? nameA.compareTo(nameB)
                          : nameB.compareTo(nameA);
                    });

                    if (employees.isEmpty) {
                      return const Center(
                        child: Text("No employees clocked in"),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<AttendanceBloc>().add(FetchClockedIn());
                      },
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: Responsive.isDesktop(context)
                              ? GridView.builder(
                                  padding: const EdgeInsets.all(12),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: getCrossAxisCount(
                                          context,
                                        ),
                                        mainAxisSpacing: 16,
                                        crossAxisSpacing: 16,
                                        childAspectRatio:
                                            Responsive.isDesktop(context)
                                            ? 3.8
                                            : Responsive.isTablet(context)
                                            ? 3.2
                                            : 3, // Mobile card ratio
                                      ),
                                  itemCount: employees.length,
                                  itemBuilder: (_, index) =>
                                      _employeeCard(context, employees[index]),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(12),
                                  itemCount: employees.length,
                                  itemBuilder: (context, index) {
                                    final employee = employees[index];
                                    final status = employee["status"];

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      decoration: BoxDecoration(
                                        color: theme.cardColor,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: colorScheme.shadow.withAlpha(
                                              13,
                                            ),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          radius: 24,
                                          backgroundImage:
                                              (employee["profilepic"] != null &&
                                                  employee["profilepic"]
                                                      .toString()
                                                      .isNotEmpty)
                                              ? CachedNetworkImageProvider(
                                                  employee["profilepic"],
                                                )
                                              : null,
                                          child:
                                              (employee["profilepic"] == null ||
                                                  employee["profilepic"]
                                                      .isEmpty)
                                              ? Text(
                                                  employee["name"]
                                                      .toString()
                                                      .substring(0, 1)
                                                      .toUpperCase(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 25,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        title: Text(
                                          employee["name"] ?? "",
                                          style: TextStyle(
                                            color: colorScheme.onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        subtitle: Text(
                                          employee["role"]
                                              .toString()
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                        trailing: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              employee["clockInTime"] != null
                                                  ? DateFormat(
                                                      'hh:mm:ss a',
                                                    ).format(
                                                      DateTime.parse(
                                                        employee["clockInTime"],
                                                      ),
                                                    )
                                                  : "--",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              status == 'early_clockin'
                                                  ? "Early"
                                                  : status == 'late'
                                                  ? "Late"
                                                  : "On Time",
                                              style: TextStyle(
                                                color: status == 'early_clockin'
                                                    ? Colors.amber
                                                    : status == 'late'
                                                    ? Colors.red
                                                    : Colors.green,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    );
                  }
                  return const EmployeeListSkeleton();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _responsiveBody(BuildContext context, Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1500),
        child: child,
      ),
    );
  }

  ImageProvider? _profileImage(Map emp) {
    if (emp["profilepic"] != null &&
        emp["profilepic"].toString().isNotEmpty &&
        !emp["profilepic"].toString().contains("default.jpg")) {
      return CachedNetworkImageProvider(emp["profilepic"]);
    }
    return null;
  }

  Widget? _profileFallback(Map emp) {
    if (emp["profilepic"] == null || emp["profilepic"].toString().isEmpty) {
      return Text(
        emp["name"].toString()[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 22),
      );
    }
    return null;
  }

  Widget _employeeCard(BuildContext context, Map<String, dynamic> employee) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = employee["status"];

    return Container(
      padding: EdgeInsets.all(Responsive.isDesktop(context) ? 20 : 12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.07),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: Responsive.isDesktop(context) ? 28 : 24,
            backgroundImage: _profileImage(employee),
            child: _profileFallback(employee),
          ),

          SizedBox(width: Responsive.isDesktop(context) ? 20 : 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee["name"] ?? "",
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 16 : 14,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  employee["role"].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 10 : 10,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: Responsive.isDesktop(context)
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.center,
            children: [
              Text(
                employee["clockInTime"] != null
                    ? DateFormat(
                        'hh:mm:ss a',
                      ).format(DateTime.parse(employee["clockInTime"]))
                    : "--",
                style: TextStyle(
                  fontSize: Responsive.isDesktop(context) ? 14 : 12,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                status == 'early_clockin'
                    ? "Early"
                    : status == 'late'
                    ? "Late"
                    : "On Time",
                style: TextStyle(
                  fontSize: Responsive.isDesktop(context) ? 10 : 10,
                  fontWeight: FontWeight.bold,
                  color: status == 'early_clockin'
                      ? Colors.amber
                      : status == 'late'
                      ? Colors.red
                      : Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
