// import 'package:equatable/equatable.dart';

// abstract class TeamCreationEvent extends Equatable {
//   const TeamCreationEvent();

//   @override
//   List<Object?> get props => [];
// }

// /// Triggered when user adds members before submission
// class TeamMembersUpdated extends TeamCreationEvent {
//   final List<String> members;
//   const TeamMembersUpdated(this.members);

//   @override
//   List<Object?> get props => [members];
// }

// /// Triggered when user submits the form to create team
// class SubmitTeamCreation extends TeamCreationEvent {
//   final String name;
//   final String description;
//   final String createdBy;
//   final String? teamLeaderId;

//   const SubmitTeamCreation({
//     required this.name,
//     required this.description,
//     required this.createdBy,
//     this.teamLeaderId,
//   });

//   @override
//   List<Object?> get props => [name, description, createdBy, teamLeaderId];
// }

part of 'team_creation_bloc.dart';

abstract class TeamCreationEvent extends Equatable {
  const TeamCreationEvent();

  @override
  List<Object?> get props => [];
}

class LoadTeamEmployeesEvent extends TeamCreationEvent {}

class UpdateTitleEvent extends TeamCreationEvent {
  final String title;
  const UpdateTitleEvent(this.title);
}

class UpdateDescriptionEvent extends TeamCreationEvent {
  final String description;
  const UpdateDescriptionEvent(this.description);
}

class UpdateEmployeeEvent extends TeamCreationEvent {
  final Employee employee;
  const UpdateEmployeeEvent(this.employee);
}

class SubmitTeamEvent extends TeamCreationEvent {}

/// Triggered when user submits the form to create team
class SubmitTeamCreation extends TeamCreationEvent {
  final String name;
  final String description;
  final String createdBy;
  final String? teamLeaderId;

  const SubmitTeamCreation({
    required this.name,
    required this.description,
    required this.createdBy,
    this.teamLeaderId,
  });

  @override
  List<Object?> get props => [name, description, createdBy, teamLeaderId];
}
