// import 'package:equatable/equatable.dart';

// abstract class TeamDetailsEvent extends Equatable {
//   const TeamDetailsEvent();

//   @override
//   List<Object?> get props => [];
// }

// class FetchTeamDetails extends TeamDetailsEvent {
//   final String teamId;
//   const FetchTeamDetails(this.teamId);

//   @override
//   List<Object?> get props => [teamId];
// }

// class AddMemberToTeam extends TeamDetailsEvent {
//   final String teamId;
//   final Map<String, dynamic> memberData;
//   const AddMemberToTeam(this.teamId, this.memberData);

//   @override
//   List<Object?> get props => [teamId, memberData];
// }

// class RemoveMemberFromTeam extends TeamDetailsEvent {
//   final String teamId;
//   final Map<String, dynamic> memberData;
//   const RemoveMemberFromTeam(this.teamId, this.memberData);

//   @override
//   List<Object?> get props => [teamId, memberData];
// }

// class BlockTeamMember extends TeamDetailsEvent {
//   final String teamId;
//   final Map<String, dynamic> blockData;
//   const BlockTeamMember(this.teamId, this.blockData);

//   @override
//   List<Object?> get props => [teamId, blockData];
// }

part of 'team_details_bloc.dart';

abstract class TeamDetailsEvent extends Equatable {
  const TeamDetailsEvent();

  @override
  List<Object?> get props => [];
}

class FetchTeamDetails extends TeamDetailsEvent {
  final String teamId;
  const FetchTeamDetails(this.teamId);

  @override
  List<Object?> get props => [teamId];
}

class AddMemberToTeam extends TeamDetailsEvent {
  final String teamId;
  final Map<String, dynamic> memberData;
  const AddMemberToTeam(this.teamId, this.memberData);

  @override
  List<Object?> get props => [teamId, memberData];
}

class RemoveMemberFromTeam extends TeamDetailsEvent {
  final String teamId;
  final TeamMember member; // ✅ Updated type
  const RemoveMemberFromTeam(this.teamId, this.member);

  @override
  List<Object?> get props => [teamId, member];
}

class BlockTeamMember extends TeamDetailsEvent {
  final String teamId;
  final TeamMember member; // ✅ Updated type
  const BlockTeamMember(this.teamId, this.member);

  @override
  List<Object?> get props => [teamId, member];
}
