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

  bool get isRunning => state == TableState.running;
  bool get isLocked => state == TableState.lockedByOther || state == TableState.lockedByMe;

  factory PosTable.fromJson(Map<String, dynamic> json) {
    final running = asBool(pick(json, ['is_running', 'running']));
    final lockedByOther = asBool(pick(json, ['is_locked_by_other_user']));
    final lockedByMe = asBool(pick(json, ['is_locked_by_current_user']));
    final state = running
        ? TableState.running
        : lockedByOther
            ? TableState.lockedByOther
            : lockedByMe
                ? TableState.lockedByMe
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
      runningMinutes: lockedAt == null ? 0 : DateTime.now().difference(lockedAt).inMinutes,
      waiterName: asString(pick(json, ['waiter_name'])),
      hasKot: asBool(pick(json, ['has_kot'])),
    );
  }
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
        name: asString(pick(json, ['name', 'customer_name'])) ?? 'بدون اسم',
        tableCode: asString(pick(json, ['table_code', 'table_name'])) ?? '',
        partySize: asInt(pick(json, ['party_size', 'pax'])) ?? 0,
        time: (asString(pick(json, ['reservation_date_time', 'time'])) ?? '').split(' ').last,
        status: asString(pick(json, ['reservation_status', 'status'])) ?? 'pending',
      );
}
