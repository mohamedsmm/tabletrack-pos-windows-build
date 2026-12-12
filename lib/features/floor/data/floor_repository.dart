import '../../../core/api/api_client.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/session/session.dart';
import '../../../core/sync/branch_mirror.dart';
import '../domain/models.dart';

class FloorRepository {
  FloorRepository(this._api, [this._cache]);

  final ApiClient _api;
  final KvCache? _cache;

  // Same rules as the server's table list: a table is running while an unpaid, uncancelled order sits
  // on it, and this till's orders that have not gone up yet hold their table too.
  static const _localTablesSql = '''
    SELECT t."id", t."table_code", t."available_status", t."area_id", a."area_name", t."seating_capacity",
           s."locked_by_user_id", lu."name" AS locked_by_user_name, s."locked_at",
           o."date_time" AS running_since, w."name" AS waiter_name,
           (o."id" IS NOT NULL OR EXISTS (
              SELECT 1 FROM offline_orders q
               WHERE q.status <> 'synced' AND json_extract(q.payload, '\$.table_id') = t."id")) AS is_running
      FROM "tables" t
      LEFT JOIN "areas" a ON a."id" = t."area_id"
      LEFT JOIN "table_sessions" s ON s."id" = (SELECT MAX("id") FROM "table_sessions" WHERE "table_id" = t."id")
      LEFT JOIN "users" lu ON lu."id" = s."locked_by_user_id"
      LEFT JOIN "orders" o ON o."id" = (
           SELECT MAX("id") FROM "orders" WHERE "table_id" = t."id" AND "status" NOT IN ('paid', 'canceled'))
      LEFT JOIN "users" w ON w."id" = o."waiter_id"
     WHERE t."branch_id" = ? AND t."status" = 'active'
     ORDER BY t."id"''';

  // Read from the till's copy of the branch, so the floor opens with no network at all.
  static Future<List<PosTable>> fromCopy(BranchMirror mirror, Session session) async {
    final rows = await mirror.rows(_localTablesSql, [session.branchId]);
    return [
      for (final row in rows)
        PosTable.fromJson(_asServerRow(row, session.userId)),
    ];
  }

  static Map<String, dynamic> _asServerRow(Map<String, Object?> row, int? userId) {
    final lockedBy = asInt(row['locked_by_user_id']);
    final locked = lockedBy != null && row['locked_at'] != null;
    // The server keeps its dates in UTC without saying so.
    final since = asString(row['running_since']);
    final started = since == null ? null : DateTime.tryParse('${since.replaceFirst(' ', 'T')}Z');
    final running = row['is_running'] == 1;
    return {
      ...row,
      'is_running': running,
      'available_status': running ? 'running' : (row['available_status'] == 'running' ? 'available' : row['available_status']),
      'is_locked_by_current_user': locked && lockedBy == userId,
      'is_locked_by_other_user': locked && lockedBy != userId,
      'running_minutes': started == null ? null : DateTime.now().toUtc().difference(started).inMinutes,
    };
  }

  /// With a cache, a till started offline still lists the tables it last saw.
  Future<List<PosTable>> tables() async {
    Future<dynamic> load() => _api.get(
      '/pos/tables',
      query: {'include_running': 1},
      withMachine: true,
    );
    final data = await (_cache?.fetch('tables', load) ?? load());
    final map = asMap(data);
    final rows = map['tables'] ?? map['data'] ?? data;
    return asMapList(rows).map(PosTable.fromJson).toList();
  }

  Future<List<Area>> areas() async {
    final data = await _api.get('/areas');
    return asMapList(data).map(Area.fromJson).toList();
  }

  Future<List<Reservation>> todayReservations() async {
    final data = await _api.get('/pos/reservations/today');
    return asMapList(data).map(Reservation.fromJson).toList();
  }

  Future<void> unlock(int tableId) =>
      _api.post('/pos/tables/$tableId/unlock', withMachine: true);
}

// SUMMARY
// Reads the branch's tables, areas and today's reservations from the server, or the tables from the
// till's own copy of the branch with the same running and lock rules the server applies.
