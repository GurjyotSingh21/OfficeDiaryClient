part of 'task_form_bloc.dart';

class TaskFormState {
  final String title;
  final String description;
  final DateTime? deadline;
  final Employee? employee;
  final String? priority;
  final List<Employee> employees;
  final bool isSubmitting;
  final bool isSuccess;
  final bool isFailure;

  bool get isFormValid =>
      title.isNotEmpty &&
      description.isNotEmpty &&
      deadline != null &&
      employee != null &&
      priority != null;

  TaskFormState({
    this.title = '',
    this.description = '',
    this.deadline,
    this.employee,
    this.priority,
    this.employees = const [],
    this.isSubmitting = false,
    this.isSuccess = false,
    this.isFailure = false,
  });

  TaskFormState copyWith({
    String? title,
    String? description,
    DateTime? deadline,
    Employee? employee,
    String? priority,
    List<Employee>? employees,
    bool? isSubmitting,
    bool? isSuccess,
    bool? isFailure,
  }) {
    return TaskFormState(
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      employee: employee ?? this.employee,
      priority: priority ?? this.priority,
      employees: employees ?? this.employees,
      isSubmitting: isSubmitting ?? false,
      isSuccess: isSuccess ?? false,
      isFailure: isFailure ?? false,
    );
  }
}
