import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/services/attendance_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NotClockedInPage extends StatefulWidget {
  const NotClockedInPage({super.key});

  @override
  State<NotClockedInPage> createState() => _NotClockedInPageState();
}

class _NotClockedInPageState extends State<NotClockedInPage> {
  List<Map<String, dynamic>>? _employees;
  bool _loading = true;
  bool _ascending = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchEmployees() async {
    final data = await AttendanceService().getNotClockedInEmployees();
    setState(() {
      _employees = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // ✅ Filter + sort employees (name OR role)
    List<Map<String, dynamic>> filteredEmployees = (_employees ?? []).where((
      employee,
    ) {
      final name = employee["name"].toString().toLowerCase();
      final role = employee["role"].toString().toLowerCase();
      final query = _searchController.text.toLowerCase();
      return name.contains(query) || role.contains(query);
    }).toList();

    filteredEmployees.sort(
      (a, b) => _ascending
          ? a["name"].toString().toLowerCase().compareTo(
              b["name"].toString().toLowerCase(),
            )
          : b["name"].toString().toLowerCase().compareTo(
              a["name"].toString().toLowerCase(),
            ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Not Clocked In (${_employees?.length ?? 0})",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            tooltip: "Sort",
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() {
                _ascending = !_ascending;
              });
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchEmployees,
              child: Column(
                children: [
                  // 🔍 Search bar with clear button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Search by Name or Role",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                tooltip: "Clear search",
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                  ),

                  // 📋 Employee List
                  Expanded(
                    child: filteredEmployees.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 200),
                              Center(
                                child: Text("All employees have clocked in 🎉"),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filteredEmployees.length,
                            itemBuilder: (context, index) {
                              final employee = filteredEmployees[index];

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.shadow.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    radius: 24,
                                    backgroundImage:
                                        (employee["profilePic"] != null &&
                                            employee["profilePic"]
                                                .toString()
                                                .isNotEmpty &&
                                            !employee["profilePic"]
                                                .toString()
                                                .contains("default.jpg"))
                                        ? CachedNetworkImageProvider(
                                            employee["profilePic"],
                                          )
                                        : null,
                                    child:
                                        (employee["profilePic"] == null ||
                                            employee["profilePic"]!.isEmpty)
                                        ? Text(
                                            employee["name"]
                                                .toString()
                                                .substring(0, 1)
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 25,
                                            ),
                                          )
                                        : null,
                                  ),
                                  title: Text(
                                    employee["name"] ?? "",
                                    style: TextStyle(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    employee["role"].toString().toUpperCase(),
                                    style: TextStyle(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
