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
      final response = await projectService.fetchAllProjects();
      if (response['success'] == true) {
        emit(ProjectOverviewListLoaded(projects: response['projects']));
      } else {
        emit(
          ProjectOverviewListError(
            message: response['message'] ?? 'Failed to load projects',
          ),
        );
      }
    } catch (e) {
      emit(ProjectOverviewListError(message: 'Error: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshProjects(
    RefreshProjects event,
    Emitter<ProjectOverviewListState> emit,
  ) async {
    try {
      final response = await projectService.fetchAllProjects();
      if (response['success'] == true) {
        emit(ProjectOverviewListLoaded(projects: response['projects']));
      } else {
        emit(
          ProjectOverviewListError(
            message: response['message'] ?? 'Failed to refresh projects',
          ),
        );
      }
    } catch (e) {
      emit(ProjectOverviewListError(message: 'Error: ${e.toString()}'));
    }
  }
}
