import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/model/task_model.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  // Let's assume this is your list of tasks
  final List<Task> myTasks = [
    Task(
      taskId: 1,
      taskName: 'Update dashboard',
      taskDesc: 'Finish by EOD',
      date: DateTime.now(),
    ),
    Task(
      taskId: 2,
      taskName: 'Fix login bug',
      taskDesc: 'High priority issue',
      date: DateTime.now(),
    ),
    Task(
      taskId: 3,
      taskName: 'Deploy to production',
      taskDesc: 'Scheduled for 5 PM today',
      date: DateTime.now(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tasks"), centerTitle: true),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Here is the key part:
            // 1. We define a simple path for the destination screen.
            // 2. We pass the ENTIRE 'myTasks' list object into the 'extra' parameter.
            context.goNamed(PathName.taskDetail, extra: myTasks);
          },
          child: const Text("Send Task List to Detail Screen"),
        ),
      ),
    );
  }
}
