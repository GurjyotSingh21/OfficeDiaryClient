import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';

class Employee {
  final String name;
  final String role;
  final String imageUrl;
  //To check where the contact details for employee exists or not.
  //If no datils, phone and message feature will be locked.
  // final bool isLocked;

  Employee({
    required this.name,
    required this.role,
    required this.imageUrl,
    // this.isLocked = false,
  });
}

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final List<Employee> employees = [
    Employee(
      name: "William Brown",
      role: "Product Engineer",
      imageUrl: "https://randomuser.me/api/portraits/men/1.jpg",
    ),
    Employee(
      name: "John Doe",
      role: "Product Engineer",
      imageUrl: "https://randomuser.me/api/portraits/men/2.jpg",
      // isLocked: true,
    ),
    Employee(
      name: "Alexa Bilonchi",
      role: "Product Engineer",
      imageUrl: "https://randomuser.me/api/portraits/women/1.jpg",
    ),
  ];

  String query = "";
  final FocusNode _searchFocusNode = FocusNode(); // ✅ add focus node

  @override
  void initState() {
    super.initState();
    // Whenever we enter this screen, unfocus the search bar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.unfocus();
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredEmployees = employees
        .where((emp) => emp.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Employees"),
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back),
        //   onPressed: () => context.pop(), //irrelevant for now since employee_screen is root
        // ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.goNamed(AppPath.createEmployee);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search Employees",
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  query = value;
                });
              },
              onTapOutside: (_) => _searchFocusNode.unfocus(),
            ),
          ),

          // Employee List
          Expanded(
            child: ListView.builder(
              itemCount: filteredEmployees.length,
              itemBuilder: (context, index) {
                final emp = filteredEmployees[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(emp.imageUrl),
                      radius: 28,
                    ),
                    title: Text(emp.name, style: theme.textTheme.bodyLarge),
                    subtitle: Text(emp.role, style: theme.textTheme.bodySmall),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.phone),
                          onPressed: () {},
                        ),
                        IconButton(icon: Icon(Icons.message), onPressed: () {}),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
