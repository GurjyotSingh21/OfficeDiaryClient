part of 'team_details_bloc.dart';

abstract class TeamDetailsState extends Equatable {
  const TeamDetailsState();

  @override
  List<Object?> get props => [];
}

class TeamDetailsInitial extends TeamDetailsState {}

class TeamDetailsLoading extends TeamDetailsState {}

class TeamDetailsLoaded extends TeamDetailsState {
  final TeamModel team;
  final List<TeamMember> members;
  final List<Employee> employees;

  const TeamDetailsLoaded({
    required this.team,
    required this.members,
    required this.employees,
  });

  @override
  List<Object?> get props => [team, members, employees];
}

class TeamDetailsError extends TeamDetailsState {
  final String message;
  const TeamDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// NEW: emitted only when a member was successfully added.
/// Subclasses TeamDetailsLoaded so UI can treat it like loaded data but
/// still detect the "member added" event via `is TeamDetailsMemberAdded`.
class TeamDetailsMemberAdded extends TeamDetailsLoaded {
  const TeamDetailsMemberAdded({
    required TeamModel team,
    required List<TeamMember> members,
    required List<Employee> employees,
  }) : super(team: team, members: members, employees: employees);
}
