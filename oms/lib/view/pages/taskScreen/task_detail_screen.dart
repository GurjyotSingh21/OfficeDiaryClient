import 'package:flutter/material.dart';
import 'package:oms/model/task_model.dart';

class TaskDetailScreen extends StatelessWidget {
  // This screen expects a list of tasks.
  final List<TaskModel> tasks;

  const TaskDetailScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Received Task List"),
      ),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(child: Text(task.id.toString())),
              title: Text(task.title),
              subtitle: Text(task.description),
            ),
          );
        },
      ),
    );
  }
}
