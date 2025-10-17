// lib/blocs/task/task_event.dart
part of 'task_bloc.dart';

abstract class TaskEvent {}

class FetchTasksEvent extends TaskEvent {
  // optionally you can pass a forceRefresh flag later
  final bool force;
  FetchTasksEvent({this.force = false});
}

class RefreshTasksEvent extends TaskEvent {}

class UpdateTaskStatusEvent extends TaskEvent {
  final dynamic taskId;
  final String newStatus;

  UpdateTaskStatusEvent({required this.taskId, required this.newStatus});
}

class SubmitDailyLogEvent extends TaskEvent {
  final dynamic taskId;
  final String log;
  final double hoursWorked;
  final List<Map<String, dynamic>>? images; // ✅ updated type

  SubmitDailyLogEvent({
    required this.taskId,
    required this.log,
    required this.hoursWorked,
    this.images,
  });
}

class DeleteTaskEvent extends TaskEvent {
  final dynamic taskId;

  DeleteTaskEvent({required this.taskId});
}
