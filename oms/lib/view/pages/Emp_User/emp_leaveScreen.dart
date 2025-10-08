import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/leave_service.dart';

class EmpLeaveScreen extends StatefulWidget {
  const EmpLeaveScreen({super.key});

  @override
  State<EmpLeaveScreen> createState() => _EmpLeaveScreenState();
}

class _EmpLeaveScreenState extends State<EmpLeaveScreen>
    with SingleTickerProviderStateMixin {
  int totalLeaves = 12; //total leaves (define by company standards).
  int availableLeave = 0;
  int leaveUsed = 0;
  int selectedTab = 0; // 0: Pending, 1: Approved, 2: Rejected

  List<Map<String, dynamic>> pendingHistory = [];
  List<Map<String, dynamic>> approvedHistory = [];
  List<Map<String, dynamic>> rejectedHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchLeaves();
  }

  Future<void> _fetchLeaves() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final leaves = await LeaveService(
        userId: authState.user?['id'].toString() ?? '',
        email: authState.user?['email'] ?? '',
      ).getLeaveByEmpId();
      if (leaves.isNotEmpty) {
        if (!mounted) return;
        setState(() {
          for (final leave in leaves) {
            final status = leave.status.toLowerCase();
            final formatted = {
              "date": _formatDate(
                leave.startDate,
              ), // assuming created_at is not in model, perhaps add
              "from": _formatDateMonth(leave.startDate),
              "to": _formatDateMonth(leave.endDate),
              "days": _calculateDays(
                leave.startDate ?? "",
                leave.endDate ?? "",
              ),
              "status":
                  "${leave.status.toUpperCase()} at ${_formatDateTime(leave.endDate)}", // adjust
              "by": leave.role,
            };

            if (status == "pending") {
              pendingHistory.add(formatted);
            } else if (status == "approved") {
              approvedHistory.add(formatted);
            } else if (status == "rejected") {
              rejectedHistory.add(formatted);
            }
          }
          availableLeave = totalLeaves - approvedHistory.length;
          leaveUsed = approvedHistory.length;
        });
      }
    }
  }

  String _calculateDays(String from, String to) {
    try {
      final start = DateTime.parse(from);
      final end = DateTime.parse(to);
      final diff = end.difference(start).inDays + 1;
      return "$diff Days";
    } catch (_) {
      return "";
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat("dd-MMM-yyyy").format(parsed);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatDateMonth(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat("dd MMM").format(parsed);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat("dd-MMM-yyyy HH:mm").format(parsed);
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              // Header Section
              Container(
                height: 190,
                color: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.only(
                  top: 50,
                  bottom: 24,
                  left: 16,
                  right: 16,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 18),
                        IconButton(
                          tooltip: "Back",
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            context.pop();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Leave Summary",
                              style: TextStyle(
                                fontSize: 26,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "Submit and view your leave history",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          context.goNamed(AppPath.empApplyLeaveForm);
                        },
                        child: const Tooltip(
                          message: 'Apply for Leave',
                          child: Icon(Icons.add, color: Colors.white, size: 38),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 160),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          _tabButton(
                            "Pending",
                            0,
                            Colors.blue,
                            Icons.hourglass_top,
                            selectedTab == 0,
                          ),
                          _tabButton(
                            "Approved",
                            1,
                            Colors.green,
                            Icons.check_circle,
                            selectedTab == 1,
                          ),
                          _tabButton(
                            "Rejected",
                            2,
                            Colors.red,
                            Icons.cancel,
                            selectedTab == 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(child: _buildLeaveHistory()),
                  ],
                ),
              ),
            ],
          ),

          // Overlapping Total Leave Card
          Positioned(
            top: 162,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shadowColor: Colors.black.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Leave",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Period 1 Jan 2025 - 30 Dec 2025",
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodyMedium!.color,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _leaveStatCard(
                            title: "Available",
                            value: availableLeave.toString(),
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _leaveStatCard(
                            title: "Leave Used",
                            value: leaveUsed.toString(),
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(
    String label,
    int index,
    Color color,
    IconData icon,
    bool selected,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? color : Colors.grey.shade400),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? color
                      : Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leaveStatCard({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.circle, size: 12, color: color),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveHistory() {
    List<Map<String, dynamic>> data;
    String status;
    if (selectedTab == 0) {
      data = pendingHistory;
      status = "pending";
    } else if (selectedTab == 1) {
      data = approvedHistory;
      status = "approved";
    } else {
      data = rejectedHistory;
      status = "rejected";
    }

    if (data.isEmpty) {
      return Center(
        child: Text(
          "No $status leaves found.",
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: data.length,
      itemBuilder: (context, idx) {
        final item = data[idx];
        return Card(
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["date"] ?? "",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Leave Date",
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "${item['from']} - ${item['to']}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyLarge!.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "Total Days",
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item["days"] ?? "",
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyLarge!.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (item.containsKey("status")) const Divider(height: 20),
                if (selectedTab == 1 && item.containsKey("status"))
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item["status"] ?? "",
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 13,
                        ),
                      ),
                      // const Spacer(),
                      // Text(
                      //   "By ${item["by"]}",
                      //   style: TextStyle(
                      //     color: Theme.of(context).textTheme.bodyMedium!.color,
                      //     fontSize: 13,
                      //   ),
                      // ),
                    ],
                  ),
                if (selectedTab == 2 && item.containsKey("status"))
                  Row(
                    children: [
                      const Icon(Icons.cancel, size: 16, color: Colors.red),
                      const SizedBox(width: 6),
                      Text(
                        item["status"] ?? "",
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                      const Spacer(),
                      Text(
                        "By ${item["by"]}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
