// lib/models/task_model.dart
class Task {
  final int taskId;
  final String taskName;
  final String taskDesc;
  final DateTime date;

  Task({
    required this.taskId,
    required this.taskName,
    required this.taskDesc,
    required this.date,
  });
}
