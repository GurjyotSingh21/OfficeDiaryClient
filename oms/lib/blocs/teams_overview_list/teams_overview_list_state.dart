import 'package:equatable/equatable.dart';
import 'package:oms/model/team_model.dart';

/// Base abstract class for all states
abstract class TeamsOverviewListState extends Equatable {
  const TeamsOverviewListState();

  @override
  List<Object?> get props => [];
}

/// Initial state — before anything loads
class TeamsOverviewListInitial extends TeamsOverviewListState {}

/// Loading state — while fetching team data
class TeamsOverviewListLoading extends TeamsOverviewListState {}

/// Loaded state — data successfully fetched
class TeamsOverviewListLoaded extends TeamsOverviewListState {
  final List<TeamModel> teams;

  const TeamsOverviewListLoaded(this.teams);

  @override
  List<Object?> get props => [teams];
}

///Delete team states
class TeamDeletionInProgress extends TeamsOverviewListState {}

class TeamDeletedSuccessfully extends TeamsOverviewListState {
  final String message;
  const TeamDeletedSuccessfully(this.message);

  @override
  List<Object?> get props => [message];
}

class TeamDeletionFailed extends TeamsOverviewListState {
  final String error;
  const TeamDeletionFailed(this.error);

  @override
  List<Object?> get props => [error];
}

/// Error state — when something goes wrong
class TeamsOverviewListError extends TeamsOverviewListState {
  final String message;

  const TeamsOverviewListError(this.message);

  @override
  List<Object?> get props => [message];
}
