part of 'project_overview_list_bloc.dart';

abstract class ProjectOverviewListState extends Equatable {
  const ProjectOverviewListState();

  @override
  List<Object?> get props => [];
}

class ProjectOverviewListInitial extends ProjectOverviewListState {}

class ProjectOverviewListLoading extends ProjectOverviewListState {}

class ProjectOverviewListLoaded extends ProjectOverviewListState {
  final List<Map<String, dynamic>> projects;

  const ProjectOverviewListLoaded({required this.projects});

  @override
  List<Object?> get props => [projects];
}

class ProjectDeleted extends ProjectOverviewListState {
  final String message;

  const ProjectDeleted({required this.message});

  @override
  List<Object> get props => [message];
}

class ProjectOverviewListError extends ProjectOverviewListState {
  final String message;

  const ProjectOverviewListError({required this.message});

  @override
  List<Object?> get props => [message];
}
