// lib/models/task_model.dart
class TaskModel {
  final int? id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String? dueDate;
  final String? completedAt;
  final int? assignedBy;
  final int? assignedTo;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.dueDate,
    this.completedAt,
    this.assignedBy,
    this.assignedTo,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] ?? json['taskId'],
      title: json['title'] ?? '',
      description: json['description'] ?? json['desc'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? 'N/A',
      dueDate: json['due_date'] ?? json['date'],
      completedAt: json['completed_at'],
      assignedBy: json['assigned_by'] is int
          ? json['assigned_by']
          : (int.tryParse('${json['assigned_by']}')),
      assignedTo: json['assigned_to'] is int
          ? json['assigned_to']
          : (int.tryParse('${json['assigned_to']}')),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'due_date': dueDate,
      'completed_at': completedAt,
      'assigned_by': assignedBy,
      'assigned_to': assignedTo,
    };
  }
}
