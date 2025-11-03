class ProjectModel {
  final String id;
  final String name;
  final String description;
  final String createdBy;
  final DateTime createdAt;
  final String? assignedTeam;
  final DateTime? deadline;

  ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.createdAt,
    this.assignedTeam,
    this.deadline,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    createdBy: json['created_by'],
    createdAt: DateTime.parse(json['created_at']),
    assignedTeam: json['assigned_team'],
    deadline: json['deadline'] != null
        ? DateTime.parse(json['deadline'])
        : null,
  );
}
