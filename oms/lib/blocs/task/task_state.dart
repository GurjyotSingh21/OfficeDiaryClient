// lib/blocs/task/task_state.dart
part of 'task_bloc.dart';

abstract class TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final Map<String, List<Map<String, dynamic>>> groupedTasks;
  final List<Map<String, dynamic>> statusOverview;

  TaskLoaded({required this.groupedTasks, required this.statusOverview});
}

class TaskActionInProgress extends TaskState {}

class TaskActionSuccess extends TaskState {
  final String message;
  TaskActionSuccess(this.message);
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
}
