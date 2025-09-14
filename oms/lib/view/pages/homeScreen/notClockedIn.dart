import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/services/attendance_service.dart';

class NotClockedInPage extends StatefulWidget {
  const NotClockedInPage({super.key});

  @override
  State<NotClockedInPage> createState() => _NotClockedInPageState();
}

class _NotClockedInPageState extends State<NotClockedInPage> {
  List<Map<String, dynamic>>? _employees;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    final data = await AttendanceService().getNotClockedInEmployees();
    setState(() {
      _employees = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Not Clocked In (${_employees?.length ?? 0})",
          style: TextStyle(color: colorScheme.onSurface),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchEmployees,
              child: (_employees == null || _employees!.isEmpty)
                  ? ListView(
                      children: const [
                        SizedBox(height: 200),
                        Center(child: Text("All employees have clocked in 🎉")),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _employees!.length,
                      itemBuilder: (context, index) {
                        final employee = _employees![index];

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
                                      employee["profilePic"]
                                          .toString()
                                          .isNotEmpty &&
                                      !employee["profilePic"]
                                          .toString()
                                          .contains("default.jpg"))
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
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
