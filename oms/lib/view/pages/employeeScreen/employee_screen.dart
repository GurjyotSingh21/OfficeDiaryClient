import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class Employee {
  final int id;
  final String name;
  final String role;
  final String email;
  final String? imageUrl;
  final String status;
  final String phoneNumber;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.imageUrl,
    required this.status,
    required this.phoneNumber,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'] ?? 'Unknown',
      role: json['role'] ?? 'N/A',
      email: json['email'] ?? '',
      imageUrl: json['profilepic'],
      status: json['status'] ?? 'Inactive',
      phoneNumber: json['phoneNumber'] ?? 'N/A',
    );
  }

  /// Computed property → blocked only if API status == "Blocked"
  bool get isBlocked => status.toLowerCase() == 'blocked';
}

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String baseUrl =
      'https://omsshopcarddserver-production-934b.up.railway.app';

  List<Employee> employees = [];
  List<Employee> originalEmployees = [];
  String query = "";

  String _activeSortOption = 'Newest to Oldest (Newest First)';
  String _activeRoleFilter = 'All';
  String _blockedStatusFilter = "All";
  List<String> _availableRoles = ['All'];

  final FocusNode _searchFocusNode = FocusNode();
  // UPDATED: Added a TextEditingController for better control over the search field
  final TextEditingController _searchController = TextEditingController();
  bool isLoading = true;

  // UPDATED: A getter to check if any filter is currently active.
  bool get _isFilterActive =>
      _activeSortOption != 'Newest to Oldest (Newest First)' ||
      _activeRoleFilter != 'All' ||
      _blockedStatusFilter != "All";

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
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return "?";
  }

  Future<void> fetchEmployees() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) {
      print("JWT Token is null. Aborting fetch.");
      setState(() => isLoading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/admin/employees'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        print("The All Employees are: ${response.body}");
        final decoded = jsonDecode(response.body);
        final List<dynamic>? data = decoded['employees'] ?? decoded['data'];

        if (data != null) {
          final fetchedEmployees = data
              .map((e) => Employee.fromJson(e))
              .toList();
          final roles = fetchedEmployees.map((e) => e.role).toSet().toList()
            ..sort();

          setState(() {
            employees = List<Employee>.from(fetchedEmployees);
            originalEmployees = List<Employee>.from(fetchedEmployees);
            _availableRoles = ['All', ...roles];
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
        }
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error fetching employees: $e");
    }
  }

  Future<void> blockEmployee(int userId) async {
    try {
      final success = await _employeeService.blockEmployee(userId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee blocked successfully")),
        );
        // Optionally refresh employee list
        fetchEmployees();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to block: $e")));
    }
  }

  Future<void> unblockEmployee(int userId) async {
    try {
      final success = await _employeeService.unblockEmployee(userId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee unblocked successfully")),
        );
        // Optionally refresh employee list
        fetchEmployees();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to unblock: $e")));
    }
  }

  final _employeeService = EmployeeListService();
  Future<void> deleteEmployee(int userId) async {
    try {
      final success = await _employeeService.deleteEmployee(userId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employee deleted successfully")),
        );
        // Optionally refresh employee list
        setState(() => isLoading = true);
        fetchEmployees();
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to delete: $e")));
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    // UPDATED: Dispose the controller
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSortSheet() {
    String tempSortOption = _activeSortOption;
    String tempRoleFilter = _activeRoleFilter;
    String tempBlockedStatusFilter = _blockedStatusFilter;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            int filterCount = 0;
            if (tempSortOption != 'Newest to Oldest (Newest First)') {
              filterCount++;
            }
            if (tempRoleFilter != 'All') filterCount++;
            if (tempBlockedStatusFilter != "All") filterCount++;

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                  left: 20,
                  right: 20,
                  top: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Filter by:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempSortOption =
                                  'Newest to Oldest (Newest First)';
                              tempRoleFilter = 'All';
                            });
                          },
                          child: const Text("Reset"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text("Sort by"),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: tempSortOption,
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setModalState(() => tempSortOption = newValue);
                            }
                          },
                          items:
                              <String>[
                                'Newest to Oldest (Newest First)',
                                'Alphabetical (A → Z)',
                                'Alphabetical (Z → A)',
                                'Role wise',
                              ].map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text("Filter by Role"),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: tempRoleFilter,
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setModalState(() => tempRoleFilter = newValue);
                            }
                          },
                          items: _availableRoles.map<DropdownMenuItem<String>>((
                            String value,
                          ) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text("Filter by Blocked Status"),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: tempBlockedStatusFilter,
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setModalState(
                                () => tempBlockedStatusFilter = newValue,
                              );
                            }
                          },
                          items:
                              [
                                'All',
                                'Blocked Employees',
                                'Unblocked Employees',
                              ].map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            // UPDATED: "Reset All" functionality
                            onPressed: () {
                              setState(() {
                                _activeSortOption =
                                    'Newest to Oldest (Newest First)';
                                _activeRoleFilter = 'All';
                                _blockedStatusFilter = 'All';
                                query = "";
                                _searchController.clear();
                              });
                              Navigator.pop(context); // Close the dialog
                            },
                            child: const Text("Reset All"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              setState(() {
                                _activeSortOption = tempSortOption;
                                _activeRoleFilter = tempRoleFilter;
                                _blockedStatusFilter = tempBlockedStatusFilter;
                              });
                              Navigator.pop(context);
                            },
                            child: Text("Apply Filters($filterCount)"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final role = authState.userRole;

    List<Employee> processedEmployees = employees.where((emp) {
      final matchesSearch =
          query.isEmpty || emp.name.toLowerCase().contains(query.toLowerCase());
      final matchesRole =
          (_activeRoleFilter == "All") ||
          (emp.role.toLowerCase() == _activeRoleFilter.toLowerCase());
      final matchesBlockedStatus =
          (_blockedStatusFilter == "All") ||
          (_blockedStatusFilter == "Blocked Employees" && emp.isBlocked) ||
          (_blockedStatusFilter == "Unblocked Employees" && !emp.isBlocked);

      return matchesSearch && matchesRole && matchesBlockedStatus;
    }).toList();

    switch (_activeSortOption) {
      case 'Newest to Oldest (Newest First)':
        final originalIndices = {
          for (var i = 0; i < originalEmployees.length; i++)
            originalEmployees[i].id: i,
        };
        processedEmployees.sort(
          (a, b) => (originalIndices[b.id] ?? 9999).compareTo(
            originalIndices[a.id] ?? 9999,
          ),
        );
        break;
      case 'Alphabetical (A → Z)':
        processedEmployees.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'Alphabetical (Z → A)':
        processedEmployees.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
        break;
      case 'Role wise':
        processedEmployees.sort((a, b) {
          int roleCompare = a.role.toLowerCase().compareTo(
            b.role.toLowerCase(),
          );
          if (roleCompare != 0) return roleCompare;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Employees"),
        actions: [
          if (role == 'admin')
            IconButton(
              tooltip: "Add Employee",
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
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    controller: _searchController, // UPDATED: Using controller
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: "Search Employees",
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      // Add clear button when text is present
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => query = '');
                              },
                              tooltip: "Clear search",
                            ),
                          IconButton(
                            tooltip: "Filter",
                            icon: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Icon(Icons.filter_list),
                                if (_isFilterActive)
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(1),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 12,
                                        minHeight: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            onPressed: _showFilterSortSheet,
                          ),
                        ],
                      ),
                    ),
                    onChanged: (value) => setState(() => query = value),
                    onTapOutside: (_) => _searchFocusNode.unfocus(),
                  ),
                ),
                Expanded(
                  child: processedEmployees.isEmpty
                      ? const Center(child: Text("No employees found"))
                      : ListView.builder(
                          itemCount: processedEmployees.length,
                          itemBuilder: (context, index) {
                            final emp = processedEmployees[index];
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
                                      ? CachedNetworkImageProvider(
                                          emp.imageUrl!,
                                        )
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
                                        tooltip: "Call",
                                        icon: const Icon(Icons.phone),
                                        color: Colors.blue,
                                        onPressed: () {
                                          if (emp.phoneNumber != "N/A") {
                                            final phoneNumber = emp.phoneNumber;
                                            launchUrl(
                                              Uri.parse("tel:$phoneNumber"),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${emp.name} has not yet updated their Phone number',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    if (role == 'admin')
                                      IconButton(
                                        tooltip: "Whatsapp Message",
                                        icon: const Icon(
                                          FontAwesomeIcons.whatsapp,
                                        ),
                                        color: Colors.green,
                                        onPressed: () {
                                          if (emp.phoneNumber != "N/A") {
                                            final phoneNumber = emp.phoneNumber;
                                            final message =
                                                "Hello ${emp.name},\nI am $role from Shoppcardd\nI wanted an update about ";
                                            final url =
                                                "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}";
                                            launchUrl(Uri.parse(url));
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${emp.name} has not yet updated their WhatsApp number',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    if (role == 'admin')
                                      PopupMenuButton<String>(
                                        tooltip: 'Admin Actions',
                                        icon: const Icon(Icons.more_vert),
                                        onSelected: (value) async {
                                          // Determine action label
                                          final actionLabel = value == 'delete'
                                              ? 'Delete'
                                              : emp.isBlocked
                                              ? 'Unblock'
                                              : 'Block';

                                          bool?
                                          confirmed = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: Text(
                                                '$actionLabel Employee',
                                              ),
                                              content: Text(
                                                'Are you sure you want to $actionLabel employee ${emp.name}?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.of(
                                                    context,
                                                  ).pop(false),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () => Navigator.of(
                                                    context,
                                                  ).pop(true),
                                                  child: Text(
                                                    actionLabel,
                                                    style: TextStyle(
                                                      color: value == 'delete'
                                                          ? Colors.red
                                                          : emp.isBlocked
                                                          ? Colors.green
                                                          : Colors.orange,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirmed == true) {
                                            if (value == 'delete') {
                                              deleteEmployee(emp.id);
                                              // ScaffoldMessenger.of(
                                              //   context,
                                              // ).showSnackBar(
                                              // SnackBar(
                                              //   content: Text(
                                              //     'Deleted ${emp.name}',
                                              //   ),
                                              // );
                                              // );
                                            } else if (value == 'block') {
                                              if (emp.isBlocked) {
                                                unblockEmployee(emp.id);
                                                // ScaffoldMessenger.of(
                                                //   context,
                                                // ).showSnackBar(
                                                //   SnackBar(
                                                //     content: Text(
                                                //       'Unblocked ${emp.name}',
                                                //     ),
                                                //   ),
                                                // );
                                              } else {
                                                blockEmployee(emp.id);
                                                // ScaffoldMessenger.of(
                                                //   context,
                                                // ).showSnackBar(
                                                //   SnackBar(
                                                //     content: Text(
                                                //       'Blocked ${emp.name}',
                                                //     ),
                                                //   ),
                                                // );
                                              }
                                            }
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.delete,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Delete Employee',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'block',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  emp.isBlocked
                                                      ? Icons.lock_open
                                                      : Icons.block,
                                                  color: emp.isBlocked
                                                      ? Colors.green
                                                      : Colors.orange,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  emp.isBlocked
                                                      ? 'Unblock Employee'
                                                      : 'Block Employee',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        elevation: 4,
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
