import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../api/api_client.dart';
import '../db/database.dart';
import '../json.dart';
import '../session/session.dart';

class BranchMirror {
  BranchMirror(this._db, this._api);

  final PosDatabase _db;
  final ApiClient _api;
  Future<void>? _running;

  static const _scopeKey = 'mirror.scope';
  static const _seqKey = 'mirror.seq';
  static const _schemaKey = 'mirror.schema';
  static const _pageSize = 1000;

  // Table and column names come from the server and go into SQL, so anything else is refused.
  static final _name = RegExp(r'^[a-z][a-z0-9_]*$');

  static String _scopeOf(Session session) => '${session.restaurantId}:${session.branchId}';

  Future<bool> ready(Session session) async => await _db.readKv(_scopeKey) == _scopeOf(session);

  // With saving on the device switched off the copy stops being refreshed, so screens stop trusting it.
  Future<void> forget() async {
    if (await _db.readKv(_scopeKey) != '') await _db.writeKv(_scopeKey, '');
  }

  // Runs once at a time; a call made while one runs waits for it.
  Future<void> refresh(Session session) => _running ??= _refresh(session).whenComplete(() => _running = null);

  Future<List<Map<String, Object?>>> rows(String sql, [List<Object?> args = const []]) async {
    final result = await _db.customSelect(sql, variables: [for (final arg in args) Variable(arg)]).get();
    return [for (final row in result) row.data];
  }

  Stream<void> watch(Set<String> tables) => _db.tableUpdates(
        TableUpdateQuery.allOf([for (final table in tables) TableUpdateQuery.onTableName(table)]),
      );

  Future<void> _refresh(Session session) async {
    final scope = _scopeOf(session);
    if (await ready(session)) {
      await _pull(scope);
    } else {
      await _copyAll(scope);
    }
  }

  Future<void> _copyAll(String scope) async {
    final head = asMap(await _api.get('/pos/sync/snapshot'));
    // Without the change log the copy could never be kept current, so none is kept.
    if (head['change_log'] != true) {
      await _db.writeKv(_scopeKey, '');
      return;
    }

    await _db.writeKv(_scopeKey, '');
    final schema = _Schema.fromJson(head);
    for (final table in schema.tables.values) {
      await _db.customStatement('DROP TABLE IF EXISTS ${_q(table.name)}');
      await _db.customStatement(table.createSql());
      var after = 0;
      while (true) {
        final page = asMap(await _api.get('/pos/sync/snapshot/${table.name}', query: {'after': after, 'limit': _pageSize}));
        await _db.transaction(() async {
          for (final row in asMapList(page['rows'])) {
            await _upsert(table, row);
          }
        });
        final next = asInt(page['next']);
        if (next == null) break;
        after = next;
      }
    }

    await _db.writeKv(_schemaKey, jsonEncode(head));
    await _db.writeKv(_seqKey, '${asInt(head['seq']) ?? 0}');
    await _db.writeKv(_scopeKey, scope);
    _db.notifyUpdates({for (final name in schema.tables.keys) TableUpdate(name)});
  }

  Future<void> _pull(String scope) async {
    final schema = _Schema.fromJson(jsonDecode(await _db.readKv(_schemaKey) ?? '{}'));
    var seq = int.tryParse(await _db.readKv(_seqKey) ?? '') ?? 0;
    while (true) {
      final page = asMap(await _api.get('/pos/sync/pull', query: {'since': seq, 'limit': 500}));
      if (page['reset'] == true) return _copyAll(scope);

      final touched = <String>{};
      await _db.transaction(() async {
        for (final change in asMapList(page['changes'])) {
          await _apply(schema, change, touched);
        }
        seq = asInt(page['next_seq']) ?? seq;
        await _db.writeKv(_seqKey, '$seq');
      });
      _db.notifyUpdates({for (final name in touched) TableUpdate(name)});
      if (page['has_more'] != true) return;
    }
  }

  Future<void> _apply(_Schema schema, Map<String, dynamic> change, Set<String> touched) async {
    final table = schema.tables[change['table']];
    final id = asInt(change['id']);
    // A table added on the server after this copy arrives with the next full copy.
    if (table == null || id == null) return;

    if (change['action'] == 'delete') {
      await _delete(schema, table, id, touched);
      return;
    }

    await _upsert(table, asMap(change['row']));
    touched.add(table.name);
    for (final entry in asMap(change['links']).entries) {
      final link = schema.tables[entry.key];
      if (link == null || link.owner == null) continue;
      await _db.customStatement('DELETE FROM ${_q(link.name)} WHERE ${_q(link.owner!)} = ?', [id]);
      for (final row in asMapList(entry.value)) {
        await _upsert(link, row);
      }
      touched.add(link.name);
    }
  }

