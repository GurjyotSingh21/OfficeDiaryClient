import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/router/go_router.dart';

class Employee {
  final int id;
  final String name;
  final String role;
  final String email;
  final String? imageUrl;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.imageUrl,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      role: json['role'] ?? 'N/A',
      email: json['email'] ?? '',
      imageUrl: json['imageUrl'], // may be null
    );
  }
}

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String baseUrl =
      'https://omsshopcarddserver-production.up.railway.app';

  List<Employee> employees = [];
  String query = "";
  final FocusNode _searchFocusNode = FocusNode();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEmployees();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.unfocus();
    });
  }

  Future<void> fetchEmployees() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/admin/employees'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final List<dynamic>? data = decoded['employees'] ?? decoded['data'];

        if (data != null) {
          setState(() {
            employees = data.map((e) => Employee.fromJson(e)).toList();
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
          print("No employees found in response: $decoded");
        }
      } else {
        setState(() => isLoading = false);
        print("Failed to load employees: ${response.statusCode}");
        print("Response body: ${response.body}");
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error: $e");
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = AppGoRouter.authNotifier.userRole;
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
          if (role == 'admin')
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final shouldRefresh = await context.pushNamed<bool>(
                  AppPath.createEmployee,
                );
                if (shouldRefresh == true) {
                  fetchEmployees(); // <-- reload employees
                }
              },
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                  child: filteredEmployees.isEmpty
                      ? const Center(child: Text("No employees found"))
                      : ListView.builder(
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
                                  backgroundImage: emp.imageUrl != null
                                      ? NetworkImage(emp.imageUrl!)
                                      : const AssetImage('assets/avatar.jpg')
                                            as ImageProvider,
                                  radius: 28,
                                ),
                                title: Text(
                                  emp.name,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                subtitle: Text(
                                  emp.role,
                                  style: theme.textTheme.bodySmall,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.phone),
                                      onPressed: () {},
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.message),
                                      onPressed: () {},
                                    ),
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
