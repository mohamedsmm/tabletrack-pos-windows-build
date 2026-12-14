import 'dart:convert';

import '../storage/secure_store.dart';

/// Everything the device knows about itself and who is signed in. Persisted in
/// encrypted storage so an activated device never asks for the code again.
class Session {
  Session({
    this.baseUrl,
    this.machineToken,
    this.machinePublicId,
    this.machineAlias,
    this.restaurantId,
    this.restaurantName,
    this.branchId,
    this.branchName,
    this.deviceId,
    this.userToken,
    this.userId,
    this.userName,
    this.userEmail,
    this.roles = const [],
    this.permissions = const [],
    this.timezone,
    this.currency,
    this.activatedAt,
    this.themeDark = false,
    this.language = 'ar',
    this.autoLockMinutes = 10,
    this.offlineTestMode = false,
    this.accentColor,
    this.calmMotion = false,
    this.largeText = false,
  });

  final String? baseUrl;
  final String? machineToken;
  final String? machinePublicId;
  final String? machineAlias;
  final int? restaurantId;
  final String? restaurantName;
  final int? branchId;
  final String? branchName;
  final String? deviceId;
  final String? userToken;
  final int? userId;
  final String? userName;
  final String? userEmail;
  final List<String> roles;
  final List<String> permissions;
  final String? timezone;
  final String? currency;
  final DateTime? activatedAt;
  final bool themeDark;
  final String language;
  final int autoLockMinutes;
  // Cuts the till off the internet on purpose: writes queue on the device and the main till, if any, still answers.
  final bool offlineTestMode;
  final int? accentColor;
  final bool calmMotion;
  final bool largeText;

  bool get isActivated => machineToken != null && machineToken!.isNotEmpty;
  bool get isSignedIn => userToken != null && userToken!.isNotEmpty;

  // The dashboard's own rule for who may work across the restaurant's branches.
  bool get isRestaurantAdmin => roles.contains('Admin_$restaurantId');

  /// An empty list used to mean "everything": `/platform/permissions` failing
  /// (it swallows its own error) handed a brand-new cashier the staff and the
  /// settings screens. Nothing is granted until the server's list is known.
  bool can(String permission) {
    if (permissions.isEmpty) return false;
    return permissions.any((p) => p.toLowerCase() == permission.toLowerCase());
  }

  Session copyWith({
    String? baseUrl,
    String? machineToken,
    String? machinePublicId,
    String? machineAlias,
    int? restaurantId,
    String? restaurantName,
    int? branchId,
    String? branchName,
    String? deviceId,
    String? userToken,
    int? userId,
    String? userName,
    String? userEmail,
    List<String>? roles,
    List<String>? permissions,
    String? timezone,
    String? currency,
    DateTime? activatedAt,
    bool? themeDark,
    String? language,
    int? autoLockMinutes,
    bool? offlineTestMode,
    int? accentColor,
    bool? calmMotion,
    bool? largeText,
    bool clearUser = false,
  }) {
    return Session(
      baseUrl: baseUrl ?? this.baseUrl,
      machineToken: machineToken ?? this.machineToken,
      machinePublicId: machinePublicId ?? this.machinePublicId,
      machineAlias: machineAlias ?? this.machineAlias,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      deviceId: deviceId ?? this.deviceId,
      userToken: clearUser ? null : (userToken ?? this.userToken),
      userId: clearUser ? null : (userId ?? this.userId),
      userName: clearUser ? null : (userName ?? this.userName),
      userEmail: clearUser ? null : (userEmail ?? this.userEmail),
      roles: clearUser ? const [] : (roles ?? this.roles),
      permissions: clearUser ? const [] : (permissions ?? this.permissions),
      timezone: timezone ?? this.timezone,
      currency: currency ?? this.currency,
      activatedAt: activatedAt ?? this.activatedAt,
      themeDark: themeDark ?? this.themeDark,
      language: language ?? this.language,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      offlineTestMode: offlineTestMode ?? this.offlineTestMode,
      accentColor: accentColor ?? this.accentColor,
      calmMotion: calmMotion ?? this.calmMotion,
      largeText: largeText ?? this.largeText,
    );
  }

  Map<String, dynamic> toJson() => {
        'baseUrl': baseUrl,
        'machineToken': machineToken,
        'machinePublicId': machinePublicId,
        'machineAlias': machineAlias,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'branchId': branchId,
        'branchName': branchName,
        'deviceId': deviceId,
        'userToken': userToken,
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'roles': roles,
        'permissions': permissions,
        'timezone': timezone,
        'currency': currency,
        'activatedAt': activatedAt?.toIso8601String(),
        'themeDark': themeDark,
        'language': language,
        'autoLockMinutes': autoLockMinutes,
        'offlineTestMode': offlineTestMode,
        'accentColor': accentColor,
        'calmMotion': calmMotion,
        'largeText': largeText,
      };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        baseUrl: json['baseUrl'] as String?,
        machineToken: json['machineToken'] as String?,
        machinePublicId: json['machinePublicId'] as String?,
        machineAlias: json['machineAlias'] as String?,
        restaurantId: (json['restaurantId'] as num?)?.toInt(),
        restaurantName: json['restaurantName'] as String?,
        branchId: (json['branchId'] as num?)?.toInt(),
        branchName: json['branchName'] as String?,
        deviceId: json['deviceId'] as String?,
        userToken: json['userToken'] as String?,
        userId: (json['userId'] as num?)?.toInt(),
        userName: json['userName'] as String?,
        userEmail: json['userEmail'] as String?,
        roles: (json['roles'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        permissions:
            (json['permissions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        timezone: json['timezone'] as String?,
        currency: json['currency'] as String?,
        activatedAt: DateTime.tryParse(json['activatedAt'] as String? ?? ''),
        themeDark: json['themeDark'] as bool? ?? false,
        language: json['language'] as String? ?? 'ar',
        autoLockMinutes: (json['autoLockMinutes'] as num?)?.toInt() ?? 10,
        offlineTestMode: json['offlineTestMode'] as bool? ?? false,
        accentColor: (json['accentColor'] as num?)?.toInt(),
        calmMotion: json['calmMotion'] as bool? ?? false,
        largeText: json['largeText'] as bool? ?? false,
      );
}

/// Reads and writes the session, and keeps the device id stable for the life of
/// the install (a changed device id makes the machine look new to the server).
class SessionStore {
  SessionStore(this._store);

  final SecureStore _store;

  static const _sessionKey = 'pos.session';
  static const _deviceKey = 'pos.device_id';

  Future<Session> load() async {
    final raw = await _store.read(_sessionKey);
    if (raw == null || raw.isEmpty) return Session();
    try {
      return Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Session();
    }
  }

  Future<void> save(Session session) =>
      _store.write(_sessionKey, jsonEncode(session.toJson()));

  Future<void> clear() => _store.delete(_sessionKey);

  Future<String?> readDeviceId() => _store.read(_deviceKey);

  Future<void> writeDeviceId(String id) => _store.write(_deviceKey, id);
}
