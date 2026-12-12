import '../json.dart';

class DeviceProfile {
  const DeviceProfile({this.code, this.lastNumber = 0, this.offlineFirst = false});

  final String? code;
  final int lastNumber;
  final bool offlineFirst;

  // Without a code from the server the till has no numbers of its own, so it keeps the old path.
  bool get savesLocallyFirst => offlineFirst && code != null;

  String number(int counter) => '$code-${counter.toString().padLeft(4, '0')}';

  factory DeviceProfile.fromJson(Map<String, dynamic> json) => DeviceProfile(
        code: asString(json['device_code']),
        lastNumber: asInt(json['last_number']) ?? 0,
        offlineFirst: asBool(json['offline_first']),
      );

  Map<String, dynamic> toJson() => {
        'device_code': code,
        'last_number': lastNumber,
        'offline_first': offlineFirst,
      };
}

// SUMMARY
// What this till knows about saving orders on itself first: its short code from the server
// (K1), the last number the server saw from it, and the branch switch. Formats K1-0042.
