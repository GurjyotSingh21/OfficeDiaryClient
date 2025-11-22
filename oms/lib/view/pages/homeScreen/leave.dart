import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:od_office_diary/model/leave_model.dart';
import '/blocs/auth/auth_bloc.dart';
import '/blocs/leave/leave_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/view/widgets/skeleton/leave_skeleton.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '/controllers/services/leave_service.dart';
import '/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  State<LeavePage> createState() => _LeavePageState();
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

class _LeavePageState extends State<LeavePage> {
  String _selectedStatus = 'All'; // Default filter value

  @override
  void initState() {
    super.initState();
    // Fetch leave data when the page is initialized
    final authState = context.read<AuthBloc>().state;
    String userId = '';
    String email = '';

    if (authState is Authenticated) {
      final user = authState.user;
      userId = user?['id'].toString() ?? '';
      email = user?['email'] ?? '';
    }

    context.read<LeaveBloc>().add(FetchLeaveData(userId: userId, email: email));
  }

  // Handle pull-to-refresh
  Future<void> _onRefresh(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    String userId = '';
    String email = '';

    if (authState is Authenticated) {
      final user = authState.user;
      userId = user?['id'].toString() ?? '';
      email = user?['email'] ?? '';
    }

    // Trigger FetchLeaveData event to refresh the leave data
    context.read<LeaveBloc>().add(FetchLeaveData(userId: userId, email: email));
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
        title: BlocBuilder<LeaveBloc, LeaveState>(
          builder: (context, state) {
            if (state is LeaveLoaded) {
              final filteredLeaves = state.leaves
                  .where(
                    (leave) =>
                        _selectedStatus == 'All' ||
                        leave.status == _selectedStatus,
                  )
                  .toList();
              return Text(
                "Leave (${filteredLeaves.length})",
                style: const TextStyle(fontWeight: FontWeight.w600),
              );
            }
            return const Text("Leave");
          },
        ),
        centerTitle: true,
        actions: [
          Stack(
            children: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.filter_list),
                onSelected: (value) {
                  setState(() {
                    _selectedStatus = value;
                  });
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'All', child: Text('All')),
                  const PopupMenuItem(value: 'pending', child: Text('Pending')),
                  const PopupMenuItem(
                    value: 'approved',
                    child: Text('Approved'),
                  ),
                  const PopupMenuItem(
                    value: 'rejected',
                    child: Text('Rejected'),
                  ),
                ],
              ),
              if (_selectedStatus != 'All')
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _responsiveBody(
        context,
        BlocBuilder<LeaveBloc, LeaveState>(
          builder: (context, state) {
            if (state is LeaveLoading) {
              return const LeaveSkeleton();
            } else if (state is LeaveError) {
              return Center(child: Text("Error: ${state.message}"));
            } else if (state is LeaveLoaded) {
              final leaves =
                  state.leaves
                      .where(
                        (leave) =>
                            _selectedStatus == 'All' ||
                            leave.status == _selectedStatus,
                      )
                      .toList()
                    ..sort((a, b) {
                      // Prioritize pending status
                      if (a.status == 'pending' && b.status != 'pending') {
                        return -1;
                      } else if (a.status != 'pending' &&
                          b.status == 'pending') {
                        return 1;
                      }
                      // For same status, sort by createdAt (FIFO, ascending)
                      final dateA = a.createdAt != null
                          ? DateTime.tryParse(a.createdAt!)
                          : a.startDate != null
                          ? DateTime.tryParse(a.startDate!)
                          : null;
                      final dateB = b.createdAt != null
                          ? DateTime.tryParse(b.createdAt!)
                          : b.startDate != null
                          ? DateTime.tryParse(b.startDate!)
                          : null;
                      if (dateA == null && dateB == null) return 0;
                      if (dateA == null) return 1;
                      if (dateB == null) return -1;
                      return dateA.compareTo(dateB);
                    });

              if (leaves.isEmpty) {
                return const Center(child: Text("No leave requests available"));
              }

              return RefreshIndicator(
                onRefresh: () => _onRefresh(context),
                child: Responsive.isDesktop(context)
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3, // ← 2 cards per row on desktop
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 3.8, // ← adjust card shape
                            ),
                        itemCount: leaves.length,
                        itemBuilder: (_, index) =>
                            _leavesCard(context, leaves[index]),
                      )
                    : Responsive.isTablet(context)
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, // ← 2 cards per row on Tablet
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 3.8, // ← adjust card shape
                            ),
                        itemCount: leaves.length,
                        itemBuilder: (_, index) =>
                            _leavesCard(context, leaves[index]),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: leaves.length,
                        itemBuilder: (context, index) {
                          final leave = leaves[index];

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
                            onActionCompleted: () {
                              final authState = context.read<AuthBloc>().state;
                              String userId = '';
                              String email = '';

                              if (authState is Authenticated) {
                                final user = authState.user;
                                userId = user?['id'].toString() ?? '';
                                email = user?['email'] ?? '';
                              }

                              // Refresh data via Bloc after action
                              context.read<LeaveBloc>().add(
                                FetchLeaveData(userId: userId, email: email),
                              );
                            },
                          );
                        },
                      ),
              );
            }

            return const LeaveSkeleton();
          },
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

  ImageProvider? _profileImage(LeaveModel emp) {
    if (emp.profileImage != null &&
        emp.profileImage.toString().isNotEmpty &&
        !emp.profileImage.toString().contains("default.jpg")) {
      return CachedNetworkImageProvider(emp.profileImage!);
    }
    return null;
  }

  Widget? _profileFallback(LeaveModel emp) {
    if (emp.profileImage == null || emp.profileImage.toString().isEmpty) {
      return Text(
        emp.userName.toString()[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 22),
      );
    }
    return null;
  }

  Widget _leavesCard(BuildContext context, LeaveModel employee) {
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
                  employee.userName,
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 18 : 16,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  employee.role.toString().toUpperCase(),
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

      await LeaveService(
        userId: userId,
        email: email,
      ).updateLeaveStatus(leaveId, "approved");

      showToast(
        context,
        "Success",
        "Leave approved",
        ToastificationType.success,
      );
      onActionCompleted();
    } catch (e) {
      showToast(
        context,
        "Error",
        "Error approving leave: $e",
        ToastificationType.error,
      );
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

      await LeaveService(
        userId: userId,
        email: email,
      ).updateLeaveStatus(leaveId, "rejected");

      showToast(
        context,
        "Success",
        "Leave rejected",
        ToastificationType.success,
      );
      onActionCompleted();
    } catch (e) {
      showToast(
        context,
        "Error",
        "Error rejecting leave: $e",
        ToastificationType.error,
      );
    }
  }

  Future<void> _deleteLeave(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Leave'),
          content: Text(
            'Are you sure you want to delete the leave request for $name?',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              style: TextButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        final authState = context.read<AuthBloc>().state;
        String userId = '';
        String email = '';

        if (authState is Authenticated) {
          final user = authState.user;
          userId = user?['id'].toString() ?? '';
          email = user?['email'] ?? '';
        }

        await LeaveService(userId: userId, email: email).deleteLeave(leaveId);

        showToast(
          context,
          "Success",
          "Leave deleted",
          ToastificationType.success,
        );
        onActionCompleted();
      } catch (e) {
        showToast(
          context,
          "Error",
          "Error deleting leave: $e",
          ToastificationType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    final Map<String, Map<String, dynamic>> statusConfig = {
      'approved': {
        'color': Colors.green.shade600,
        'background': Colors.green.shade100,
        'icon': Icons.check_circle,
      },
      'rejected': {
        'color': Colors.red.shade600,
        'background': Colors.red.shade100,
        'icon': Icons.cancel,
      },
      'pending': {
        'color': Colors.orange.shade600,
        'background': Colors.orange.shade100,
        'icon': Icons.hourglass_empty,
      },
    };

    final currentStatus = status?.toLowerCase() ?? 'pending';
    final statusColor =
        statusConfig[currentStatus]?['color'] ?? Colors.orange.shade600;
    final statusBackground =
        statusConfig[currentStatus]?['background'] ?? Colors.orange.shade100;
    final statusIcon =
        statusConfig[currentStatus]?['icon'] ?? Icons.hourglass_empty;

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
                        role.toString().toUpperCase(),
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
                    color: statusBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(statusIcon, size: width * 0.04, color: statusColor),
                      SizedBox(width: width * 0.015),
                      Text(
                        status?.toUpperCase() ?? "",
                        style: TextStyle(
                          fontSize: width * 0.03,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: width * 0.03),
            if (startDate != null && endDate != null)
              Text(
                "Duration: $startDate - $endDate",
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
                                  debugPrint(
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
            SizedBox(height: width * 0.04),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (status == "pending") ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveLeave(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: width * 0.03),
                      ),
                      icon: const Icon(Icons.check_circle, size: 20),
                      label: const Text(
                        "Approve",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _rejectLeave(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: width * 0.03),
                      ),
                      icon: const Icon(Icons.cancel, size: 20),
                      label: const Text(
                        "Reject",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ] else ...[
                  if (status != "pending") ...[
                    IconButton(
                      onPressed: () => _deleteLeave(context),
                      icon: Icon(Icons.delete, color: Colors.red.shade600),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
