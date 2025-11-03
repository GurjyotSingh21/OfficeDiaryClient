import 'package:flutter_bloc/flutter_bloc.dart';
import '../../controllers/services/project_service.dart';
import 'package:equatable/equatable.dart';

part 'project_creation_event.dart';
part 'project_creation_state.dart';

class ProjectCreationBloc
    extends Bloc<ProjectCreationEvent, ProjectCreationState> {
  final ProjectService projectService;

  ProjectCreationBloc({required this.projectService})
    : super(ProjectCreationInitial()) {
    on<CreateProjectRequested>(_onCreateProjectRequested);
  }

  Future<void> _onCreateProjectRequested(
    CreateProjectRequested event,
    Emitter<ProjectCreationState> emit,
  ) async {
    emit(ProjectCreationLoading());
    try {
      final response = await projectService.createProject(event.token, {
        "name": event.name,
        "description": event.description,
        "team_id": event.teamId,
        "deadline": event.deadline,
        "created_by": event.createdBy,
      });

      if (response['success'] == true) {
        emit(ProjectCreationSuccess(response['project']));
      } else {
        emit(
          ProjectCreationFailure(
            response['message'] ?? "Failed to create project",
          ),
        );
      }
    } catch (e) {
      emit(ProjectCreationFailure("Error: ${e.toString()}"));
    }
  }
}
