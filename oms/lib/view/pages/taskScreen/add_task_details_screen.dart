// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:oms/controllers/services/task_service.dart';

// class AddTaskDetailsScreen extends StatelessWidget {
//   final String title;
//   final String description;
//   final DateTime deadline;
//   final String employee;
//   final String taskPriority;

//   const AddTaskDetailsScreen({
//     super.key,
//     required this.title,
//     required this.description,
//     required this.deadline,
//     required this.employee,
//     required this.taskPriority,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Scaffold(
//       appBar: AppBar(title: const Text("Task Details")),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: ListView(
//           children: [
//             Text("Task Title", style: theme.textTheme.titleMedium),
//             TextField(
//               controller: TextEditingController(text: title),
//               readOnly: true,
//             ),
//             const SizedBox(height: 16),
//             Text("Task Description", style: theme.textTheme.titleMedium),
//             TextField(
//               controller: TextEditingController(text: description),
//               readOnly: true,
//               maxLines: 4,
//             ),
//             const SizedBox(height: 16),
//             Text("Task Deadline", style: theme.textTheme.titleMedium),
//             TextField(
//               controller: TextEditingController(
//                 text: "${deadline.day}/${deadline.month}/${deadline.year}",
//               ),
//               readOnly: true,
//             ),
//             const SizedBox(height: 16),
//             Text("Task will assign to", style: theme.textTheme.titleMedium),
//             ListTile(
//               tileColor: theme.brightness == Brightness.light
//                   ? Colors.grey.shade100
//                   : Colors.grey.shade900,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 side: BorderSide(
//                   color: theme.brightness == Brightness.light
//                       ? Colors.black
//                       : Colors.white,
//                 ),
//               ),
//               //Logic for adding image not set yet, will do once confirmed from backend
//               leading: CircleAvatar(child: Text(employee[0])),
//               title: Text(employee),
//               subtitle: const Text("Product Engineer"),
//             ),
//             const SizedBox(height: 16),
//             Text("Task Priority", style: theme.textTheme.titleMedium),
//             TextField(
//               controller: TextEditingController(text: taskPriority),
//               readOnly: true,
//             ),
//             const SizedBox(height: 24),
//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     style: ButtonStyle(
//                       backgroundColor: WidgetStateProperty.resolveWith<Color>(
//                         (state) => theme.brightness == Brightness.light
//                             ? theme.colorScheme.primary
//                             : theme.colorScheme.primary,
//                       ),
//                     ),
//                     onPressed: () {},
//                     child: const Text(
//                       "Save as draft",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: ElevatedButton(
//                     style: ButtonStyle(
//                       backgroundColor: WidgetStateProperty.resolveWith<Color>(
//                         (state) => theme.brightness == Brightness.light
//                             ? theme.colorScheme.primary
//                             : theme.colorScheme.primary,
//                       ),
//                     ),
//                     onPressed: () {
//                       // Submit to backend
//                     },
//                     child: const Text(
//                       "Assign Task",
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:oms/view/pages/taskScreen/task_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    print("Employee id: $empId and Employee Name: $employee");

    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Text("Task Title", style: theme.textTheme.titleMedium),
            TextField(
              controller: TextEditingController(text: title),
              readOnly: true,
            ),
            const SizedBox(height: 16),
            Text("Task Description", style: theme.textTheme.titleMedium),
            TextField(
              controller: TextEditingController(text: description),
              readOnly: true,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Text("Task Deadline", style: theme.textTheme.titleMedium),
            TextField(
              controller: TextEditingController(
                text: "${deadline.day}/${deadline.month}/${deadline.year}",
              ),
              readOnly: true,
            ),
            const SizedBox(height: 16),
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
              subtitle: const Text("Product Engineer"),
            ),
            const SizedBox(height: 16),
            Text("Task Priority", style: theme.textTheme.titleMedium),
            TextField(
              controller: TextEditingController(text: taskPriority),
              readOnly: true,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.resolveWith<Color>(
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
                      backgroundColor: MaterialStateProperty.resolveWith<Color>(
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
                          context.push('/task');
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
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text("Error: $e")));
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
      ),
    );
  }
}
