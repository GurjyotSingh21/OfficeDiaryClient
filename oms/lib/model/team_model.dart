import 'package:equatable/equatable.dart';

enum MemberRole {
  admin,
  ceo,
  generalManager,
  productManager,
  hr,
  teamLeader,
  developer,
  uiuxDesigner,
  intern,
  manager,
}

enum MemberStatus { active, blocked }

class TeamMember extends Equatable {
  final String id;
  final String teamId;
  final String userId;
  final String name;
  final String profilePic;
  final DateTime addedAt;
  final MemberRole role;
  final MemberStatus status;

  const TeamMember({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.name,
    required this.profilePic,
    required this.addedAt,
    required this.role,
    required this.status,
  });

  TeamMember copyWith({
    String? id,
    String? teamId,
    String? userId,
    String? name,
    String? profilePic,
    DateTime? addedAt,
    MemberRole? role,
    MemberStatus? status,
  }) {
    return TeamMember(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      profilePic: profilePic ?? this.profilePic,
      addedAt: addedAt ?? this.addedAt,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id']?.toString() ?? '',
      teamId: json['team_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      name: json['user_name'] ?? '',
      profilePic: json['profile_pic'] ?? '',
      addedAt:
          DateTime.tryParse(json['added_at'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      role: _roleFromString(json['role']),
      status: _statusFromString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'team_id': teamId,
      'user_id': userId,
      'user_name': name,
      'profile_pic': profilePic,
      'added_at': addedAt.toIso8601String(),
      'role': role.name,
      'status': status.name,
    };
  }

  static MemberRole _roleFromString(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return MemberRole.admin;
      case 'ceo':
        return MemberRole.ceo;
      case 'general manager':
        return MemberRole.generalManager;
      case 'product manager':
        return MemberRole.productManager;
      case 'hr':
        return MemberRole.hr;
      case 'team leader':
        return MemberRole.teamLeader;
      case 'developer':
        return MemberRole.developer;
      case 'uiux designer':
        return MemberRole.uiuxDesigner;
      case 'manager':
        return MemberRole.manager;
      default:
        return MemberRole.intern;
    }
  }

  static MemberStatus _statusFromString(String? status) {
    return status?.toLowerCase() == 'blocked'
        ? MemberStatus.blocked
        : MemberStatus.active;
  }

  @override
  List<Object?> get props => [
    id,
    teamId,
    userId,
    name,
    profilePic,
    addedAt,
    role,
    status,
  ];
}

class TeamModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String createdBy;
  final String leader;
  final String memberCount;
  final bool isActive;
  final DateTime createdAt;
  final List<TeamMember> members;

  const TeamModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.leader,
    required this.memberCount,
    required this.isActive,
    required this.createdAt,
    required this.members,
  });

  factory TeamModel.empty() {
    return TeamModel(
      id: '',
      name: '',
      description: '',
      createdBy: '',
      leader: '',
      memberCount: '',
      isActive: false,
      createdAt: DateTime.now(),
      members: const [],
    );
  }

  TeamModel copyWith({
    String? id,
    String? name,
    String? description,
    String? createdBy,
    String? leader,
    String? memberCount,
    bool? isActive,
    DateTime? createdAt,
    List<TeamMember>? members,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      leader: leader ?? this.leader,
      memberCount: memberCount ?? this.memberCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      members: members ?? this.members,
    );
  }

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    return TeamModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      createdBy: json['created_by_name'] ?? '',
      leader: json['team_leader_name'] ?? '',
      memberCount: json['member_count'] ?? '',
      isActive: json['isActive'] == true,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      members: (json['members'] as List<dynamic>? ?? [])
          .map((m) => TeamMember.fromJson(m))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_by': createdBy,
      'leader': leader,
      'memberCount': memberCount,
      'isActive': isActive,
      'created_at': createdAt.toIso8601String(),
      'members': members.map((m) => m.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    createdBy,
    leader,
    memberCount,
    isActive,
    createdAt,
    members,
  ];
}
