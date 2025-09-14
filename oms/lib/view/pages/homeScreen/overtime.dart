import 'package:flutter/material.dart';

class OvertimePage extends StatelessWidget {
  const OvertimePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // 🔹 Sample employee list (replace with API or database later)
    final List<Map<String, String>> employees = [
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/1.jpg",
        "overtime": "14:00:00",
      },
      {
        "name": "John Doe",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/2.jpg",
        "overtime": "14:01:56",
      },
      {
        "name": "Alexa Bilonchi",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/women/3.jpg",
        "overtime": "14:00:35",
      },
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/4.jpg",
        "overtime": "14:20:10",
      },
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/5.jpg",
        "overtime": "13:58:30",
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
          "Overtime (${employees.length})",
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
          final employee = employees[index];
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
                backgroundImage: NetworkImage(employee["image"]!),
              ),
              title: Text(
                employee["name"]!,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                employee["role"]!,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    employee["overtime"]!,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: colorScheme.onSurface,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
