import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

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
      imageUrl: json['imageUrl'],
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
  String selectedRole = "All"; // role filter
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

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return "?";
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
        print("The employees response body: $decoded");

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

  Future<void> openWhatsApp(String phoneNumber) async {
    final Uri url = Uri.parse("https://wa.me/$phoneNumber");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri url = Uri(scheme: 'tel', path: phoneNumber);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = AppGoRouter.authNotifier.userRole;

    // Apply filters
    final filteredEmployees = employees.where((emp) {
      final matchesSearch = emp.name.toLowerCase().contains(
        query.toLowerCase(),
      );
      final matchesRole =
          (selectedRole == "All") ||
          (emp.role.toLowerCase() == selectedRole.toLowerCase());
      return matchesSearch && matchesRole;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Employees"),
        actions: [
          if (role == 'admin')
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final shouldRefresh = await context.pushNamed<bool>(
                  AppPath.createEmployee,
                );
                if (shouldRefresh == true) {
                  fetchEmployees();
                }
              },
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search + Filter Bar
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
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
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.sort),
                              onPressed: () {
                                // Sorting bottom sheet
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  builder: (context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ListTile(
                                            leading: const Icon(
                                              Icons.sort_by_alpha,
                                            ),
                                            title: const Text(
                                              "Sort by Name (A-Z)",
                                            ),
                                            onTap: () {
                                              setState(() {
                                                employees.sort(
                                                  (a, b) => a.name
                                                      .toLowerCase()
                                                      .compareTo(
                                                        b.name.toLowerCase(),
                                                      ),
                                                );
                                              });
                                              Navigator.pop(context);
                                            },
                                          ),
                                          ListTile(
                                            leading: const Icon(Icons.sort),
                                            title: const Text("Sort by Role"),
                                            onTap: () {
                                              setState(() {
                                                employees.sort(
                                                  (a, b) => a.role
                                                      .toLowerCase()
                                                      .compareTo(
                                                        b.role.toLowerCase(),
                                                      ),
                                                );
                                              });
                                              Navigator.pop(context);
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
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
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: selectedRole,
                        items:
                            ['All',
                                  'CEO',
                                  'General Manager',
                                  'Product Manager',
                                  'HR',
                                  'Team Leader',
                                  'Developer',
                                  'UI-UX Designer',
                                ]
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(r),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedRole = value;
                            });
                          }
                        },
                      ),
                    ],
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
                                  backgroundColor: theme.colorScheme.primary,
                                  radius: 28,
                                  backgroundImage: (emp.imageUrl != null)
                                      ? NetworkImage(emp.imageUrl!)
                                      : null,
                                  child:
                                      (emp.imageUrl == null ||
                                          emp.imageUrl!.isEmpty)
                                      ? Text(
                                          _getInitials(emp.name),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w300,
                                            fontSize: 25,
                                          ),
                                        )
                                      : null,
                                ),
                                title: Text(
                                  emp.name,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                subtitle: Text(
                                  emp.role.toUpperCase(),
                                  style: theme.textTheme.labelSmall,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (role == 'admin')
                                      IconButton(
                                        icon: const FaIcon(
                                          FontAwesomeIcons.whatsapp,
                                          color: Colors.green,
                                          size: 28,
                                        ),
                                        onPressed: () {
                                          openWhatsApp("9999999999");
                                        },
                                      ),
                                    if (role == 'admin')
                                      IconButton(
                                        icon: const Icon(Icons.phone),
                                        onPressed: () {
                                          makePhoneCall("9999999999");
                                        },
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
