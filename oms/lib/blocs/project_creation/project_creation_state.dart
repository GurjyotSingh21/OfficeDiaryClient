part of 'project_creation_bloc.dart';

abstract class ProjectCreationState extends Equatable {
  const ProjectCreationState();

  @override
  List<Object?> get props => [];
}

class ProjectCreationInitial extends ProjectCreationState {}

class ProjectCreationLoading extends ProjectCreationState {}

class ProjectCreationSuccess extends ProjectCreationState {
  final Map<String, dynamic> project;

  const ProjectCreationSuccess(this.project);

  @override
  List<Object?> get props => [project];
}

class ProjectCreationFailure extends ProjectCreationState {
  final String message;

  const ProjectCreationFailure(this.message);

  @override
  List<Object?> get props => [message];
}
