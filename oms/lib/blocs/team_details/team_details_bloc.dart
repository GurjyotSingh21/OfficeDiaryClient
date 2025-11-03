import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:equatable/equatable.dart';
import 'package:oms/model/team_model.dart';
import 'package:oms/model/employee_model.dart';
import 'package:oms/controllers/services/employee_list_service.dart';

part 'team_details_event.dart';
part 'team_details_state.dart';

class TeamDetailsBloc extends Bloc<TeamDetailsEvent, TeamDetailsState> {
  final TeamService _teamService;

  TeamDetailsBloc(this._teamService) : super(TeamDetailsInitial()) {
    on<FetchTeamDetails>(_onFetchTeamDetails);
    on<AddMemberToTeam>(_onAddMemberToTeam);
    on<RemoveMemberFromTeam>(_onRemoveMemberFromTeam);
    on<BlockTeamMember>(_onBlockTeamMember);
  }

  // 🧩 Fetch team details and members
  Future<void> _onFetchTeamDetails(
    FetchTeamDetails event,
    Emitter<TeamDetailsState> emit,
  ) async {
    emit(TeamDetailsLoading());
    try {
      // Fetch all teams (optional if you want single)
      final allTeams = await _teamService.fetchAllTeams();
      final team = allTeams.firstWhere((t) => t.id == event.teamId);

      // Fetch team members
      final members = await _teamService.fetchTeamMembers(event.teamId);
      final employees = await EmployeeListService().fetchEmployees();
      emit(
        TeamDetailsLoaded(team: team, members: members, employees: employees),
      );
    } catch (e) {
      emit(TeamDetailsError('Failed to load team details: $e'));
    }
  }

  // ➕ Add member to a team
  Future<void> _onAddMemberToTeam(
    AddMemberToTeam event,
    Emitter<TeamDetailsState> emit,
  ) async {
    try {
      await _teamService.addMember(event.teamId, event.userId);
      final allTeams = await _teamService.fetchAllTeams();
      final team = allTeams.firstWhere((t) => t.id == event.teamId);
      final members = await _teamService.fetchTeamMembers(event.teamId);
      final employees = await EmployeeListService().fetchEmployees();
      emit(
        TeamDetailsLoaded(team: team, members: members, employees: employees),
      );
      emit(
        TeamDetailsMemberAdded(
          team: team,
          members: members,
          employees: employees,
        ),
      );
    } catch (e) {
      emit(TeamDetailsError('Failed to add member: $e'));
    }
  }

  Future<void> _onRemoveMemberFromTeam(
    RemoveMemberFromTeam event,
    Emitter<TeamDetailsState> emit,
  ) async {
    try {
      await _teamService.removeMember(
        event.teamId,
        event.member,
      ); // ✅ Convert to Map
      final allTeams = await _teamService.fetchAllTeams();
      final team = allTeams.firstWhere((t) => t.id == event.teamId);
      final members = await _teamService.fetchTeamMembers(event.teamId);
      final employees = await EmployeeListService().fetchEmployees();
      emit(
        TeamDetailsLoaded(team: team, members: members, employees: employees),
      );
    } catch (e) {
      emit(TeamDetailsError('Failed to remove member: $e'));
    }
  }

  Future<void> _onBlockTeamMember(
    BlockTeamMember event,
    Emitter<TeamDetailsState> emit,
  ) async {
    try {
      await _teamService.blockMember(
        event.teamId,
        event.member,
      ); // ✅ Convert to Map
      final allTeams = await _teamService.fetchAllTeams();
      final team = allTeams.firstWhere((t) => t.id == event.teamId);
      final members = await _teamService.fetchTeamMembers(event.teamId);
      final employees = await EmployeeListService().fetchEmployees();
      emit(
        TeamDetailsLoaded(team: team, members: members, employees: employees),
      );
    } catch (e) {
      emit(TeamDetailsError('Failed to block member: $e'));
    }
  }
}
