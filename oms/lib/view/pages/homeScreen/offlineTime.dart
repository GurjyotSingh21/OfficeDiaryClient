import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/blocs/attendance/attendance_bloc.dart';
import 'package:go_router/go_router.dart';
import '/view/widgets/skeleton/employee_list_skeleton.dart';

class OfflineTimePage extends StatefulWidget {
  const OfflineTimePage({super.key});

  @override
  State<OfflineTimePage> createState() => _OfflineTimePageState();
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

class _OfflineTimePageState extends State<OfflineTimePage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isAscending = true;
  String _selectedOption = 'Today';

  final Map<String, String> _periodMap = {
    'Today': 'today',
    'Yesterday': 'yesterday',
    'This Week': 'week',
    'This Month': 'month',
  };

  @override
  void initState() {
    super.initState();
    _fetchData();
    _searchController.addListener(() => setState(() {}));
  }

  void _fetchData() {
    final period = _periodMap[_selectedOption] ?? 'today';
    context.read<AttendanceBloc>().add(FetchOfflineTime(period));
  }

  String formatDuration(String raw) {
    try {
      final parts = raw.split(':');
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return '${hours}h ${minutes}m';
    } catch (_) {
      return '--';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
        title: BlocBuilder<AttendanceBloc, AttendanceState>(
          builder: (context, state) {
            if (state is OfflineTimeLoaded) {
              return Text(
                "Offline Time (${state.offlineTime.length})",
                style: const TextStyle(fontWeight: FontWeight.w600),
              );
            }
            return const Text("Offline Time");
          },
        ),
        centerTitle: true,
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
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              child: Row(
                children: [
                  Expanded(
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
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onInverseSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).dividerColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedOption,
                        icon: const Icon(Icons.filter_alt, color: Colors.grey),
                        dropdownColor: Theme.of(context).cardColor,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        items: _periodMap.keys.map((label) {
                          return DropdownMenuItem(
                            value: label,
                            child: Text(label),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedOption = value);
                            _fetchData();
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<AttendanceBloc, AttendanceState>(
                builder: (context, state) {
                  if (state is AttendanceLoading) {
                    return const EmployeeListSkeleton();
                  } else if (state is AttendanceError) {
                    return Center(child: Text("Error: ${state.message}"));
                  } else if (state is OfflineTimeLoaded) {
                    List<Map<String, dynamic>> employees = state.offlineTime;

                    final query = _searchController.text.toLowerCase();
                    employees = employees.where((emp) {
                      final name = emp["name"].toString().toLowerCase();
                      final role = emp["role"].toString().toLowerCase();
                      return name.contains(query) || role.contains(query);
                    }).toList();

                    employees.sort((a, b) {
                      final nameA = a["name"].toString().toLowerCase();
                      final nameB = b["name"].toString().toLowerCase();
                      return _isAscending
                          ? nameA.compareTo(nameB)
                          : nameB.compareTo(nameA);
                    });

                    if (employees.isEmpty) {
                      return const Center(child: Text("No employees found"));
                    }

                    return RefreshIndicator(
                      onRefresh: () async => _fetchData(),
                      child: Responsive.isDesktop(context)
                          ? GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        3, // ← 2 cards per row on desktop
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio:
                                        3.8, // ← adjust card shape
                                  ),
                              itemCount: employees.length,
                              itemBuilder: (_, index) =>
                                  _employeeCard(context, employees[index]),
                            )
                          : Responsive.isTablet(context)
                          ? GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        2, // ← 2 cards per row on desktop
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio:
                                        3.8, // ← adjust card shape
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
                                final offlineRaw =
                                    employee["offline_time"] ?? "";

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
                                                  .isNotEmpty)
                                          ? CachedNetworkImageProvider(
                                              employee["profilepic"],
                                            )
                                          : null,
                                      child:
                                          (employee["profilepic"] == null ||
                                              employee["profilepic"].isEmpty)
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
                                    trailing: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          offlineRaw.isNotEmpty
                                              ? formatDuration(offlineRaw)
                                              : "--",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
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
