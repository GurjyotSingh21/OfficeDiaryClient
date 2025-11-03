part of 'project_creation_bloc.dart';

abstract class ProjectCreationEvent extends Equatable {
  const ProjectCreationEvent();

  @override
  List<Object?> get props => [];
}

class CreateProjectRequested extends ProjectCreationEvent {
  final String token;
  final String name;
  final String description;
  final String teamId;
  final String deadline;
  final String createdBy;

  const CreateProjectRequested({
    required this.token,
    required this.name,
    required this.description,
    required this.teamId,
    required this.deadline,
    required this.createdBy,
  });

  @override
  List<Object?> get props => [
    token,
    name,
    description,
    teamId,
    deadline,
    createdBy,
  ];
}
