import 'package:flutter/material.dart';
import 'package:oms/model/leave_model.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/emp_leave/emp_leave_bloc.dart';
import 'package:oms/view/widgets/skeleton/emp_leave_skeleton.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class LeaveSummaryView extends StatefulWidget {
  final List<LeaveModel> pending;
  final List<LeaveModel> approved;
  final List<LeaveModel> rejected;
  final int availableLeave;
  final int leaveUsed;
  final String Function(String?) formatDate;
  final String Function(String?) formatDateMonth;
  final String Function(String, String) calculateDays;
  final bool isLoading;

  const LeaveSummaryView({
    super.key,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.availableLeave,
    required this.leaveUsed,
    required this.formatDate,
    required this.formatDateMonth,
    required this.calculateDays,
    this.isLoading = false,
  });

  @override
  State<LeaveSummaryView> createState() => _LeaveSummaryViewState();
}

class _LeaveSummaryViewState extends State<LeaveSummaryView> {
  int selectedTab = 0; // 0: Pending, 1: Approved, 2: Rejected

  @override
  Widget build(BuildContext context) {
    final tabs = [
      {"label": "Pending", "color": Colors.blue, "icon": Icons.hourglass_top},
      {"label": "Approved", "color": Colors.green, "icon": Icons.check_circle},
      {"label": "Rejected", "color": Colors.red, "icon": Icons.cancel},
    ];

    return Stack(
      children: [
        Column(
          children: [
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
                        onPressed: () => Navigator.pop(context),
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
                      onTap: () async {
                        if (widget.availableLeave > 0) {
                          final result = await context.pushNamed(
                            AppPath.empApplyLeaveForm,
                          );
                          if (result == true && mounted) {
                            context.read<LeaveBloc>().add(FetchLeavesEvent());
                          }
                        } else {
                          showToast(
                            context,
                            "Error",
                            "No Available leaves left",
                            ToastificationType.error,
                          );
                        }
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
                      children: List.generate(tabs.length, (index) {
                        final tab = tabs[index];
                        return _tabButton(
                          tab["label"] as String,
                          index,
                          tab["color"] as Color,
                          tab["icon"] as IconData,
                          selectedTab == index,
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: widget.isLoading
                        ? const LeaveHistorySkeletonList()
                        : _buildLeaveHistory(),
                  ),
                ],
              ),
            ),
          ],
        ),

        Positioned(
          top: 162,
          left: 16,
          right: 16,
          child: widget.isLoading
              ? const LeaveStatsSkeleton()
              : Card(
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
                          "Period January 1st - December 31st",
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium!.color,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _leaveStatCard(
                                "Available",
                                widget.availableLeave.toString(),
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _leaveStatCard(
                                "Leave Used",
                                widget.leaveUsed.toString(),
                                Colors.orange,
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
        onTap: () => setState(() => selectedTab = index),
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
                      : Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leaveStatCard(String title, String value, Color color) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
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
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveHistory() {
    List<LeaveModel> data;
    String status;
    if (selectedTab == 0) {
      data = widget.pending;
      status = "pending";
    } else if (selectedTab == 1) {
      data = widget.approved;
      status = "approved";
    } else {
      data = widget.rejected;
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
        final leave = data[idx];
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
                  widget.formatDate(leave.startDate),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Leave Date",
                            style: TextStyle(fontSize: 15),
                          ),
                          Text(
                            "${widget.formatDateMonth(leave.startDate)} - ${widget.formatDateMonth(leave.endDate)}",
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Total Days",
                            style: TextStyle(fontSize: 15),
                          ),
                          Text(
                            widget.calculateDays(
                              leave.startDate ?? "",
                              leave.endDate ?? "",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Icon(
                      status == "approved"
                          ? Icons.check_circle
                          : status == "rejected"
                          ? Icons.cancel
                          : Icons.hourglass_top,
                      size: 16,
                      color: status == "approved"
                          ? Colors.green
                          : status == "rejected"
                          ? Colors.red
                          : Colors.blue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      leave.status.toUpperCase(),
                      style: TextStyle(
                        color: status == "approved"
                            ? Colors.green
                            : status == "rejected"
                            ? Colors.red
                            : Colors.blue,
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