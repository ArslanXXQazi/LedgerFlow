import 'package:equatable/equatable.dart';

enum UserRole {
  owner('owner'),
  staff('staff');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String? raw) {
    return raw?.toLowerCase() == 'owner' ? UserRole.owner : UserRole.staff;
  }
}

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.role = UserRole.owner,
    this.isActive = true,
    this.phone = '',
    this.password = '',
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final bool isActive;
  final String phone;
  final String password;
  final DateTime? createdAt;

  bool get isOwner => role == UserRole.owner;
  bool get isStaff => role == UserRole.staff;

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    UserRole? role,
    bool? isActive,
    String? phone,
    String? password,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Safe public copy without password for UI/state exposure.
  UserModel sanitized() => copyWith(password: '');

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      isActive: json['is_active'] as bool? ?? true,
      phone: json['phone'] as String? ?? '',
      password: json['password'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'role': role.value,
      'is_active': isActive,
      'phone': phone,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  @override
  List<Object?> get props =>
      [id, fullName, email, role, isActive, phone, createdAt];
}
