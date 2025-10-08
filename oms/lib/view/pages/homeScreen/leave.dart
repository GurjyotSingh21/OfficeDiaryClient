import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/leave_service.dart';
import 'package:oms/model/leave_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  List<LeaveModel> _leaves = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLeaves();
  }

  Future<void> fetchLeaves() async {
    setState(() => _isLoading = true);
    try {
      final authState = context.read<AuthBloc>().state;
      String userId = '';
      String email = '';

      if (authState is Authenticated) {
        final user = authState.user;
        userId = user?['id'].toString() ?? '';
        email = user?['email'] ?? '';
      }

      final leaves = await LeaveService(
        userId: userId,
        email: email,
      ).getAllEmpLeaves();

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
                  leaveId: leave.id,
                  name: leave.userName,
                  role: leave.role,
                  profileImage: leave.profileImage,
                  firstName: leave.userName.isNotEmpty
                      ? leave.userName[0].toUpperCase()
                      : "U",
                  attachment: leave.documentPath,
                  note: leave.reason,
                  leaveType: leave.leaveType,
                  status: leave.status,
                  startDate: formatDate(leave.startDate),
                  endDate: formatDate(leave.endDate),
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

  Future<void> _approveLeave(BuildContext context) async {
    try {
      final authState = context.read<AuthBloc>().state;
      String userId = '';
      String email = '';

      if (authState is Authenticated) {
        final user = authState.user;
        userId = user?['id'].toString() ?? '';
        email = user?['email'] ?? '';
      }

      final response = await LeaveService(
        userId: userId,
        email: email,
      ).updateLeaveStatus(leaveId, "approved");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Leave approved")));
      onActionCompleted();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error approving leave: $e")));
    }
  }

  Future<void> _rejectLeave(BuildContext context) async {
    try {
      final authState = context.read<AuthBloc>().state;
      String userId = '';
      String email = '';

      if (authState is Authenticated) {
        final user = authState.user;
        userId = user?['id'].toString() ?? '';
        email = user?['email'] ?? '';
      }

      final response = await LeaveService(
        userId: userId,
        email: email,
      ).updateLeaveStatus(leaveId, "rejected");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Leave rejected")));
      onActionCompleted();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error rejecting leave: $e")));
    }
  }

  Future<void> _deleteLeave(BuildContext context) async {
    try {
      final authState = context.read<AuthBloc>().state;
      String userId = '';
      String email = '';

      if (authState is Authenticated) {
        final user = authState.user;
        userId = user?['id'].toString() ?? '';
        email = user?['email'] ?? '';
      }

      final response = await LeaveService(
        userId: userId,
        email: email,
      ).deleteLeave(leaveId);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Leave deleted")));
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
                  radius: 24,
                  backgroundImage:
                      (profileImage != null && profileImage!.isNotEmpty)
                      ? CachedNetworkImageProvider(profileImage!)
                      : null,
                  child: (profileImage == null || profileImage!.isEmpty)
                      ? Text(
                          name.toString().substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                          ),
                        )
                      : null,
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
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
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
                onTap: () {
                  final isPdf = attachment!.toLowerCase().endsWith('.pdf');

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => isPdf
                          ? Scaffold(
                              appBar: AppBar(
                                title: const Text("Pdf Attachment"),
                              ),
                              body: SfPdfViewer.network(
                                attachment!,
                                onDocumentLoadFailed: (details) {
                                  print(
                                    "PDF load failed: ${details.description}",
                                  );
                                },
                              ),
                            )
                          : Scaffold(
                              appBar: AppBar(
                                title: const Text("Image Attachment"),
                              ),
                              body: Center(
                                child: CachedNetworkImage(
                                  imageUrl: attachment!,
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                            ),
                    ),
                  );
                },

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
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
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
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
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
                        ?.resolve({WidgetState.hovered}),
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
