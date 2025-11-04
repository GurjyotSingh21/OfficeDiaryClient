part of 'project_creation_bloc.dart';

abstract class ProjectCreationEvent extends Equatable {
  const ProjectCreationEvent();

  @override
  List<Object?> get props => [];
}

class CreateProjectRequested extends ProjectCreationEvent {
  final String projectName;
  final String createdBy;
  final String priority;
  final String category;
  final int teamId;
  final String? description;
  final String? startDate;
  final String? teamName;
  final String? status;

  const CreateProjectRequested({
    required this.projectName,
    required this.createdBy,
    required this.priority,
    required this.category,
    required this.teamId,
    this.description,
    this.startDate,
    this.teamName,
    this.status,
  });

  @override
  List<Object?> get props => [
    projectName,
    createdBy,
    priority,
    category,
    teamId,
    description,
    startDate,
    teamName,
    status,
  ];
}
