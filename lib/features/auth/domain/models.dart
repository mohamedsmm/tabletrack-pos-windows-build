import '../../../core/json.dart';

/// A staff member shown on the lock screen. The server only lists people who
/// already set a PIN.
class PinUser {
  const PinUser({required this.id, required this.name, this.branchId, this.role});

  final int id;
  final String name;
  final int? branchId;
  final String? role;

  String get initial => name.isEmpty ? '؟' : name.substring(0, 1);

  factory PinUser.fromJson(Map<String, dynamic> json) => PinUser(
        id: asInt(pick(json, ['id', 'user_id'])) ?? 0,
        name: asString(pick(json, ['name'])) ?? '',
        branchId: asInt(pick(json, ['branch_id'])),
        role: asString(pick(json, ['role', 'job', 'type'])),
      );
}

class SignedInUser {
  const SignedInUser({
    required this.id,
    required this.name,
    required this.token,
    this.email,
    this.restaurantId,
    this.branchId,
    this.roles = const [],
    this.permissions = const [],
  });

  final int id;
  final String name;
  final String token;
  final String? email;
  final int? restaurantId;
  final int? branchId;
  final List<String> roles;
  final List<String> permissions;

  factory SignedInUser.fromResponse(Map<String, dynamic> json) {
    final user = json['user'] is Map ? asMap(json['user']) : json;
    return SignedInUser(
      id: asInt(pick(user, ['id'])) ?? 0,
      name: asString(pick(user, ['name'])) ?? '',
      token: asString(pick(json, ['access_token', 'token'])) ?? '',
      email: asString(pick(user, ['email'])),
      restaurantId: asInt(pick(user, ['restaurant_id'])),
      branchId: asInt(pick(user, ['branch_id'])),
      roles: (user['roles'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      permissions:
          (user['permissions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}
