import 'package:flutter/material.dart';

class NotClockedInPage extends StatelessWidget {
  const NotClockedInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final List<Map<String, String>> employees = [
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/1.jpg",
      },
      {
        "name": "John Doe",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/2.jpg",
      },
      {
        "name": "Alexa Bilonchi",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/women/3.jpg",
      },
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/4.jpg",
      },
      {
        "name": "William Brown",
        "role": "Product Engineer",
        "image": "https://randomuser.me/api/portraits/men/5.jpg",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onBackground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Not Clock in yet (${employees.length})",
          style: TextStyle(
            color: colorScheme.onBackground,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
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
                  color: colorScheme.shadow.withOpacity(0.05),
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
                  Icon(Icons.message_outlined, color: colorScheme.primary),
                  const SizedBox(width: 16),
                  Icon(Icons.call, color: colorScheme.primary),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
