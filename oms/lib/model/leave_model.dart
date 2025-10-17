class LeaveModel {
  final String id;
  final String userId;
  final String userName;
  final String role;
  final String? profileImage;
  final String? reason;
  final String? leaveType;
  final String status;
  final String? startDate;
  final String? endDate;
  final String? documentPath;
  final String? createdAt;

  LeaveModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.role,
    this.profileImage,
    this.reason,
    this.leaveType,
    required this.status,
    this.startDate,
    this.endDate,
    this.documentPath,
    this.createdAt,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name'] ?? 'Unknown',
      role: json['role'] ?? 'N/A',
      profileImage: json['profilepic'],
      reason: json['reason'],
      leaveType: json['leave_type'],
      status: json['status'] ?? 'pending',
      startDate: json['start_date'],
      endDate: json['end_date'],
      documentPath: json['document_path'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'role': role,
      'profileImage': profileImage,
      'reason': reason,
      'leave_type': leaveType,
      'status': status,
      'start_date': startDate,
      'end_date': endDate,
      'document_path': documentPath,
      'created_at': createdAt,
    };
  }
}