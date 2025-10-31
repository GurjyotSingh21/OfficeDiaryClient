import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/employee/employee_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:oms/view/widgets/skeleton/employee_skeleton_item.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../widgets/employee_filter_sheet.dart';

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  String query = "";

  String _activeSortOption = 'Newest to Oldest (Newest First)';
  String _activeRoleFilter = 'All';
  String _blockedStatusFilter = "All"; // overridden for non-admins
  List<String> _availableRoles = ['All'];

  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  bool get _isFilterActive {
    final role = context.read<AuthBloc>().state.userRole;
    if (role == 'admin') {
      return _activeSortOption != 'Newest to Oldest (Newest First)' ||
          _activeRoleFilter != 'All' ||
          _blockedStatusFilter != "All";
    } else {
      return _activeSortOption != 'Newest to Oldest (Newest First)' ||
          _activeRoleFilter != 'All';
    }
  }

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    final role = authState.userRole;
    if (role != 'admin') _blockedStatusFilter = "Unblocked Employees";
    context.read<EmployeeBloc>().add(FetchEmployees());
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

  void _showFilterSortSheet() {
    final authState = context.read<AuthBloc>().state;
    final role = authState.userRole;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => EmployeeFilterSheet(
        activeSortOption: _activeSortOption,
        activeRoleFilter: _activeRoleFilter,
        blockedStatusFilter: _blockedStatusFilter,
        availableRoles: _availableRoles,
        userRole: role,
        onApplyFilters: (sortOption, roleFilter, blockedStatusFilter) {
          setState(() {
            _activeSortOption = sortOption;
            _activeRoleFilter = roleFilter;
            if (role == 'admin') {
              _blockedStatusFilter = blockedStatusFilter;
            }
          });
        },
        onResetAll: () {
          setState(() {
            _activeSortOption = 'Newest to Oldest (Newest First)';
            _activeRoleFilter = 'All';
            _blockedStatusFilter = role == 'admin'
                ? 'All'
                : 'Unblocked Employees';
            query = "";
            _searchController.clear();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final role = authState.userRole;

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text("Employees")),
      floatingActionButton: role == 'admin'
          ? FloatingActionButton(
              onPressed: () async {
                final shouldRefresh = await context.pushNamed<bool>(
                  AppPath.createEmployee,
                );
                if (shouldRefresh == true) {
                  context.read<EmployeeBloc>().add(FetchEmployees());
                }
              },
              tooltip: 'Add Employee',
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: BlocConsumer<EmployeeBloc, EmployeeState>(
        listener: (context, state) {
          if (state is EmployeeError) {
            showToast(
              context,
              "Error",
              state.message,
              ToastificationType.error,
            );
          }
        },
        builder: (context, state) {
          if (state is EmployeeLoading) {
            return ListView.builder(
              itemCount: 8,
              itemBuilder: (_, _) => const EmployeeSkeletonItem(),
            );
          } else if (state is EmployeeLoaded) {
            var employees = state.employees;

            // Extract available roles
            _availableRoles = [
              'All',
              ...{for (var e in employees) e.role},
            ];

            // Filtering
            employees = employees.where((emp) {
              final matchesSearch =
                  query.isEmpty ||
                  emp.name.toLowerCase().contains(query.toLowerCase());
              final matchesRole =
                  (_activeRoleFilter == "All") ||
                  (emp.role.toLowerCase() == _activeRoleFilter.toLowerCase());
              final matchesBlockedStatus = role == 'admin'
                  ? (_blockedStatusFilter == "All") ||
                        (_blockedStatusFilter == "Blocked Employees" &&
                            emp.status.toLowerCase() == 'blocked') ||
                        (_blockedStatusFilter == "Unblocked Employees" &&
                            emp.status.toLowerCase() != 'blocked')
                  : emp.status.toLowerCase() != 'blocked';

              return matchesSearch && matchesRole && matchesBlockedStatus;
            }).toList();

            // Sorting
            switch (_activeSortOption) {
              case 'Newest to Oldest (Newest First)':
                employees.sort((a, b) => b.id.compareTo(a.id));
                break;
              case 'Alphabetical (A → Z)':
                employees.sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                );
                break;
              case 'Alphabetical (Z → A)':
                employees.sort(
                  (a, b) =>
                      b.name.toLowerCase().compareTo(a.name.toLowerCase()),
                );
                break;
              case 'Role wise':
                employees.sort((a, b) {
                  int roleCompare = a.role.toLowerCase().compareTo(
                    b.role.toLowerCase(),
                  );
                  if (roleCompare != 0) return roleCompare;
                  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
                });
                break;
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: "Search Employees",
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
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
                  child: employees.isEmpty
                      ? const Center(child: Text("No employees found"))
                      : ListView.builder(
                          itemCount: employees.length,
                          itemBuilder: (context, index) {
                            final emp = employees[index];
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
                                  backgroundImage:
                                      (emp.imageUrl != null &&
                                          emp.imageUrl!.isNotEmpty)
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
                                            launchUrl(
                                              Uri.parse(
                                                "tel:${emp.phoneNumber}",
                                              ),
                                            );
                                          } else {
                                            showToast(
                                              context,
                                              "Phone Number Unavailable",
                                              "${emp.name} has not yet updated their phone number",
                                              ToastificationType.warning,
                                            );
                                          }
                                        },
                                      ),
                                    if (role == 'admin')
                                      IconButton(
                                        tooltip: "WhatsApp Message",
                                        icon: const Icon(
                                          FontAwesomeIcons.whatsapp,
                                        ),
                                        color: Colors.green,
                                        onPressed: () {
                                          if (emp.phoneNumber != "N/A") {
                                            final msg =
                                                "Hello ${emp.name},\nI am $role from Shoppcardd\nI wanted an update about ";
                                            final url =
                                                "https://wa.me/${emp.phoneNumber}?text=${Uri.encodeComponent(msg)}";
                                            launchUrl(Uri.parse(url));
                                          } else {
                                            showToast(
                                              context,
                                              "WhatsApp Number Unavailable",
                                              "${emp.name} has not yet updated their WhatsApp number",
                                              ToastificationType.warning,
                                            );
                                          }
                                        },
                                      ),
                                    if (role == 'admin')
                                      PopupMenuButton<String>(
                                        tooltip: 'Admin Actions',
                                        icon: const Icon(Icons.more_vert),
                                        onSelected: (value) async {
                                          final actionLabel = value == 'delete'
                                              ? 'Delete'
                                              : emp.status.toLowerCase() ==
                                                    'blocked'
                                              ? 'Unblock'
                                              : 'Block';

                                          final confirmed = await showDialog<bool>(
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
                                                  style: TextButton.styleFrom(
                                                    backgroundColor:
                                                        value == 'delete'
                                                        ? Colors.red
                                                        : emp.status
                                                                  .toLowerCase() ==
                                                              'blocked'
                                                        ? Colors.green
                                                        : Colors.orange,
                                                  ),
                                                  child: const Text(
                                                    'Confirm',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirmed == true) {
                                            final bloc = context
                                                .read<EmployeeBloc>();
                                            if (value == 'delete') {
                                              bloc.add(
                                                DeleteEmployeeEvent(emp.id),
                                              );
                                            } else if (value == 'block') {
                                              if (emp.status.toLowerCase() ==
                                                  'blocked') {
                                                bloc.add(
                                                  UnblockEmployeeEvent(emp.id),
                                                );
                                              } else {
                                                bloc.add(
                                                  BlockEmployeeEvent(emp.id),
                                                );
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
                                                Text('Delete Employee'),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'block',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  emp.status.toLowerCase() ==
                                                          'blocked'
                                                      ? Icons.lock_open
                                                      : Icons.block,
                                                  color:
                                                      emp.status
                                                              .toLowerCase() ==
                                                          'blocked'
                                                      ? Colors.green
                                                      : Colors.orange,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  emp.status.toLowerCase() ==
                                                          'blocked'
                                                      ? 'Unblock Employee'
                                                      : 'Block Employee',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
