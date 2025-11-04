import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'teams_overview_list_event.dart';
import 'teams_overview_list_state.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:oms/controllers/services/base_api_service.dart';

class TeamsOverviewListBloc
    extends Bloc<TeamsOverviewListEvent, TeamsOverviewListState> {
  final TeamService _teamService;
  final AuthBloc _authBloc;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  TeamsOverviewListBloc({required AuthBloc authBloc, TeamService? teamService})
    : _authBloc = authBloc,
      _teamService = teamService ?? TeamService(),
      super(TeamsOverviewListInitial()) {
    on<FetchTeamsOverviewList>(_onFetchTeamsOverviewList);
    on<RefreshTeamsOverviewList>(_onRefreshTeamsOverviewList);
    on<DeleteTeamRequested>(_onDeleteTeamRequested);
  }

  //Fetches current user role
  Future<String?> _getRole() async {
    final state = _authBloc.state;
    if (state is Authenticated) {
      return state.role;
    }
    // Fallback: read from secure storage
    final storedRole = await _storage.read(key: 'user_role');
    return storedRole;
  }

  /// Handles fetching team members list.
  Future<void> _onFetchTeamsOverviewList(
    FetchTeamsOverviewList event,
    Emitter<TeamsOverviewListState> emit,
  ) async {
    emit(TeamsOverviewListLoading());
    try {
      final role = await _getRole();
      final teams =
          role == 'admin' ||
              role == 'ceo' ||
              role == 'product manager' ||
              role == 'general manager'
          ? await _teamService.fetchAllTeams()
          : await _teamService.fetchMyTeams();

      emit(TeamsOverviewListLoaded(teams));
    } on ApiException catch (e) {
      emit(TeamsOverviewListError(e.message));
    } catch (e) {
      emit(TeamsOverviewListError(e.toString()));
    }
  }

  /// Handles manual refresh action.
  Future<void> _onRefreshTeamsOverviewList(
    RefreshTeamsOverviewList event,
    Emitter<TeamsOverviewListState> emit,
  ) async {
    try {
      final role = await _getRole();

      final teams =
          role == 'admin' ||
              role == 'ceo' ||
              role == 'product manager' ||
              role == 'general manager'
          ? await _teamService.fetchAllTeams()
          : await _teamService.fetchMyTeams();

      emit(TeamsOverviewListLoaded(teams));
    } on ApiException catch (e) {
      emit(TeamsOverviewListError(e.message));
    } catch (e) {
      emit(TeamsOverviewListError(e.toString()));
    }
  }

  Future<void> _onDeleteTeamRequested(
    DeleteTeamRequested event,
    Emitter<TeamsOverviewListState> emit,
  ) async {
    emit(TeamDeletionInProgress());
    try {
      final result = await _teamService.deleteTeam(
        teamId: event.teamId,
        userId: event.userId,
      );

      if (result['success'] == true) {
        emit(TeamDeletedSuccessfully(result['message'] ?? 'Team deleted.'));
        add(FetchTeamsOverviewList()); // ✅ Refresh list after deletion
      } else {
        emit(TeamDeletionFailed(result['message'] ?? 'Failed to delete team.'));
      }
    } catch (e) {
      emit(TeamDeletionFailed('Error deleting team: $e'));
    }
  }
}
