import 'package:equatable/equatable.dart';

class AuditLogModel extends Equatable {
  const AuditLogModel({
    required this.id,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.summary,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String entityType;
  final String entityId;
  final String summary;
  final String userId;
  final String userName;
  final String userRole;
  final DateTime createdAt;

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'] as String? ?? '',
      action: json['action'] as String? ?? '',
      entityType: json['entity_type'] as String? ?? '',
      entityId: json['entity_id'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      userName: json['user_name'] as String? ?? '',
      userRole: json['user_role'] as String? ?? 'staff',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
      'summary': summary,
      'user_id': userId,
      'user_name': userName,
      'user_role': userRole,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        action,
        entityType,
        entityId,
        summary,
        userId,
        createdAt,
      ];
}
