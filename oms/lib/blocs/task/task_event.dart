// lib/blocs/task/task_event.dart
part of 'task_bloc.dart';

abstract class TaskEvent {}

class FetchTasksEvent extends TaskEvent {
  final String projectId;
  final bool force;

  FetchTasksEvent({required this.projectId, this.force = false});
}

class RefreshTasksEvent extends TaskEvent {
  final String projectId;

  RefreshTasksEvent({required this.projectId});
}

class UpdateTaskStatusEvent extends TaskEvent {
  final dynamic taskId;
  final String newStatus;
  final String projectId;

  UpdateTaskStatusEvent({
    required this.taskId,
    required this.projectId,
    required this.newStatus,
  });
}

class SubmitDailyLogEvent extends TaskEvent {
  final dynamic taskId;
  final String log;
  final double hoursWorked;
  final String projectId;
  final List<Map<String, dynamic>>? images; // ✅ updated type

  SubmitDailyLogEvent({
    required this.taskId,
    required this.log,
    required this.hoursWorked,
    required this.projectId,
    this.images,
  });
}

class DeleteTaskEvent extends TaskEvent {
  final dynamic taskId;
  final String projectId;

  DeleteTaskEvent({required this.taskId, required this.projectId});
}