  // Repeats the server's own cascades, which never reach the change log on their own.
  Future<void> _delete(_Schema schema, _Table table, int id, Set<String> touched) async {
    for (final key in schema.foreignKeys.where((key) => key.parent == table.name)) {
      final child = schema.tables[key.table];
      if (child == null) continue;
      if (key.cascade && child.key == 'id') {
        for (final row in await rows('SELECT "id" FROM ${_q(child.name)} WHERE ${_q(key.column)} = ?', [id])) {
          await _delete(schema, child, row['id']! as int, touched);
        }
      } else if (key.cascade) {
        await _db.customStatement('DELETE FROM ${_q(child.name)} WHERE ${_q(key.column)} = ?', [id]);
      } else {
        await _db.customStatement('UPDATE ${_q(child.name)} SET ${_q(key.column)} = NULL WHERE ${_q(key.column)} = ?', [id]);
      }
      touched.add(child.name);
    }
    if (table.key == 'id') {
      await _db.customStatement('DELETE FROM ${_q(table.name)} WHERE "id" = ?', [id]);
    }
    touched.add(table.name);
  }

  Future<void> _upsert(_Table table, Map<String, dynamic> row) async {
    final columns = [
      for (final name in row.keys)
        if (_name.hasMatch(name)) name,
    ];
    if (!table.columns.containsAll(columns)) {
      // A column the server added after this copy was made; an earlier run may have added it already.
      table.columns.addAll([for (final row in await rows('PRAGMA table_info(${_q(table.name)})')) '${row['name']}']);
      for (final name in columns) {
        if (table.columns.add(name)) {
          await _db.customStatement('ALTER TABLE ${_q(table.name)} ADD COLUMN ${_q(name)} TEXT');
        }
      }
    }
    await _db.customStatement(
      'INSERT OR REPLACE INTO ${_q(table.name)} (${columns.map(_q).join(', ')}) VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final name in columns) _value(row[name])],
    );
  }

  static Object? _value(Object? value) => switch (value) {
        bool flag => flag ? 1 : 0,
        Map() || List() => jsonEncode(value),
        _ => value,
      };

  static String _q(String name) {
    if (!_name.hasMatch(name)) throw ArgumentError('bad name: $name');
    return '"$name"';
  }
}

class _Schema {
  _Schema(this.tables, this.foreignKeys);

  final Map<String, _Table> tables;
  final List<_ForeignKey> foreignKeys;

  factory _Schema.fromJson(Object? json) {
    final map = asMap(json);
    return _Schema(
      {
        for (final entry in asMap(map['tables']).entries)
          if (BranchMirror._name.hasMatch(entry.key)) entry.key: _Table.fromJson(entry.key, asMap(entry.value)),
      },
      [for (final key in asMapList(map['foreign_keys'])) _ForeignKey.fromJson(key)],
    );
  }
}

class _Table {
  _Table(this.name, this.key, this.owner, this.types);

  final String name;
  final Object? key;
  final String? owner;
  final Map<String, String> types;
  late final Set<String> columns = types.keys.toSet();

  factory _Table.fromJson(String name, Map<String, dynamic> json) => _Table(
        name,
        json['key'],
        asString(json['owner']),
        {
          for (final column in asMapList(json['columns']))
            if (BranchMirror._name.hasMatch('${column['name']}')) '${column['name']}': '${column['type']}',
        },
      );

  String createSql() {
    final columns = [
      for (final entry in types.entries)
        '${BranchMirror._q(entry.key)} ${switch (entry.value) {
          'integer' => 'INTEGER',
          'real' => 'REAL',
          _ => 'TEXT',
        }}',
    ];
    final keyColumns = key is List ? [for (final name in key as List) '$name'] : ['$key'];
    return 'CREATE TABLE ${BranchMirror._q(name)} (${columns.join(', ')}, PRIMARY KEY (${keyColumns.map(BranchMirror._q).join(', ')}))';
  }
}

class _ForeignKey {
  _ForeignKey(this.table, this.column, this.parent, this.cascade);

  final String table;
  final String column;
  final String parent;
  final bool cascade;

  factory _ForeignKey.fromJson(Map<String, dynamic> json) =>
      _ForeignKey('${json['table']}', '${json['column']}', '${json['parent']}', json['on_delete'] == 'cascade');
}

// SUMMARY
// The till's copy of its branch: every table the server shares, in the server's own names and columns.
// Copies it whole the first time (or after a branch change or a gap in the log), then applies each
// change since, repeating the server's delete cascades, and lets screens read and watch it.
