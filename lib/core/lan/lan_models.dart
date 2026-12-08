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
  });

  final String deviceId;
  final String alias;
  final String token;

  // pending until the main till approves it; removed devices keep their row.
  final String status;
  final String? address;
  final DateTime? lastSeen;

  bool get isApproved => status == 'approved';
  bool get isOnline =>
      lastSeen != null && DateTime.now().difference(lastSeen!).inSeconds < 45;

  LanDevice copyWith({String? status, String? address, DateTime? lastSeen}) =>
      LanDevice(
        deviceId: deviceId,
        alias: alias,
        token: token,
        status: status ?? this.status,
        address: address ?? this.address,
        lastSeen: lastSeen ?? this.lastSeen,
      );

  factory LanDevice.fromJson(Map<String, dynamic> json) => LanDevice(
        deviceId: asString(json['device_id']) ?? '',
        alias: asString(json['alias']) ?? '',
        token: asString(json['token']) ?? '',
        status: asString(json['status']) ?? 'pending',
        address: asString(json['address']),
        lastSeen: DateTime.tryParse('${json['last_seen']}'),
      );

  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'alias': alias,
        'token': token,
        'status': status,
        'address': address,
        'last_seen': lastSeen?.toIso8601String(),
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

class FoundHub {
  const FoundHub({required this.name, required this.address});

  final String name;
  final String address;
}

// SUMMARY
// Local network models: this till's role (main, branch till or standalone) with the main till
// it joined, the devices the main till knows with their approval and last contact, the branch's
// activated tills as TableTrack lists them, and a main till found on the network.
