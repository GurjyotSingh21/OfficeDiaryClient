import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oms/controllers/services/leave_service.dart';
import 'package:url_launcher/url_launcher.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  List<dynamic> _leaves = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLeaves();
  }

  Future<void> fetchLeaves() async {
    setState(() => _isLoading = true);
    try {
      final leaves = await LeaveService().getAllEmpLeaves();
      setState(() {
        _leaves = leaves;
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching leaves: $e");
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error fetching leaves: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Leave (${_leaves.length})",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _leaves.isEmpty
          ? const Center(child: Text("No leave requests available"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _leaves.length,
              itemBuilder: (context, index) {
                final leave = _leaves[index];

                // Format dates
                String formatDate(String? isoDate) {
                  if (isoDate == null) return "-";
                  try {
                    final dt = DateTime.parse(isoDate).toLocal();
                    return DateFormat('dd MMM yyyy').format(dt);
                  } catch (_) {
                    return isoDate;
                  }
                }

                return LeaveCard(
                  leaveId: leave["id"].toString(),
                  name: leave["user_name"] ?? "Unknown",
                  role: leave["role"] ?? "",
                  profileImage: leave["profileImage"],
                  firstName: leave["user_name"]?.isNotEmpty == true
                      ? leave["user_name"]![0].toUpperCase()
                      : "U",
                  attachment: leave["document_path"],
                  note: leave["reason"],
                  leaveType: leave["leave_type"],
                  status: leave["status"],
                  startDate: formatDate(leave["start_date"]),
                  endDate: formatDate(leave["end_date"]),
                  onActionCompleted: fetchLeaves, // ✅ Refresh list after action
                );
              },
            ),
    );
  }
}

class LeaveCard extends StatelessWidget {
  final String name;
  final String role;
  final String? profileImage;
  final String firstName;
  final String? attachment;
  final String? note;
  final String? leaveType;
  final String? status;
  final String? startDate;
  final String? endDate;
  final String leaveId;
  final VoidCallback onActionCompleted;

  const LeaveCard({
    super.key,
    required this.name,
    required this.role,
    this.profileImage,
    required this.firstName,
    this.attachment,
    this.note,
    this.leaveType,
    this.status,
    this.startDate,
    this.endDate,
    required this.leaveId,
    required this.onActionCompleted,
  });

  void _openDocument(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open document")));
    }
  }

  Future<void> _approveLeave(BuildContext context) async {
    try {
      final response = await LeaveService().updateLeaveStatus(
        leaveId,
        "approved",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"] ?? "Leave approved")),
      );
      onActionCompleted();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error approving leave: $e")));
    }
  }

  Future<void> _rejectLeave(BuildContext context) async {
    try {
      final response = await LeaveService().updateLeaveStatus(
        leaveId,
        "rejected",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"] ?? "Leave rejected")),
      );
      onActionCompleted();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error rejecting leave: $e")));
    }
  }

  Future<void> _deleteLeave(BuildContext context) async {
    try {
      final response = await LeaveService().deleteLeave(leaveId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"] ?? "Leave deleted")),
      );
      onActionCompleted();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting leave: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final width = MediaQuery.of(context).size.width;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? Colors.grey[900] : Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(width * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: width * 0.07,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: profileImage != null && profileImage!.isNotEmpty
                      ? ClipOval(
                          child: Image.network(
                            profileImage!,
                            width: width * 0.14,
                            height: width * 0.14,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Text(
                              firstName,
                              style: TextStyle(
                                color: theme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : Text(
                          firstName,
                          style: TextStyle(
                            color: theme.cardColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                SizedBox(width: width * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: width * 0.035,
                        ),
                      ),
                      Text(
                        role,
                        style: TextStyle(
                          fontSize: width * 0.03,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (leaveType != null)
                        Text(
                          "Type: $leaveType",
                          style: TextStyle(
                            fontSize: width * 0.03,
                            color: colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.03,
                    vertical: width * 0.01,
                  ),
                  decoration: BoxDecoration(
                    color: status == "approved"
                        ? Colors.green.shade100
                        : status == "rejected"
                        ? Colors.red.shade100
                        : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status ?? "",
                    style: TextStyle(
                      fontSize: width * 0.03,
                      fontWeight: FontWeight.w600,
                      color: status == "approved"
                          ? Colors.green
                          : status == "rejected"
                          ? Colors.red
                          : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: width * 0.03),
            if (startDate != null && endDate != null)
              Text(
                "Duration: $startDate → $endDate",
                style: TextStyle(
                  fontSize: width * 0.03,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            SizedBox(height: width * 0.02),
            if (attachment != null && attachment!.isNotEmpty) ...[
              Text(
                "Attachment:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: width * 0.032,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: width * 0.015),
              InkWell(
                onTap: () => _openDocument(context, attachment!),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.03,
                    vertical: width * 0.025,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.insert_drive_file, size: 20),
                      SizedBox(width: width * 0.02),
                      Expanded(
                        child: Text(
                          attachment!.split("/").last,
                          style: TextStyle(
                            fontSize: width * 0.03,
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.open_in_new, color: colorScheme.primary),
                    ],
                  ),
                ),
              ),
            ],
            if (note != null && note!.isNotEmpty) ...[
              SizedBox(height: width * 0.03),
              Text(
                "Reason:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: width * 0.032,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: width * 0.015),
              Text(
                note!,
                style: TextStyle(
                  fontSize: width * 0.03,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
            // 🔹 Action Buttons Row
            SizedBox(height: width * 0.04),
            Row(
              children: [
                if (status == "pending") ...[
                  ElevatedButton.icon(
                    onPressed: () => _approveLeave(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      backgroundColor: Theme.of(
                        context,
                      ).buttonTheme.colorScheme?.primary,
                      foregroundColor: Theme.of(
                        context,
                      ).buttonTheme.colorScheme?.onPrimary,
                    ),
                    icon: const Icon(Icons.check),
                    label: const Text("Approve"),
                  ),
                  SizedBox(width: 18), // spacing between buttons
                  ElevatedButton.icon(
                    onPressed: () => _rejectLeave(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      backgroundColor: Theme.of(
                        context,
                      ).buttonTheme.colorScheme?.error,
                      foregroundColor: Theme.of(
                        context,
                      ).buttonTheme.colorScheme?.onError,
                      enableFeedback: true,
                    ),
                    icon: const Icon(Icons.close),
                    label: const Text("Reject"),
                  ),
                ],
                const Spacer(), // ✅ pushes delete icon to fixed right position
                IconButton(
                  onPressed: () => _deleteLeave(context),
                  icon: Icon(
                    Icons.delete,
                    color: Theme.of(context).iconButtonTheme.style?.iconColor
                        ?.resolve({MaterialState.hovered}),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
