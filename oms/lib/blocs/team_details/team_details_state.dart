// import 'package:equatable/equatable.dart';
// import 'package:oms/model/team_model.dart';

// abstract class TeamDetailsState extends Equatable {
//   const TeamDetailsState();

//   @override
//   List<Object?> get props => [];
// }

// class TeamDetailsInitial extends TeamDetailsState {}

// class TeamDetailsLoading extends TeamDetailsState {}

// class TeamDetailsLoaded extends TeamDetailsState {
//   final TeamModel team;
//   final List<Map<String, dynamic>> members;

//   const TeamDetailsLoaded({required this.team, required this.members});

//   @override
//   List<Object?> get props => [team, members];
// }

// class TeamDetailsError extends TeamDetailsState {
//   final String message;
//   const TeamDetailsError(this.message);

//   @override
//   List<Object?> get props => [message];
// }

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
  final List<TeamMember> members; // ✅ Updated type

  const TeamDetailsLoaded({required this.team, required this.members});

  @override
  List<Object?> get props => [team, members];
}

class TeamDetailsError extends TeamDetailsState {
  final String message;
  const TeamDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}
