import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ClockOutPage extends StatefulWidget {
  const ClockOutPage({super.key});

  @override
  State<ClockOutPage> createState() => _ClockOutPageState();
}

class _ClockOutPageState extends State<ClockOutPage> {
  final _attendanceService = AttendanceService();
  List<Map<String, dynamic>>? _employees;
  List<Map<String, dynamic>>? _filteredEmployees;
  bool _loading = true;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    final employees = await _attendanceService.getClockedOutEmployees();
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
          "Clock out (${_filteredEmployees?.length ?? 0})",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by name or role",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onChanged: _filterEmployees,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : (_filteredEmployees == null || _filteredEmployees!.isEmpty)
                ? ListView(
                    children: const [
                      SizedBox(height: 200),
                      Center(child: Text("No employees clocked out")),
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
                              backgroundImage: (employee["profilePic"] != null)
                                  ? CachedNetworkImageProvider(
                                      employee["profilePic"],
                                    )
                                  : null,
                              child:
                                  (employee["profilePic"] == null ||
                                      employee["profilePic"]!.isEmpty)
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
                                  employee["clockouttime"] != null
                                      ? DateFormat('hh:mm:ss a').format(
                                          DateTime.parse(
                                            employee["clockouttime"],
                                          ),
                                        )
                                      : "--",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Show Early / On Time
                                Text(
                                  status == "early clockout"
                                      ? "Early Clockout"
                                      : status == "late clockout"
                                      ? "Late Clockout"
                                      : "On Time",
                                  style: TextStyle(
                                    color: status == "early clockout"
                                        ? Colors.deepOrange
                                        : status == "late clockout"
                                        ? Colors.yellow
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
