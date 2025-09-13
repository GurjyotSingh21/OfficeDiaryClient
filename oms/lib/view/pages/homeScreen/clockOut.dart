import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oms/controllers/services/attendance_service.dart';

class ClockOutPage extends StatefulWidget {
  const ClockOutPage({super.key});

  @override
  State<ClockOutPage> createState() => _ClockOutPageState();
}

class _ClockOutPageState extends State<ClockOutPage> {
  final _attendanceService = AttendanceService();
  List<Map<String, dynamic>>? _employees;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    final employees = await _attendanceService.getClockedOutEmployees();
    setState(() {
      _employees = employees;
      _loading = false;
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
          icon: Icon(Icons.arrow_back, color: colorScheme.onBackground),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Clock out (${_employees?.length ?? 0})",
          style: TextStyle(
            color: colorScheme.onBackground,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_employees == null || _employees!.isEmpty)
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
                itemCount: _employees!.length,
                itemBuilder: (context, index) {
                  final employee = _employees![index];
                  final isLate = employee["status"] == "early";

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundImage: (employee["profilePic"] != null)
                            ? NetworkImage(employee["profilePic"])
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
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            employee["check_out"] != null
                                ? DateFormat('hh:mm a').format(
                                    DateTime.parse(
                                      employee["record"]["check_out"],
                                    ),
                                  )
                                : "--",
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(width: 12),

                          // Show Early / On Time
                          Text(
                            isLate ? "On Time" : "Early",
                            style: TextStyle(
                              color: isLate ? Colors.green : Colors.deepOrange,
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
    );
  }
}
