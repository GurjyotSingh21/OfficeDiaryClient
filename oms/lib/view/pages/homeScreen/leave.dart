import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class LeavePage extends StatelessWidget {
  const LeavePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final employees = [
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "profileImage": "https://randomuser.me/api/portraits/men/1.jpg",
        "attachment": "Sick Leave Document.pdf",
      },
      {
        "name": "Rose Jackson",
        "role": "Frontend Engineer",
        "profileImage": "https://randomuser.me/api/portraits/women/2.jpg",
        "attachment": "Family Emergency Leave.pdf",
      },
      {
        "name": "Ema Flare",
        "role": "UI/UX Engineer",
        "profileImage": "https://randomuser.me/api/portraits/women/3.jpg",
        "note":
            "Hi, I’m facing a family emergency and need to request 3 days of leave. Thank you for your understanding during this time.",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Leave (${employees.length})",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: employees.length,
        itemBuilder: (context, index) {
          final emp = employees[index];
          return LeaveCard(
            name: emp["name"] as String,
            role: emp["role"] as String,
            profileImage: emp["profileImage"] as String,
            attachment: emp["attachment"],
            note: emp["note"],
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

  const LeaveCard({
    super.key,
    required this.name,
    required this.role,
    required this.profileImage,
    this.attachment,
    this.note,
  });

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
            /// Top Row: Profile + Name + Role + Actions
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
                      Text(
                        name,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        role,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.chat_bubble_text,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      CupertinoIcons.phone,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// Attachment Section
            if (attachment != null) ...[
              Text(
                "Attachment:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.insert_drive_file, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        attachment!,
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.download, color: colorScheme.primary),
                  ],
                ),
              ),
            ],

            /// Note Section
            if (note != null) ...[
              Text(
                "Note :",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                note!,
                style: TextStyle(
                  fontSize: 13,
                  // ignore: deprecated_member_use
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
