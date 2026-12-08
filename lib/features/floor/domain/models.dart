import '../../../core/json.dart';
import '../../../core/money.dart';

class Area {
  const Area({required this.id, required this.name});

  final int id;
  final String name;

  factory Area.fromJson(Map<String, dynamic> json) => Area(
        id: asInt(pick(json, ['id', 'area_id'])) ?? 0,
        name: localizedName(json, ['area_name', 'name']),
      );
}

enum TableState { available, running, lockedByOther, lockedByMe }

class PosTable {
  const PosTable({
    required this.id,
    required this.code,
    required this.areaName,
    this.areaId,
    this.seats = 0,
    this.state = TableState.available,
    this.lockedByName,
    this.lockedByUserId,
    this.orderNumber,
    this.runningTotal = Money.zero,
    this.pax = 0,
    this.runningMinutes = 0,
    this.waiterName,
    this.hasKot = false,
  });

  final int id;
  final String code;
  final String? areaName;
  final int? areaId;
  final int seats;
  final TableState state;
  final String? lockedByName;
  final int? lockedByUserId;
  final String? orderNumber;
  final Money runningTotal;
  final int pax;
  final int runningMinutes;
  final String? waiterName;
  final bool hasKot;

  /// What the floor shows on the circle: the table's number, not its code.
  /// The server sends a code such as "T2"; the design prints "2" and keeps the
  /// full code for the detail panel.
  String get label {
    final digits = RegExp(r'\d+').firstMatch(code)?.group(0);
    return digits ?? code;
  }

  bool get isRunning => state == TableState.running;

  // A table this user holds is theirs to order on; TableTrack only refuses other users.
  bool get isFree => state == TableState.available || state == TableState.lockedByMe;
  bool get isLocked => state == TableState.lockedByOther || state == TableState.lockedByMe;

  factory PosTable.fromJson(Map<String, dynamic> json) {
    final running = asBool(pick(json, ['is_running', 'running']));
    final lockedByOther = asBool(pick(json, ['is_locked_by_other_user']));
    final lockedByMe = asBool(pick(json, ['is_locked_by_current_user']));
    // The server's own word for the table. Anything other than "available"
    // means it cannot take a new order yet, even before an order is running on
    // it, so it is read alongside the running/locked flags.
    final availableStatus =
        asString(pick(json, ['available_status']))?.toLowerCase();
    final takenByStatus =
        availableStatus != null && availableStatus != 'available';
    final state = running
        ? TableState.running
        : lockedByOther
            ? TableState.lockedByOther
            : lockedByMe
                ? TableState.lockedByMe
                : takenByStatus
                    ? TableState.running
                    : TableState.available;
    final lockedAt = asDate(pick(json, ['locked_at', 'running_since']));
    return PosTable(
      id: asInt(pick(json, ['id', 'table_id'])) ?? 0,
      code: asString(pick(json, ['table_code', 'name', 'code'])) ?? '',
      areaName: asString(pick(json, ['area_name', 'area'])) ??
          (json['area'] is Map ? asString(pick(asMap(json['area']), ['name'])) : null),
      areaId: asInt(pick(json, ['area_id'])) ??
          (json['area'] is Map ? asInt(pick(asMap(json['area']), ['id'])) : null),
      seats: asInt(pick(json, ['seating_capacity', 'seats', 'capacity'])) ?? 0,
      state: state,
      lockedByName: asString(pick(json, ['locked_by_name', 'locked_by', 'waiter_name'])),
      lockedByUserId: asInt(pick(json, ['locked_by_user_id'])),
      orderNumber: asString(pick(json, ['order_number', 'running_order_number'])),
      runningTotal: asMoney(pick(json, ['running_total', 'order_total'])),
      pax: asInt(pick(json, ['pax', 'party_size'])) ?? 0,
      runningMinutes: asInt(pick(json, ['running_minutes'])) ??
          (lockedAt == null ? 0 : DateTime.now().difference(lockedAt).inMinutes),
      waiterName: asString(pick(json, ['waiter_name'])),
      hasKot: asBool(pick(json, ['has_kot'])),
    );
  }
}

String _clock(String raw) {
  final text = raw.trim();
  final match =
      RegExp(r'(\d{1,2}):(\d{2})\s*([AaPp][Mm])').firstMatch(text);
  if (match == null) return text;
  var hour = int.parse(match.group(1)!);
  final minute = match.group(2)!;
  final pm = match.group(3)!.toUpperCase() == 'PM';
  if (pm && hour != 12) hour += 12;
  if (!pm && hour == 12) hour = 0;
  return '${hour.toString().padLeft(2, '0')}:$minute';
}

class Reservation {
  const Reservation({
    required this.id,
    required this.name,
    required this.tableCode,
    required this.partySize,
    required this.time,
    required this.status,
  });

  final int id;
  final String name;
  final String tableCode;
  final int partySize;
  final String time;
  final String status;

  String get statusLabel => switch (status.toLowerCase()) {
        'confirmed' => 'مؤكد',
        'pending' => 'منتظر',
        'canceled' || 'cancelled' => 'ملغي',
        'arrived' => 'وصل',
        _ => status,
      };

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
        id: asInt(pick(json, ['id'])) ?? 0,
        name: asString(pick(json, ['customer_name', 'name'])) ?? '',
        tableCode: asString(pick(json, ['table_code', 'table_name'])) ?? '',
        partySize: asInt(pick(json, ['party_size', 'pax'])) ?? 0,
        time: _clock(asString(pick(json, ['reservation_date_time', 'time'])) ?? ''),
        status: asString(pick(json, ['reservation_status', 'status'])) ?? 'pending',
      );
}
