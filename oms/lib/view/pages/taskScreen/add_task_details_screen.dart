import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class AddTaskDetailsScreen extends StatelessWidget {
  final String title;
  final String description;
  final DateTime deadline;
  final String employee;
  final int empId;
  final String taskPriority;
  final String projectId;
  final String projectName;

  const AddTaskDetailsScreen({
    super.key,
    required this.title,
    required this.description,
    required this.deadline,
    required this.employee,
    required this.empId,
    required this.taskPriority,
    required this.projectId,
    required this.projectName,
  });

  Future<String> getEmployeeById(int id) async {
    try {
      final data = await EmployeeListService().getEmployeeById(id);
      return data.role.toUpperCase();
    } catch (e) {
      debugPrint('Error fetching employee: $e');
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
    debugPrint("Employee id: $empId and Employee Name: $employee");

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
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith<Color>(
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
                        "projectId": projectId,
                      });

                      if (response.containsKey("task")) {
                        showToast(
                          context,
                          "Success",
                          "Task assigned successfully!",
                          ToastificationType.success,
                        );
                        context.pushReplacementNamed(
                          AppPath.task,
                          pathParameters: {
                            'projectId': projectId,
                            'projectName': projectName,
                          },
                        );
                      } else {
                        showToast(
                          context,
                          "Task Assignment Failed",
                          response["message"] ?? "Unknown error",
                          ToastificationType.error,
                        );
                      }
                    } catch (e) {
                      showToast(
                        context,
                        "Error",
                        "Failed to assign task: $e",
                        ToastificationType.error,
                      );
                    }
                  },
                  child: const Text(
                    "Assign Task",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
