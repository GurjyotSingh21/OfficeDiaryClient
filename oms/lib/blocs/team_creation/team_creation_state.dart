part of 'team_creation_bloc.dart';

class TeamCreationState {
  final String title;
  final String description;
  final Employee? employee;
  final List<Employee> employees;
  final bool isSubmitting;
  final bool isSuccess;
  final bool isFailure;

  bool get isFormValid => title.isNotEmpty && description.isNotEmpty;

  TeamCreationState({
    this.title = '',
    this.description = '',
    this.employee,
    this.employees = const [],
    this.isSubmitting = false,
    this.isSuccess = false,
    this.isFailure = false,
  });

  TeamCreationState copyWith({
    String? title,
    String? description,
    Employee? employee,
    List<Employee>? employees,
    bool? isSubmitting,
    bool? isSuccess,
    bool? isFailure,
  }) {
    return TeamCreationState(
      title: title ?? this.title,
      description: description ?? this.description,
      employee: employee ?? this.employee,
      employees: employees ?? this.employees,
      isSubmitting: isSubmitting ?? false,
      isSuccess: isSuccess ?? false,
      isFailure: isFailure ?? false,
    );
  }
}

/// Initial empty state
class TeamCreationInitial extends TeamCreationState {}

/// While creating the team
class TeamCreationLoading extends TeamCreationState {}

/// Successfully created the team
class TeamCreationSuccess extends TeamCreationState {}

/// Error during creation
class TeamCreationError extends TeamCreationState {}
