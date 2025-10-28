import 'package:flutter_bloc/flutter_bloc.dart';
import 'teams_overview_list_event.dart';
import 'teams_overview_list_state.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:oms/controllers/services/base_api_service.dart';

class TeamsOverviewListBloc
    extends Bloc<TeamsOverviewListEvent, TeamsOverviewListState> {
  final TeamService _teamService;

  TeamsOverviewListBloc({TeamService? teamService})
    : _teamService = teamService ?? TeamService(),
      super(TeamsOverviewListInitial()) {
    on<FetchTeamsOverviewList>(_onFetchTeamsOverviewList);
    on<RefreshTeamsOverviewList>(_onRefreshTeamsOverviewList);
  }

  /// Handles fetching team members list.
  Future<void> _onFetchTeamsOverviewList(
    FetchTeamsOverviewList event,
    Emitter<TeamsOverviewListState> emit,
  ) async {
    emit(TeamsOverviewListLoading());
    try {
      final teams = await _teamService.fetchAllTeams();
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
      final teams = await _teamService.fetchAllTeams();
      emit(TeamsOverviewListLoaded(teams));
    } on ApiException catch (e) {
      emit(TeamsOverviewListError(e.message));
    } catch (e) {
      emit(TeamsOverviewListError(e.toString()));
    }
  }
}
