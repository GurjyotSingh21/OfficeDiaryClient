part of 'project_overview_list_bloc.dart';

abstract class ProjectOverviewListEvent extends Equatable {
  const ProjectOverviewListEvent();

  @override
  List<Object?> get props => [];
}

class FetchProjects extends ProjectOverviewListEvent {
  final String userRole;

  const FetchProjects({required this.userRole});
}

class RefreshProjects extends ProjectOverviewListEvent {
  final String userRole;

  const RefreshProjects({required this.userRole});
}

class DeleteProjectRequested extends ProjectOverviewListEvent {
  final String projectId;
  final String userId;

  const DeleteProjectRequested({required this.projectId, required this.userId});
}
