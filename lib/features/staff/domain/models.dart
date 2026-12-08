import '../../../core/json.dart';

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    this.email,
    this.branchId,
    this.role,
    this.hasPin = false,
    this.permissions = const [],
  });

  final int id;
  final String name;
  final String? email;
  final int? branchId;
  final String? role;
  final bool hasPin;
  final List<String> permissions;

  String get initial => name.isEmpty ? '؟' : name.substring(0, 1);

  factory StaffMember.fromJson(Map<String, dynamic> json) => StaffMember(
        id: asInt(pick(json, ['id', 'user_id'])) ?? 0,
        name: asString(pick(json, ['name'])) ?? '',
        email: asString(pick(json, ['email'])),
        branchId: asInt(pick(json, ['branch_id'])),
        role: asString(pick(json, ['role', 'job', 'designation'])),
        hasPin: asBool(pick(json, ['has_pin', 'pin_set'])),
        permissions:
            (json['permissions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}
