import '../json.dart';

const hubHttpPort = 8787;
const hubDiscoveryPort = 8788;
const hubDiscoveryQuestion = 'TABLETRACK_POS_HUB?';

// Set by the main till when it answers for TableTrack while TableTrack cannot be reached.
const hubOfflineHeader = 'x-hub-offline';

enum LanRole { none, hub, client }

class LanConfig {
  const LanConfig({
    this.role = LanRole.none,
    this.hubAddress,
    this.hubName,
    this.token,
  });

  final LanRole role;
  final String? hubAddress;
  final String? hubName;

  // The key the hub gave this till when it joined.
  final String? token;

  factory LanConfig.fromJson(Map<String, dynamic> json) => LanConfig(
        role: LanRole.values.firstWhere(
          (role) => role.name == json['role'],
          orElse: () => LanRole.none,
        ),
        hubAddress: asString(json['hub_address']),
        hubName: asString(json['hub_name']),
        token: asString(json['token']),
      );

  Map<String, dynamic> toJson() => {
        'role': role.name,
        'hub_address': hubAddress,
        'hub_name': hubName,
        'token': token,
      };
}

class LanDevice {
  const LanDevice({
    required this.deviceId,
    required this.alias,
    required this.token,
    required this.status,
    this.address,
    this.lastSeen,
    this.kind = 'till',
    this.callPhoneId,
    this.callKey,
  });

  final String deviceId;
  final String alias;
  final String token;

  // 'phone' for the restaurant mobile that reports incoming calls; it is not a till of the plan.
  final String kind;

  // pending until the main till approves it; removed devices keep their row.
  final String status;
  final String? address;
  final DateTime? lastSeen;

  // The server key a phone uses to report calls over mobile data, issued when it is approved.
  final int? callPhoneId;
  final String? callKey;

  bool get isApproved => status == 'approved';
  bool get isPhone => kind == 'phone';
  bool get isOnline =>
      lastSeen != null && DateTime.now().difference(lastSeen!).inSeconds < 45;

  LanDevice copyWith({
    String? status,
    String? address,
    DateTime? lastSeen,
    ({int id, String key})? callAccess,
    bool clearCallAccess = false,
  }) =>
      LanDevice(
        deviceId: deviceId,
        alias: alias,
        token: token,
        status: status ?? this.status,
        address: address ?? this.address,
        lastSeen: lastSeen ?? this.lastSeen,
        kind: kind,
        callPhoneId: clearCallAccess ? null : (callAccess?.id ?? callPhoneId),
        callKey: clearCallAccess ? null : (callAccess?.key ?? callKey),
      );

  factory LanDevice.fromJson(Map<String, dynamic> json) => LanDevice(
        deviceId: asString(json['device_id']) ?? '',
        alias: asString(json['alias']) ?? '',
        token: asString(json['token']) ?? '',
        status: asString(json['status']) ?? 'pending',
        address: asString(json['address']),
        lastSeen: DateTime.tryParse('${json['last_seen']}'),
        kind: asString(json['kind']) ?? 'till',
        callPhoneId: asInt(json['call_phone_id']),
        callKey: asString(json['call_key']),
      );

  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'alias': alias,
        'token': token,
        'status': status,
        'address': address,
        'last_seen': lastSeen?.toIso8601String(),
        'kind': kind,
        'call_phone_id': callPhoneId,
        'call_key': callKey,
      };
}

class BranchMachine {
  const BranchMachine({required this.deviceId, required this.alias, this.lastSeen});

  final String deviceId;
  final String alias;
  final DateTime? lastSeen;

  factory BranchMachine.fromJson(Map<String, dynamic> json) => BranchMachine(
        deviceId: asString(json['device_id']) ?? '',
        alias: asString(json['alias']) ?? '',
        lastSeen: DateTime.tryParse('${json['last_seen_at']}')?.toLocal(),
      );
}

class IncomingCall {
  const IncomingCall({
    required this.id,
    required this.number,
    required this.from,
    required this.at,
    this.callId,
    this.serverId,
    this.handledBy,
  });

  final int id;
  final String number;
  final String from;
  final DateTime at;

  // The phone's own id for the call, the same on Wi-Fi and over data, so a till shows it once.
  final String? callId;
  final int? serverId;
  final String? handledBy;

  String get key => callId ?? 'lan:$id';

  IncomingCall copyWith({int? serverId, String? handledBy}) => IncomingCall(
        id: id,
        number: number,
        from: from,
        at: at,
        callId: callId,
        serverId: serverId ?? this.serverId,
        handledBy: handledBy ?? this.handledBy,
      );

  factory IncomingCall.fromJson(Map<String, dynamic> json) => IncomingCall(
        id: asInt(json['id']) ?? 0,
        number: asString(json['number']) ?? '',
        from: asString(json['from']) ?? '',
        at: DateTime.tryParse('${json['at']}')?.toLocal() ?? DateTime.now(),
        callId: asString(json['call_id']),
      );

  factory IncomingCall.fromServer(Map<String, dynamic> json) => IncomingCall(
        id: asInt(json['id']) ?? 0,
        number: localPhone(asString(json['number']) ?? ''),
        from: '',
        at: DateTime.tryParse('${json['started_at']}')?.toLocal() ?? DateTime.now(),
        callId: asString(json['call_id']),
        serverId: asInt(json['id']),
        handledBy: asString(asMap(json['handled_by'])['name']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'from': from,
        'at': at.toUtc().toIso8601String(),
        'call_id': callId,
      };
}

// Egyptian numbers as customers are saved: +20 1001234567 and 0020… become 01001234567.
String localPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+20')) return '0${digits.substring(3)}';
  if (digits.startsWith('0020')) return '0${digits.substring(4)}';
  return digits;
}

class FoundHub {
  const FoundHub({required this.name, required this.address});

  final String name;
  final String address;
}

// SUMMARY
// Local network models: this till's role (main, branch till or standalone) with the main till
// it joined, the tills and phones the main till knows with their approval and last contact, the branch's
// activated tills as TableTrack lists them, an incoming call the restaurant mobile reported,
// and a main till found on the network.
