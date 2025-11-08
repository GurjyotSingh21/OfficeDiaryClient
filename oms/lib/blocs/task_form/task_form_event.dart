part of 'task_form_bloc.dart';

abstract class TaskFormEvent {}

class LoadEmployeesEvent extends TaskFormEvent {
  final int teamId;

  LoadEmployeesEvent(this.teamId);
}

class UpdateTitleEvent extends TaskFormEvent {
  final String title;
  UpdateTitleEvent(this.title);
}

class UpdateDescriptionEvent extends TaskFormEvent {
  final String description;
  UpdateDescriptionEvent(this.description);
}

class UpdateDeadlineEvent extends TaskFormEvent {
  final DateTime deadline;
  UpdateDeadlineEvent(this.deadline);
}

class UpdateEmployeeEvent extends TaskFormEvent {
  final Employee employee;
  UpdateEmployeeEvent(this.employee);
}

class UpdatePriorityEvent extends TaskFormEvent {
  final String priority;
  UpdatePriorityEvent(this.priority);
}

class SubmitTaskEvent extends TaskFormEvent {
  final int projectId;

  SubmitTaskEvent({required this.projectId});
}
