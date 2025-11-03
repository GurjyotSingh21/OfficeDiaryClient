import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oms/blocs/attendance/attendance_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/view/widgets/skeleton/employee_list_skeleton.dart';

class NotClockedInPage extends StatefulWidget {
  const NotClockedInPage({super.key});

  @override
  State<NotClockedInPage> createState() => _NotClockedInPageState();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
      body: Column(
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
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: employees.length,
                      itemBuilder: (context, index) {
                        final employee = employees[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.shadow.withAlpha(13),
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
                                          .isNotEmpty &&
                                      !employee["profilepic"]
                                          .toString()
                                          .contains("default.jpg"))
                                  ? CachedNetworkImageProvider(
                                      employee["profilepic"],
                                    )
                                  : null,
                              child:
                                  (employee["profilepic"] == null ||
                                      employee["profilepic"]!.isEmpty)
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
                              employee["role"].toString().toUpperCase(),
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                return const EmployeeListSkeleton();
              },
            ),
          ),
        ],
      ),
    );
  }
}
