// lib/view/pages/taskScreen/task_list_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:oms/model/task_model.dart';


class TaskDetailScreen extends StatelessWidget {
  // This screen expects a list of tasks.
  final List<Task> tasks;

  const TaskDetailScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Received Task List"),
      ),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(
                child: Text(task.taskId.toString()),
              ),
              title: Text(task.taskName),
              subtitle: Text(task.taskDesc),
            ),
          );
        },
      ),
    );
  }
}