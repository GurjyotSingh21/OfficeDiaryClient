import 'package:flutter/material.dart';

class EmployeeFilterSheet extends StatefulWidget {
  final String activeSortOption;
  final String activeRoleFilter;
  final String blockedStatusFilter;
  final List<String> availableRoles;
  final String? userRole;
  final Function(String, String, String) onApplyFilters;
  final Function() onResetAll;

  const EmployeeFilterSheet({
    super.key,
    required this.activeSortOption,
    required this.activeRoleFilter,
    required this.blockedStatusFilter,
    required this.availableRoles,
    required this.userRole,
    required this.onApplyFilters,
    required this.onResetAll,
  });

  @override
  State<EmployeeFilterSheet> createState() => _EmployeeFilterSheetState();
}

class _EmployeeFilterSheetState extends State<EmployeeFilterSheet> {
  late String tempSortOption;
  late String tempRoleFilter;
  late String tempBlockedStatusFilter;

  @override
  void initState() {
    super.initState();
    tempSortOption = widget.activeSortOption;
    tempRoleFilter = widget.activeRoleFilter;
    tempBlockedStatusFilter = widget.blockedStatusFilter;
  }

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setModalState) {
        int filterCount = 0;
        if (tempSortOption != 'Newest to Oldest (Newest First)') {
          filterCount++;
        }
        if (tempRoleFilter != 'All') {
          filterCount++;
        }
        if (widget.userRole == 'admin' && tempBlockedStatusFilter != "All") {
          filterCount++;
        }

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
                const Text(
                  "Filter by :",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                      items: widget.availableRoles
                          .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          })
                          .toList(),
                    ),
                  ),
                ),
                if (widget.userRole == 'admin') ...[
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
                ],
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
                        onPressed: () {
                          widget.onResetAll();
                          Navigator.pop(context);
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
                          widget.onApplyFilters(
                            tempSortOption,
                            tempRoleFilter,
                            widget.userRole == 'admin'
                                ? tempBlockedStatusFilter
                                : 'Unblocked Employees', // Non-admins always apply unblocked filter
                          );
                          Navigator.pop(context);
                        },
                        child: Text("Apply Filters ($filterCount)"),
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
  }
}
