class TaskLogModel {
  final String id;
  final String title;
  final String assignedByName;
  final String assignedToName;
  final String dailyLog;
  final String status;

  TaskLogModel({
    required this.id,
    required this.title,
    required this.assignedByName,
    required this.assignedToName,
    required this.dailyLog,
    required this.status,
  });

  factory TaskLogModel.fromJson(Map<String, dynamic> json) {
    return TaskLogModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Untitled',
      assignedByName: json['assigned_by_name'] ?? 'N/A',
      assignedToName: json['assigned_to_name'] ?? 'N/A',
      dailyLog: json['daily_log'] ?? '',
      status: json['status'] ?? 'Unknown',
    );
  }
}
