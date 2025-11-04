import 'package:equatable/equatable.dart';

abstract class TeamsOverviewListEvent extends Equatable {
  const TeamsOverviewListEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when teams list needs to be fetched.
class FetchTeamsOverviewList extends TeamsOverviewListEvent {}

/// Optional: Triggered when teams list is refreshed manually.
class RefreshTeamsOverviewList extends TeamsOverviewListEvent {}

///When team delete is used
class DeleteTeamRequested extends TeamsOverviewListEvent {
  final String teamId;
  final String userId;

  const DeleteTeamRequested({required this.teamId, required this.userId});

  @override
  List<Object?> get props => [teamId, userId];
}
