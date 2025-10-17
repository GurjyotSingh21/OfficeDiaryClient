import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
// import 'package:oms/view/pages/taskScreen/task_screen.dart';

class AddTaskDetailsScreen extends StatelessWidget {
  final String title;
  final String description;
  final DateTime deadline;
  final String employee;
  final int empId;
  final String taskPriority;

  const AddTaskDetailsScreen({
    super.key,
    required this.title,
    required this.description,
    required this.deadline,
    required this.employee,
    required this.empId,
    required this.taskPriority,
  });

  Future<String> getEmployeeById(int id) async {
    try {
      final data = await EmployeeListService().getEmployeeById(id);
      return data.role.toUpperCase();
    } catch (e) {
      print('Error fetching employee: $e');
      return "Unknown";
    }
  }

  // Widget for read-only fields
  Widget _buildReadOnlyField(
    BuildContext context,
    String label,
    String value, {
    int? maxLines,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(
          value,
          maxLines: maxLines ?? 1,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    print("Employee id: $empId and Employee Name: $employee");

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text("Task Details")),
      body: FutureBuilder<String>(
        future: getEmployeeById(empId),
        builder: (context, snapshot) {
          String empRole = "Loading...";
          if (snapshot.connectionState == ConnectionState.done) {
            empRole = snapshot.hasData ? snapshot.data! : "Unknown";
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                _buildReadOnlyField(context, "Task Title", title),
                _buildReadOnlyField(
                  context,
                  "Task Description",
                  description,
                  maxLines: 4,
                ),
                _buildReadOnlyField(
                  context,
                  "Task Deadline",
                  "${deadline.day}/${deadline.month}/${deadline.year}",
                ),
                Text("Task will assign to", style: theme.textTheme.titleMedium),
                ListTile(
                  tileColor: theme.brightness == Brightness.light
                      ? Colors.grey.shade100
                      : Colors.grey.shade900,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: theme.brightness == Brightness.light
                          ? Colors.black
                          : Colors.white,
                    ),
                  ),
                  leading: CircleAvatar(child: Text(employee[0])),
                  title: Text(employee),
                  subtitle: Text(empRole),
                ),
                const SizedBox(height: 16),
                _buildReadOnlyField(context, "Task Priority", taskPriority),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color>(
                                (state) => theme.colorScheme.primary,
                              ),
                        ),
                        onPressed: () {
                          // TODO: implement save as draft
                        },
                        child: const Text(
                          "Save as draft",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color>(
                                (state) => theme.colorScheme.primary,
                              ),
                        ),
                        onPressed: () async {
                          try {
                            final response = await TaskService.createTask({
                              "title": title,
                              "description": description,
                              "priority": taskPriority,
                              "assignedTo": empId,
                              "dueDate": deadline.toIso8601String(),
                            });

                            if (response.containsKey("task")) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Task assigned successfully!"),
                                ),
                              );
                              context.pushReplacement('/task');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Failed to assign task: ${response["message"] ?? "Unknown error"}",
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Error: $e")),
                            );
                          }
                        },
                        child: const Text(
                          "Assign Task",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
