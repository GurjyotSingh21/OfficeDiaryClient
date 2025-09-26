import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart'; // for opening PDFs/images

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
    try {
      final FlutterSecureStorage _storage = const FlutterSecureStorage();
      final token = await _storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse("https://omsshopcarddserver-production.up.railway.app/api/leaves/"),
        // Uri.parse("https://omsshopcarddserver-production.up.railway.app/api/leaves"),
        headers: {
          "role": "admin",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token", 
        },
      );

      if (response.statusCode == 200) {
        print("Leaves fetched successfully ${response.body}");
        final data = jsonDecode(response.body);
        setState(() {
          _leaves = data["leaves"] ?? [];
          _isLoading = false;
        });
      } else {
        print("Failed to load leaves: ${response.statusCode}");
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load leaves: ${response.statusCode}")),
        );
      }
    } catch (e) {
      print("Error fetching leaves: $e");
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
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
                    return LeaveCard(
                      name: leave["user_name"] ?? "Unknown",
                      role: leave["role"] ?? "",
                      profileImage: leave["profileImage"] ??
                          "https://ui-avatars.com/api/?name=${leave["user_name"] ?? "U"}",
                      attachment: leave["document_path"],
                      note: leave["reason"],
                      leaveType: leave["leave_type"],
                      status: leave["status"],
                      startDate: leave["start_date"],
                      endDate: leave["end_date"],
                    );
                  },
                ),
    );
  }
}

class LeaveCard extends StatelessWidget {
  final String name;
  final String role;
  final String profileImage;
  final String? attachment;
  final String? note;
  final String? leaveType;
  final String? status;
  final String? startDate;
  final String? endDate;

  const LeaveCard({
    super.key,
    required this.name,
    required this.role,
    required this.profileImage,
    this.attachment,
    this.note,
    this.leaveType,
    this.status,
    this.startDate,
    this.endDate,
  });

  void _openDocument(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open document")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? Colors.grey[900] : Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Row
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: NetworkImage(profileImage),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: TextStyle(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      Text(role,
                          style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant)),
                      if (leaveType != null)
                        Text("Type: $leaveType",
                            style: TextStyle(
                                fontSize: 12, color: colorScheme.primary)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: status == "approved"
                        ? Colors.green.shade100
                        : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status ?? "",
                    style: TextStyle(
                        fontSize: 12,
                        color: status == "approved"
                            ? Colors.green
                            : Colors.orange),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// Date Section
            if (startDate != null && endDate != null)
              Text("Duration: $startDate → $endDate",
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface.withValues(alpha:0.7))),

            const SizedBox(height: 8),

            /// Attachment Section
            if (attachment != null && attachment!.isNotEmpty) ...[
              Text("Attachment:",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: colorScheme.onSurface)),
              const SizedBox(height: 6),
              InkWell(
                onTap: () => _openDocument(context, attachment!),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color:
                            isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                        width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.insert_drive_file, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          attachment!.split("/").last,
                          style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.onSurface.withValues(alpha:0.7)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.open_in_new, color: colorScheme.primary),
                    ],
                  ),
                ),
              ),
            ],

            /// Note Section
            if (note != null && note!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text("Reason:",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: colorScheme.onSurface)),
              const SizedBox(height: 6),
              Text(note!,
                  style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface.withValues(alpha:0.7))),
            ],
          ],
        ),
      ),
    );
  }
}
