import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:oms/controllers/services/project_service.dart';

part 'project_overview_list_event.dart';
part 'project_overview_list_state.dart';

class ProjectOverviewListBloc
    extends Bloc<ProjectOverviewListEvent, ProjectOverviewListState> {
  final ProjectService projectService;

  ProjectOverviewListBloc({required this.projectService})
    : super(ProjectOverviewListInitial()) {
    on<FetchProjects>(_onFetchProjects);
    on<RefreshProjects>(_onRefreshProjects);
  }

  Future<void> _onFetchProjects(
    FetchProjects event,
    Emitter<ProjectOverviewListState> emit,
  ) async {
    emit(ProjectOverviewListLoading());
    try {
      final projects = await projectService.fetchAllProjects(event.token);
      emit(ProjectOverviewListLoaded(projects: projects));
    } catch (e) {
      emit(ProjectOverviewListError(message: e.toString()));
    }
  }

  Future<void> _onRefreshProjects(
    RefreshProjects event,
    Emitter<ProjectOverviewListState> emit,
  ) async {
    try {
      final projects = await projectService.fetchAllProjects(event.token);
      emit(ProjectOverviewListLoaded(projects: projects));
    } catch (e) {
      emit(ProjectOverviewListError(message: e.toString()));
    }
  }
}
