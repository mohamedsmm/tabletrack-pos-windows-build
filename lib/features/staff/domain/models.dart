import '../../../core/json.dart';

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    this.email,
    this.branchId,
    this.role,
    this.roleId,
    this.phone,
    this.hasPin = false,
    this.permissions = const [],
  });

  final int id;
  final String name;
  final String? email;
  final int? branchId;
  final String? role;
  final int? roleId;
  final String? phone;
  final bool hasPin;
  final List<String> permissions;

  String get initial => name.isEmpty ? '؟' : name.substring(0, 1);

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    final roles = asMapList(json['roles']);
    return StaffMember(
        id: asInt(pick(json, ['id', 'user_id'])) ?? 0,
        name: asString(pick(json, ['name'])) ?? '',
        email: asString(pick(json, ['email'])),
        branchId: asInt(pick(json, ['branch_id'])),
        role: roles.isEmpty
            ? asString(pick(json, ['role', 'job', 'designation']))
            : asString(pick(roles.first, ['display_name', 'name'])),
        roleId: roles.isEmpty ? null : asInt(roles.first['id']),
        phone: asString(json['phone_number']),
        hasPin: asBool(pick(json, ['has_pos_pin', 'has_pin', 'pin_set'])),
        permissions:
            (json['permissions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
  }
}

class StaffRole {
  const StaffRole({required this.id, required this.name, this.usersCount = 0, this.permissions = const []});

  final int id;
  final String name;
  final int usersCount;
  final List<String> permissions;

  factory StaffRole.fromJson(Map<String, dynamic> json) => StaffRole(
        id: asInt(json['id']) ?? 0,
        name: asString(pick(json, ['display_name', 'name'])) ?? '',
        usersCount: asInt(json['users_count']) ?? 0,
        permissions: [
          for (final permission in asMapList(json['permissions']))
            if (asString(permission['name']) != null) asString(permission['name'])!,
        ],
      );
}

// SUMMARY
// Staff models from the server: a staff member with their role, phone and
// whether a POS PIN is set, and a role with its member count and permissions.
