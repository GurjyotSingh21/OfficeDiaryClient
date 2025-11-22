import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/blocs/attendance/attendance_bloc.dart';
import 'package:go_router/go_router.dart';
import '/view/widgets/skeleton/employee_list_skeleton.dart';

class NotClockedInPage extends StatefulWidget {
  const NotClockedInPage({super.key});

  @override
  State<NotClockedInPage> createState() => _NotClockedInPageState();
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

class _NotClockedInPageState extends State<NotClockedInPage> {
  bool _ascending = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(FetchNotClockedIn());
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width >= 1600) return 4; // Ultra-wide desktop
    if (width >= 1200) return 3; // Large desktop
    if (width >= 900) return 2; // Tablet landscape / small desktop
    return 1; // Mobile
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (mounted) {
              context.pop();
            }
          },
        ),
        title: BlocBuilder<AttendanceBloc, AttendanceState>(
          builder: (context, state) {
            if (state is NotClockedInLoaded) {
              return Text(
                "Not Clocked In (${state.notClockedIn.length})",
                style: const TextStyle(fontWeight: FontWeight.w600),
              );
            }
            return const Text("Not Clocked In");
          },
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            tooltip: "Sort",
            icon: const Icon(Icons.filter_list),
            onPressed: () => setState(() => _ascending = !_ascending),
          ),
        ],
      ),
      body: _responsiveBody(
        context,
        Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search by Name or Role",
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
            // BlocBuilder to listen for AttendanceBloc
            Expanded(
              child: BlocBuilder<AttendanceBloc, AttendanceState>(
                builder: (context, state) {
                  if (state is AttendanceLoading) {
                    return const EmployeeListSkeleton();
                  } else if (state is AttendanceError) {
                    return Center(child: Text("Error: ${state.message}"));
                  } else if (state is NotClockedInLoaded) {
                    List<Map<String, dynamic>> employees = state.notClockedIn;

                    // Filter by search
                    final query = _searchController.text.toLowerCase();
                    employees = employees.where((employee) {
                      final name = employee["name"].toString().toLowerCase();
                      final role = employee["role"].toString().toLowerCase();
                      return name.contains(query) || role.contains(query);
                    }).toList();

                    // Sort
                    employees.sort(
                      (a, b) => _ascending
                          ? a["name"].toString().toLowerCase().compareTo(
                              b["name"].toString().toLowerCase(),
                            )
                          : b["name"].toString().toLowerCase().compareTo(
                              a["name"].toString().toLowerCase(),
                            ),
                    );

                    if (employees.isEmpty) {
                      return const Center(
                        child: Text("All employees have clocked in 🎉"),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<AttendanceBloc>().add(FetchNotClockedIn());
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
                                            : 3,
                                      ),
                                  itemCount: employees.length,
                                  itemBuilder: (_, index) =>
                                      _employeeCard(context, employees[index]),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(12),
                                  itemCount: employees.length,
                                  itemBuilder: (_, index) =>
                                      _employeeCard(context, employees[index]),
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

    return Container(
      padding: EdgeInsets.all(Responsive.isDesktop(context) ? 20 : 12),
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
                  employee["name"],
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 18 : 16,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  employee["role"].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 15 : 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
