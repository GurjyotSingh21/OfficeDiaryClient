import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ClockInPage extends StatefulWidget {
  const ClockInPage({super.key});

  @override
  State<ClockInPage> createState() => _ClockInPageState();
}

class _ClockInPageState extends State<ClockInPage> {
  final _attendanceService = AttendanceService();
  List<Map<String, dynamic>>? _employees;
  List<Map<String, dynamic>>? _filteredEmployees;
  bool _loading = true;

  String _searchQuery = "";
  bool _isAscending = true; // filter flag

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    final employees = await _attendanceService.getClockedInEmployees();
    setState(() {
      _employees = employees;
      _filteredEmployees = employees;
      _loading = false;
    });
  }

  void _filterEmployees(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      _filteredEmployees = _employees!
          .where(
            (emp) =>
                emp["name"].toString().toLowerCase().contains(_searchQuery) ||
                emp["role"].toString().toLowerCase().contains(_searchQuery),
          )
          .toList();
    });
  }

  void _sortEmployees() {
    setState(() {
      _isAscending = !_isAscending;
      _filteredEmployees!.sort((a, b) {
        final nameA = a["name"].toString().toLowerCase();
        final nameB = b["name"].toString().toLowerCase();
        return _isAscending ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
      });
    });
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
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Clock in (${_filteredEmployees?.length ?? 0})",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: "Sort",
            icon: Icon(_isAscending ? Icons.sort_by_alpha : Icons.sort),
            onPressed: _sortEmployees,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search by name or role",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                    ),
                    onChanged: _filterEmployees,
                  ),
                ),

                Expanded(
                  child:
                      (_filteredEmployees == null ||
                          _filteredEmployees!.isEmpty)
                      ? ListView(
                          children: const [
                            SizedBox(height: 200),
                            Center(child: Text("No employees clocked in")),
                          ],
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchEmployees,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _filteredEmployees!.length,
                            itemBuilder: (context, index) {
                              final employee = _filteredEmployees![index];
                              final status = employee["status"];

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.shadow.withValues(
                                        alpha: 0.05,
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
                                        (employee["profilePic"] != null &&
                                            employee["profilePic"].isNotEmpty)
                                        ? CachedNetworkImageProvider(
                                            employee["profilePic"],
                                          )
                                        : null,
                                    child:
                                        (employee["profilePic"] == null ||
                                            employee["profilePic"].isEmpty)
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
                                        employee["clockintime"] != null
                                            ? DateFormat('hh:mm:ss a').format(
                                                DateTime.parse(
                                                  employee["clockintime"],
                                                ),
                                              )
                                            : "--",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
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
              ],
            ),
    );
  }
}
