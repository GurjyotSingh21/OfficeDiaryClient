class TeamListModel {
  final int teamId;
  final String teamName;

  TeamListModel({required this.teamId, required this.teamName});

  factory TeamListModel.fromJson(Map<String, dynamic> json) {
    return TeamListModel(teamId: json['team_id'], teamName: json['team_name']);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamListModel &&
          runtimeType == other.runtimeType &&
          teamId == other.teamId &&
          teamName == other.teamName;

  @override
  int get hashCode => teamId.hashCode ^ teamName.hashCode;
}
