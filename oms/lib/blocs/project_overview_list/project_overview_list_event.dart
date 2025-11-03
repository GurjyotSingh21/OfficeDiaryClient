part of 'project_overview_list_bloc.dart';

abstract class ProjectOverviewListEvent extends Equatable {
  const ProjectOverviewListEvent();

  @override
  List<Object?> get props => [];
}

class FetchProjects extends ProjectOverviewListEvent {
  final String token; // or any required filter

  const FetchProjects({required this.token});

  @override
  List<Object?> get props => [token];
}

class RefreshProjects extends ProjectOverviewListEvent {
  final String token;

  const RefreshProjects({required this.token});

  @override
  List<Object?> get props => [token];
}
