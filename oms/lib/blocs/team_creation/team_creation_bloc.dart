import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:oms/model/employee_model.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
import 'package:equatable/equatable.dart';

part 'team_creation_event.dart';
part 'team_creation_state.dart';

class TeamCreationBloc extends Bloc<TeamCreationEvent, TeamCreationState> {
  final TeamService _teamService;

  TeamCreationBloc(this._teamService) : super(TeamCreationInitial()) {
    on<SubmitTeamCreation>(_onSubmitTeamCreation);

    on<LoadTeamEmployeesEvent>(_onLoadTeamEmployees);
    on<UpdateTitleEvent>((e, emit) => emit(state.copyWith(title: e.title)));
    on<UpdateDescriptionEvent>(
      (e, emit) => emit(state.copyWith(description: e.description)),
    );
    on<UpdateEmployeeEvent>(
      (e, emit) => emit(state.copyWith(employee: e.employee)),
    );
  }

  Future<void> _onLoadTeamEmployees(
    LoadTeamEmployeesEvent event,
    Emitter<TeamCreationState> emit,
  ) async {
    final result = await EmployeeListService().fetchEmployees();
    emit(state.copyWith(employees: result));
  }

  Future<void> _onSubmitTeamCreation(
    SubmitTeamCreation event,
    Emitter<TeamCreationState> emit,
  ) async {
    emit(TeamCreationLoading());
    try {
      final response = await _teamService.createTeam({
        "name": event.name,
        "description": event.description,
        "created_by": event.createdBy,
        "team_leader_id": event.teamLeaderId,
      });

      debugPrint("CreateTeam Response: ${response.statusCode}");
      if (response.statusCode == 201 || response.statusCode == 200) {
        emit(TeamCreationSuccess());
      } else {
        emit(TeamCreationError());
      }
    } catch (e) {
      debugPrint("Create Team Failed");
      emit(TeamCreationError());
    }
  }
}


// class TeamCreationBloc extends Bloc<TeamCreationEvent, TeamCreationState> {
// final TeamService _teamService;

// TeamCreationBloc(this._teamService) : super(TeamCreationInitial()) {
//   on<SubmitTeamCreation>(_onSubmitTeamCreation);
// }

// Future<void> _onSubmitTeamCreation(
//   SubmitTeamCreation event,
//   Emitter<TeamCreationState> emit,
// ) async {
//   emit(TeamCreationLoading());
//   try {
//     final response = await _teamService.createTeam({
//       "name": event.name,
//       "description": event.description,
//       "created_by": event.createdBy,
//       "team_leader_id": event.teamLeaderId,
//     });

//     // You can customize based on API response structure
//     if (response.statusCode == 201 || response.statusCode == 200) {
//       emit(const TeamCreationSuccess('Team created successfully!'));
//     } else {
//       emit(TeamCreationError('Failed to create team: ${response.body}'));
//     }
//   } catch (e) {
//     emit(TeamCreationError(e.toString()));
//   }
// }
// }