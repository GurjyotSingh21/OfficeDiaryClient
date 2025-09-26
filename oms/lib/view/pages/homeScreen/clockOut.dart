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
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Clock out (${_employees?.length ?? 0})",
          style: TextStyle(fontWeight: FontWeight.w600),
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
                  final status = employee["status"];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.05),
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
                            employee["clockouttime"] != null
                                ? DateFormat('hh:mm:ss a').format(
                                    DateTime.parse(employee["clockouttime"]),
                                  )
                                : "--",
                            style: const TextStyle(fontWeight: FontWeight.w500),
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
    );
  }
}
