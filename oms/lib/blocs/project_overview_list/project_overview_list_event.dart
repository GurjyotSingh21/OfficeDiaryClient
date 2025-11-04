part of 'project_overview_list_bloc.dart';

abstract class ProjectOverviewListEvent extends Equatable {
  const ProjectOverviewListEvent();

  @override
  List<Object?> get props => [];
}

class FetchProjects extends ProjectOverviewListEvent {
  const FetchProjects();
}

class RefreshProjects extends ProjectOverviewListEvent {
  const RefreshProjects();
}
