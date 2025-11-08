// lib/blocs/task/task_bloc.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final AuthBloc authBloc;

  TaskBloc({required this.authBloc}) : super(TaskLoading()) {
    on<FetchTasksEvent>(_onFetchTasks);
    on<RefreshTasksEvent>(_onRefreshTasks);
    on<UpdateTaskStatusEvent>(_onUpdateTaskStatus);
    on<SubmitDailyLogEvent>(_onSubmitDailyLog);
    on<DeleteTaskEvent>(_onDeleteTask);
  }

  Future<void> _onFetchTasks(
    FetchTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      final authState = authBloc.state;
      final isAdmin =
          authState is Authenticated && authState.role.toLowerCase() == 'admin';

      Map<String, List<Map<String, dynamic>>> groupedTasks = {
        "To Do": [],
        "In Progress": [],
        "Completed": [],
      };

      if (isAdmin) {
        final resp = await TaskService.getAllTasks(event.projectId);
        if (resp["success"] == true && resp["data"] is List) {
          final allTasks = resp["data"] as List;
          for (var t in allTasks) {
            final status = (t["status"] ?? "").toString();
            switch (status) {
              case "To-Do":
                groupedTasks["To Do"]!.add(Map<String, dynamic>.from(t));
                break;
              case "In-Progress":
                groupedTasks["In Progress"]!.add(Map<String, dynamic>.from(t));
                break;
              case "Completed":
                groupedTasks["Completed"]!.add(Map<String, dynamic>.from(t));
                break;
              default:
                // Unknown statuses go to To Do by default
                groupedTasks["To Do"]!.add(Map<String, dynamic>.from(t));
            }
          }
        }
      } else {
        final resp = await TaskService.getMyTasks(event.projectId);
        groupedTasks = {
          "To Do": List<Map<String, dynamic>>.from(resp["todo"] ?? []),
          "In Progress": List<Map<String, dynamic>>.from(
            resp["inProgress"] ?? [],
          ),
          "Completed": List<Map<String, dynamic>>.from(resp["completed"] ?? []),
        };
      }

      final totalCount = groupedTasks.values.fold<int>(
        0,
        (s, l) => s + (l.length),
      );

      final statusOverview = [
        {
          "title": "Total Tasks",
          "count": totalCount,
          "color": null,
          "icon": null,
        },
        {
          "title": "To-Do",
          "count": groupedTasks["To Do"]?.length ?? 0,
          "color": null,
          "icon": null,
        },
        {
          "title": "In-Progress",
          "count": groupedTasks["In Progress"]?.length ?? 0,
          "color": null,
          "icon": null,
        },
        {
          "title": "Completed",
          "count": groupedTasks["Completed"]?.length ?? 0,
          "color": null,
          "icon": null,
        },
      ];

      emit(
        TaskLoaded(groupedTasks: groupedTasks, statusOverview: statusOverview),
      );
    } catch (e) {
      emit(TaskError("Failed to load tasks: $e"));
    }
  }

  Future<void> _onRefreshTasks(
    RefreshTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    // simply call fetch
    add(FetchTasksEvent(projectId: event.projectId, force: true));
  }

  Future<void> _onUpdateTaskStatus(
    UpdateTaskStatusEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskActionInProgress());
    try {
      final updated = await TaskService.updateTaskStatus(
        event.taskId,
        event.newStatus,
      );
      final status = updated["status"];
      final completedAt = updated["completed_at"];
      final message = (status == "Completed" && completedAt != null)
          ? "Task marked as completed on ${DateTime.parse(completedAt).toLocal()}"
          : "Task moved to $status";

      // Refresh after updating
      add(FetchTasksEvent(projectId: event.projectId));
      emit(TaskActionSuccess(message));
    } catch (e) {
      add(FetchTasksEvent(projectId: event.projectId));
      emit(TaskError("Failed to update task status: $e"));
    }
  }

  Future<void> _onSubmitDailyLog(
    SubmitDailyLogEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskActionInProgress());

    try {
      final resp = await TaskService.submitDailyLog(
        taskId: event.taskId.toString(),
        log: event.log,
        hoursWorked: event.hoursWorked,
        imagesWithGPS: event.images ?? [],
        projectId: event.projectId,
      );
      debugPrint("Logs submit message: ${resp["message"]}");
      add(FetchTasksEvent(projectId: event.projectId));
      emit(TaskActionSuccess(resp["message"] ?? "Log submitted"));
    } catch (e) {
      debugPrint("Failed log submition");
      add(FetchTasksEvent(projectId: event.projectId));
      emit(TaskError("Failed to submit log: $e"));
    }
  }

  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskActionInProgress());
    try {
      final resp = await TaskService.deleteTask(event.taskId);
      add(FetchTasksEvent(projectId: event.projectId));
      emit(TaskActionSuccess(resp["message"] ?? "Task deleted"));
    } catch (e) {
      emit(TaskError("Failed to delete task: $e"));
    }
  }
}
