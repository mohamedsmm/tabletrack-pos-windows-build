// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $KvEntriesTable extends KvEntries
    with TableInfo<$KvEntriesTable, KvEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<KvEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KvEntriesTable createAlias(String alias) {
    return $KvEntriesTable(attachedDatabase, alias);
  }
}

class KvEntry extends DataClass implements Insertable<KvEntry> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const KvEntry({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  KvEntriesCompanion toCompanion(bool nullToAbsent) {
    return KvEntriesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory KvEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  KvEntry copyWith({String? key, String? value, DateTime? updatedAt}) =>
      KvEntry(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  KvEntry copyWithCompanion(KvEntriesCompanion data) {
    return KvEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvEntry(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KvEntry &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class KvEntriesCompanion extends UpdateCompanion<KvEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const KvEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvEntriesCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<KvEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return KvEntriesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KvEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMenusTable extends CachedMenus
    with TableInfo<$CachedMenusTable, CachedMenusData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMenusTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_menus';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMenusData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedMenusData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMenusData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CachedMenusTable createAlias(String alias) {
    return $CachedMenusTable(attachedDatabase, alias);
  }
}

class CachedMenusData extends DataClass implements Insertable<CachedMenusData> {
  final int id;
  final String name;
  final int sortOrder;
  const CachedMenusData({
    required this.id,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CachedMenusCompanion toCompanion(bool nullToAbsent) {
    return CachedMenusCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory CachedMenusData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMenusData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CachedMenusData copyWith({int? id, String? name, int? sortOrder}) =>
      CachedMenusData(
        id: id ?? this.id,
        name: name ?? this.name,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  CachedMenusData copyWithCompanion(CachedMenusCompanion data) {
    return CachedMenusData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMenusData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMenusData &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class CachedMenusCompanion extends UpdateCompanion<CachedMenusData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  const CachedMenusCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  CachedMenusCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CachedMenusData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  CachedMenusCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? sortOrder,
  }) {
    return CachedMenusCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMenusCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $CachedCategoriesTable extends CachedCategories
    with TableInfo<$CachedCategoriesTable, CachedCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _itemCountMeta = const VerificationMeta(
    'itemCount',
  );
  @override
  late final GeneratedColumn<int> itemCount = GeneratedColumn<int>(
    'item_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder, itemCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('item_count')) {
      context.handle(
        _itemCountMeta,
        itemCount.isAcceptableOrUnknown(data['item_count']!, _itemCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      itemCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_count'],
      )!,
    );
  }

  @override
  $CachedCategoriesTable createAlias(String alias) {
    return $CachedCategoriesTable(attachedDatabase, alias);
  }
}

class CachedCategory extends DataClass implements Insertable<CachedCategory> {
  final int id;
  final String name;
  final int sortOrder;
  final int itemCount;
  const CachedCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.itemCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['item_count'] = Variable<int>(itemCount);
    return map;
  }

  CachedCategoriesCompanion toCompanion(bool nullToAbsent) {
    return CachedCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      itemCount: Value(itemCount),
    );
  }

  factory CachedCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      itemCount: serializer.fromJson<int>(json['itemCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'itemCount': serializer.toJson<int>(itemCount),
    };
  }

  CachedCategory copyWith({
    int? id,
    String? name,
    int? sortOrder,
    int? itemCount,
  }) => CachedCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    itemCount: itemCount ?? this.itemCount,
  );
  CachedCategory copyWithCompanion(CachedCategoriesCompanion data) {
    return CachedCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      itemCount: data.itemCount.present ? data.itemCount.value : this.itemCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('itemCount: $itemCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder, itemCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.itemCount == this.itemCount);
}

class CachedCategoriesCompanion extends UpdateCompanion<CachedCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> itemCount;
  const CachedCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.itemCount = const Value.absent(),
  });
  CachedCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
    this.itemCount = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CachedCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? itemCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (itemCount != null) 'item_count': itemCount,
    });
  }

  CachedCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? itemCount,
  }) {
    return CachedCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (itemCount.present) {
      map['item_count'] = Variable<int>(itemCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('itemCount: $itemCount')
          ..write(')'))
        .toString();
  }
}

class $CachedItemsTable extends CachedItems
    with TableInfo<$CachedItemsTable, CachedItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _menuIdMeta = const VerificationMeta('menuId');
  @override
  late final GeneratedColumn<int> menuId = GeneratedColumn<int>(
    'menu_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    menuId,
    name,
    description,
    imageUrl,
    payload,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('menu_id')) {
      context.handle(
        _menuIdMeta,
        menuId.isAcceptableOrUnknown(data['menu_id']!, _menuIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      menuId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}menu_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CachedItemsTable createAlias(String alias) {
    return $CachedItemsTable(attachedDatabase, alias);
  }
}

class CachedItem extends DataClass implements Insertable<CachedItem> {
  final int id;
  final int? categoryId;
  final int? menuId;
  final String name;
  final String? description;
  final String? imageUrl;
  final String payload;
  final int sortOrder;
  const CachedItem({
    required this.id,
    this.categoryId,
    this.menuId,
    required this.name,
    this.description,
    this.imageUrl,
    required this.payload,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || menuId != null) {
      map['menu_id'] = Variable<int>(menuId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['payload'] = Variable<String>(payload);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CachedItemsCompanion toCompanion(bool nullToAbsent) {
    return CachedItemsCompanion(
      id: Value(id),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      menuId: menuId == null && nullToAbsent
          ? const Value.absent()
          : Value(menuId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      payload: Value(payload),
      sortOrder: Value(sortOrder),
    );
  }

  factory CachedItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedItem(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      menuId: serializer.fromJson<int?>(json['menuId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      payload: serializer.fromJson<String>(json['payload']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int?>(categoryId),
      'menuId': serializer.toJson<int?>(menuId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'payload': serializer.toJson<String>(payload),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CachedItem copyWith({
    int? id,
    Value<int?> categoryId = const Value.absent(),
    Value<int?> menuId = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    String? payload,
    int? sortOrder,
  }) => CachedItem(
    id: id ?? this.id,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    menuId: menuId.present ? menuId.value : this.menuId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    payload: payload ?? this.payload,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  CachedItem copyWithCompanion(CachedItemsCompanion data) {
    return CachedItem(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      menuId: data.menuId.present ? data.menuId.value : this.menuId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      payload: data.payload.present ? data.payload.value : this.payload,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedItem(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('menuId: $menuId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('payload: $payload, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    menuId,
    name,
    description,
    imageUrl,
    payload,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedItem &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.menuId == this.menuId &&
          other.name == this.name &&
          other.description == this.description &&
          other.imageUrl == this.imageUrl &&
          other.payload == this.payload &&
          other.sortOrder == this.sortOrder);
}

class CachedItemsCompanion extends UpdateCompanion<CachedItem> {
  final Value<int> id;
  final Value<int?> categoryId;
  final Value<int?> menuId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> imageUrl;
  final Value<String> payload;
  final Value<int> sortOrder;
  const CachedItemsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.menuId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.payload = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  CachedItemsCompanion.insert({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.menuId = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.imageUrl = const Value.absent(),
    required String payload,
    this.sortOrder = const Value.absent(),
  }) : name = Value(name),
       payload = Value(payload);
  static Insertable<CachedItem> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<int>? menuId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? imageUrl,
    Expression<String>? payload,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (menuId != null) 'menu_id': menuId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (imageUrl != null) 'image_url': imageUrl,
      if (payload != null) 'payload': payload,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  CachedItemsCompanion copyWith({
    Value<int>? id,
    Value<int?>? categoryId,
    Value<int?>? menuId,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? imageUrl,
    Value<String>? payload,
    Value<int>? sortOrder,
  }) {
    return CachedItemsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      menuId: menuId ?? this.menuId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      payload: payload ?? this.payload,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (menuId.present) {
      map['menu_id'] = Variable<int>(menuId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedItemsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('menuId: $menuId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('payload: $payload, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _responseJsonMeta = const VerificationMeta(
    'responseJson',
  );
  @override
  late final GeneratedColumn<String> responseJson = GeneratedColumn<String>(
    'response_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    kind,
    payload,
    createdAt,
    status,
    attempts,
    lastError,
    responseJson,
    userId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('response_json')) {
      context.handle(
        _responseJsonMeta,
        responseJson.isAcceptableOrUnknown(
          data['response_json']!,
          _responseJsonMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {uuid},
  ];
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      responseJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_json'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      ),
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;
  final String uuid;
  final String kind;
  final String payload;
  final DateTime createdAt;
  final String status;
  final int attempts;
  final String? lastError;

  /// The server's reply for this write, kept so the screen can show what the
  /// server decided (change due, the new allowed-next lists) without asking
  /// again and without recomputing money on the device.
  final String? responseJson;
  final int? userId;
  const OutboxEntry({
    required this.id,
    required this.uuid,
    required this.kind,
    required this.payload,
    required this.createdAt,
    required this.status,
    required this.attempts,
    this.lastError,
    this.responseJson,
    this.userId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || responseJson != null) {
      map['response_json'] = Variable<String>(responseJson);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<int>(userId);
    }
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      kind: Value(kind),
      payload: Value(payload),
      createdAt: Value(createdAt),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      responseJson: responseJson == null && nullToAbsent
          ? const Value.absent()
          : Value(responseJson),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      responseJson: serializer.fromJson<String?>(json['responseJson']),
      userId: serializer.fromJson<int?>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'responseJson': serializer.toJson<String?>(responseJson),
      'userId': serializer.toJson<int?>(userId),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? uuid,
    String? kind,
    String? payload,
    DateTime? createdAt,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<String?> responseJson = const Value.absent(),
    Value<int?> userId = const Value.absent(),
  }) => OutboxEntry(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    responseJson: responseJson.present ? responseJson.value : this.responseJson,
    userId: userId.present ? userId.value : this.userId,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      responseJson: data.responseJson.present
          ? data.responseJson.value
          : this.responseJson,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('responseJson: $responseJson, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    kind,
    payload,
    createdAt,
    status,
    attempts,
    lastError,
    responseJson,
    userId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.responseJson == this.responseJson &&
          other.userId == this.userId);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> kind;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String?> responseJson;
  final Value<int?> userId;
  const OutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.responseJson = const Value.absent(),
    this.userId = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String kind,
    required String payload,
    required DateTime createdAt,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.responseJson = const Value.absent(),
    this.userId = const Value.absent(),
  }) : uuid = Value(uuid),
       kind = Value(kind),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? responseJson,
    Expression<int>? userId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (responseJson != null) 'response_json': responseJson,
      if (userId != null) 'user_id': userId,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? kind,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String?>? responseJson,
    Value<int?>? userId,
  }) {
    return OutboxEntriesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      responseJson: responseJson ?? this.responseJson,
      userId: userId ?? this.userId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (responseJson.present) {
      map['response_json'] = Variable<String>(responseJson.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('responseJson: $responseJson, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }
}

class $OfflineOrdersTable extends OfflineOrders
    with TableInfo<$OfflineOrdersTable, OfflineOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentJsonMeta = const VerificationMeta(
    'paymentJson',
  );
  @override
  late final GeneratedColumn<String> paymentJson = GeneratedColumn<String>(
    'payment_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tempNumberMeta = const VerificationMeta(
    'tempNumber',
  );
  @override
  late final GeneratedColumn<String> tempNumber = GeneratedColumn<String>(
    'temp_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realNumberMeta = const VerificationMeta(
    'realNumber',
  );
  @override
  late final GeneratedColumn<String> realNumber = GeneratedColumn<String>(
    'real_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    payload,
    paymentJson,
    createdAt,
    tempNumber,
    status,
    orderId,
    realNumber,
    lastError,
    userId,
    userName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('payment_json')) {
      context.handle(
        _paymentJsonMeta,
        paymentJson.isAcceptableOrUnknown(
          data['payment_json']!,
          _paymentJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('temp_number')) {
      context.handle(
        _tempNumberMeta,
        tempNumber.isAcceptableOrUnknown(data['temp_number']!, _tempNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_tempNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('real_number')) {
      context.handle(
        _realNumberMeta,
        realNumber.isAcceptableOrUnknown(data['real_number']!, _realNumberMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  OfflineOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineOrder(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      paymentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      tempNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temp_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      ),
      realNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}real_number'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      ),
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      ),
    );
  }

  @override
  $OfflineOrdersTable createAlias(String alias) {
    return $OfflineOrdersTable(attachedDatabase, alias);
  }
}

class OfflineOrder extends DataClass implements Insertable<OfflineOrder> {
  final String uuid;
  final String payload;
  final String? paymentJson;
  final DateTime createdAt;
  final String tempNumber;
  final String status;
  final int? orderId;
  final String? realNumber;

  /// The server's own refusal text when a sync is rejected (422 and friends).
  /// A failed order keeps its reason, so the cashier sees why it did not go up.
  final String? lastError;
  final int? userId;
  final String? userName;
  const OfflineOrder({
    required this.uuid,
    required this.payload,
    this.paymentJson,
    required this.createdAt,
    required this.tempNumber,
    required this.status,
    this.orderId,
    this.realNumber,
    this.lastError,
    this.userId,
    this.userName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || paymentJson != null) {
      map['payment_json'] = Variable<String>(paymentJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['temp_number'] = Variable<String>(tempNumber);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<int>(orderId);
    }
    if (!nullToAbsent || realNumber != null) {
      map['real_number'] = Variable<String>(realNumber);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<int>(userId);
    }
    if (!nullToAbsent || userName != null) {
      map['user_name'] = Variable<String>(userName);
    }
    return map;
  }

  OfflineOrdersCompanion toCompanion(bool nullToAbsent) {
    return OfflineOrdersCompanion(
      uuid: Value(uuid),
      payload: Value(payload),
      paymentJson: paymentJson == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentJson),
      createdAt: Value(createdAt),
      tempNumber: Value(tempNumber),
      status: Value(status),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      realNumber: realNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(realNumber),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      userName: userName == null && nullToAbsent
          ? const Value.absent()
          : Value(userName),
    );
  }

  factory OfflineOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineOrder(
      uuid: serializer.fromJson<String>(json['uuid']),
      payload: serializer.fromJson<String>(json['payload']),
      paymentJson: serializer.fromJson<String?>(json['paymentJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      tempNumber: serializer.fromJson<String>(json['tempNumber']),
      status: serializer.fromJson<String>(json['status']),
      orderId: serializer.fromJson<int?>(json['orderId']),
      realNumber: serializer.fromJson<String?>(json['realNumber']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      userId: serializer.fromJson<int?>(json['userId']),
      userName: serializer.fromJson<String?>(json['userName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'payload': serializer.toJson<String>(payload),
      'paymentJson': serializer.toJson<String?>(paymentJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'tempNumber': serializer.toJson<String>(tempNumber),
      'status': serializer.toJson<String>(status),
      'orderId': serializer.toJson<int?>(orderId),
      'realNumber': serializer.toJson<String?>(realNumber),
      'lastError': serializer.toJson<String?>(lastError),
      'userId': serializer.toJson<int?>(userId),
      'userName': serializer.toJson<String?>(userName),
    };
  }

  OfflineOrder copyWith({
    String? uuid,
    String? payload,
    Value<String?> paymentJson = const Value.absent(),
    DateTime? createdAt,
    String? tempNumber,
    String? status,
    Value<int?> orderId = const Value.absent(),
    Value<String?> realNumber = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<int?> userId = const Value.absent(),
    Value<String?> userName = const Value.absent(),
  }) => OfflineOrder(
    uuid: uuid ?? this.uuid,
    payload: payload ?? this.payload,
    paymentJson: paymentJson.present ? paymentJson.value : this.paymentJson,
    createdAt: createdAt ?? this.createdAt,
    tempNumber: tempNumber ?? this.tempNumber,
    status: status ?? this.status,
    orderId: orderId.present ? orderId.value : this.orderId,
    realNumber: realNumber.present ? realNumber.value : this.realNumber,
    lastError: lastError.present ? lastError.value : this.lastError,
    userId: userId.present ? userId.value : this.userId,
    userName: userName.present ? userName.value : this.userName,
  );
  OfflineOrder copyWithCompanion(OfflineOrdersCompanion data) {
    return OfflineOrder(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      payload: data.payload.present ? data.payload.value : this.payload,
      paymentJson: data.paymentJson.present
          ? data.paymentJson.value
          : this.paymentJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      tempNumber: data.tempNumber.present
          ? data.tempNumber.value
          : this.tempNumber,
      status: data.status.present ? data.status.value : this.status,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      realNumber: data.realNumber.present
          ? data.realNumber.value
          : this.realNumber,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      userId: data.userId.present ? data.userId.value : this.userId,
      userName: data.userName.present ? data.userName.value : this.userName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineOrder(')
          ..write('uuid: $uuid, ')
          ..write('payload: $payload, ')
          ..write('paymentJson: $paymentJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('tempNumber: $tempNumber, ')
          ..write('status: $status, ')
          ..write('orderId: $orderId, ')
          ..write('realNumber: $realNumber, ')
          ..write('lastError: $lastError, ')
          ..write('userId: $userId, ')
          ..write('userName: $userName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    payload,
    paymentJson,
    createdAt,
    tempNumber,
    status,
    orderId,
    realNumber,
    lastError,
    userId,
    userName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineOrder &&
          other.uuid == this.uuid &&
          other.payload == this.payload &&
          other.paymentJson == this.paymentJson &&
          other.createdAt == this.createdAt &&
          other.tempNumber == this.tempNumber &&
          other.status == this.status &&
          other.orderId == this.orderId &&
          other.realNumber == this.realNumber &&
          other.lastError == this.lastError &&
          other.userId == this.userId &&
          other.userName == this.userName);
}

class OfflineOrdersCompanion extends UpdateCompanion<OfflineOrder> {
  final Value<String> uuid;
  final Value<String> payload;
  final Value<String?> paymentJson;
  final Value<DateTime> createdAt;
  final Value<String> tempNumber;
  final Value<String> status;
  final Value<int?> orderId;
  final Value<String?> realNumber;
  final Value<String?> lastError;
  final Value<int?> userId;
  final Value<String?> userName;
  final Value<int> rowid;
  const OfflineOrdersCompanion({
    this.uuid = const Value.absent(),
    this.payload = const Value.absent(),
    this.paymentJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.tempNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.orderId = const Value.absent(),
    this.realNumber = const Value.absent(),
    this.lastError = const Value.absent(),
    this.userId = const Value.absent(),
    this.userName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineOrdersCompanion.insert({
    required String uuid,
    required String payload,
    this.paymentJson = const Value.absent(),
    required DateTime createdAt,
    required String tempNumber,
    this.status = const Value.absent(),
    this.orderId = const Value.absent(),
    this.realNumber = const Value.absent(),
    this.lastError = const Value.absent(),
    this.userId = const Value.absent(),
    this.userName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       payload = Value(payload),
       createdAt = Value(createdAt),
       tempNumber = Value(tempNumber);
  static Insertable<OfflineOrder> custom({
    Expression<String>? uuid,
    Expression<String>? payload,
    Expression<String>? paymentJson,
    Expression<DateTime>? createdAt,
    Expression<String>? tempNumber,
    Expression<String>? status,
    Expression<int>? orderId,
    Expression<String>? realNumber,
    Expression<String>? lastError,
    Expression<int>? userId,
    Expression<String>? userName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (payload != null) 'payload': payload,
      if (paymentJson != null) 'payment_json': paymentJson,
      if (createdAt != null) 'created_at': createdAt,
      if (tempNumber != null) 'temp_number': tempNumber,
      if (status != null) 'status': status,
      if (orderId != null) 'order_id': orderId,
      if (realNumber != null) 'real_number': realNumber,
      if (lastError != null) 'last_error': lastError,
      if (userId != null) 'user_id': userId,
      if (userName != null) 'user_name': userName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineOrdersCompanion copyWith({
    Value<String>? uuid,
    Value<String>? payload,
    Value<String?>? paymentJson,
    Value<DateTime>? createdAt,
    Value<String>? tempNumber,
    Value<String>? status,
    Value<int?>? orderId,
    Value<String?>? realNumber,
    Value<String?>? lastError,
    Value<int?>? userId,
    Value<String?>? userName,
    Value<int>? rowid,
  }) {
    return OfflineOrdersCompanion(
      uuid: uuid ?? this.uuid,
      payload: payload ?? this.payload,
      paymentJson: paymentJson ?? this.paymentJson,
      createdAt: createdAt ?? this.createdAt,
      tempNumber: tempNumber ?? this.tempNumber,
      status: status ?? this.status,
      orderId: orderId ?? this.orderId,
      realNumber: realNumber ?? this.realNumber,
      lastError: lastError ?? this.lastError,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (paymentJson.present) {
      map['payment_json'] = Variable<String>(paymentJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (tempNumber.present) {
      map['temp_number'] = Variable<String>(tempNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (realNumber.present) {
      map['real_number'] = Variable<String>(realNumber.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineOrdersCompanion(')
          ..write('uuid: $uuid, ')
          ..write('payload: $payload, ')
          ..write('paymentJson: $paymentJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('tempNumber: $tempNumber, ')
          ..write('status: $status, ')
          ..write('orderId: $orderId, ')
          ..write('realNumber: $realNumber, ')
          ..write('lastError: $lastError, ')
          ..write('userId: $userId, ')
          ..write('userName: $userName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditEventsTable extends AuditEvents
    with TableInfo<$AuditEventsTable, AuditEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientUuidMeta = const VerificationMeta(
    'clientUuid',
  );
  @override
  late final GeneratedColumn<String> clientUuid = GeneratedColumn<String>(
    'client_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _happenedAtMeta = const VerificationMeta(
    'happenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> happenedAt = GeneratedColumn<DateTime>(
    'happened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
    'order_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _approvedByMeta = const VerificationMeta(
    'approvedBy',
  );
  @override
  late final GeneratedColumn<int> approvedBy = GeneratedColumn<int>(
    'approved_by',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _needsReviewMeta = const VerificationMeta(
    'needsReview',
  );
  @override
  late final GeneratedColumn<bool> needsReview = GeneratedColumn<bool>(
    'needs_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedMeta = const VerificationMeta(
    'uploaded',
  );
  @override
  late final GeneratedColumn<bool> uploaded = GeneratedColumn<bool>(
    'uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientUuid,
    action,
    happenedAt,
    amountMinor,
    orderId,
    approvedBy,
    needsReview,
    details,
    uploaded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_uuid')) {
      context.handle(
        _clientUuidMeta,
        clientUuid.isAcceptableOrUnknown(data['client_uuid']!, _clientUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_clientUuidMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('happened_at')) {
      context.handle(
        _happenedAtMeta,
        happenedAt.isAcceptableOrUnknown(data['happened_at']!, _happenedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_happenedAtMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    }
    if (data.containsKey('approved_by')) {
      context.handle(
        _approvedByMeta,
        approvedBy.isAcceptableOrUnknown(data['approved_by']!, _approvedByMeta),
      );
    }
    if (data.containsKey('needs_review')) {
      context.handle(
        _needsReviewMeta,
        needsReview.isAcceptableOrUnknown(
          data['needs_review']!,
          _needsReviewMeta,
        ),
      );
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('uploaded')) {
      context.handle(
        _uploadedMeta,
        uploaded.isAcceptableOrUnknown(data['uploaded']!, _uploadedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientUuid};
  @override
  AuditEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEvent(
      clientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_uuid'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      happenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}happened_at'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      ),
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_id'],
      ),
      approvedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}approved_by'],
      ),
      needsReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_review'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      uploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded'],
      )!,
    );
  }

  @override
  $AuditEventsTable createAlias(String alias) {
    return $AuditEventsTable(attachedDatabase, alias);
  }
}

class AuditEvent extends DataClass implements Insertable<AuditEvent> {
  final String clientUuid;
  final String action;
  final DateTime happenedAt;
  final int? amountMinor;
  final int? orderId;
  final int? approvedBy;
  final bool needsReview;
  final String? details;
  final bool uploaded;
  const AuditEvent({
    required this.clientUuid,
    required this.action,
    required this.happenedAt,
    this.amountMinor,
    this.orderId,
    this.approvedBy,
    required this.needsReview,
    this.details,
    required this.uploaded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_uuid'] = Variable<String>(clientUuid);
    map['action'] = Variable<String>(action);
    map['happened_at'] = Variable<DateTime>(happenedAt);
    if (!nullToAbsent || amountMinor != null) {
      map['amount_minor'] = Variable<int>(amountMinor);
    }
    if (!nullToAbsent || orderId != null) {
      map['order_id'] = Variable<int>(orderId);
    }
    if (!nullToAbsent || approvedBy != null) {
      map['approved_by'] = Variable<int>(approvedBy);
    }
    map['needs_review'] = Variable<bool>(needsReview);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    map['uploaded'] = Variable<bool>(uploaded);
    return map;
  }

  AuditEventsCompanion toCompanion(bool nullToAbsent) {
    return AuditEventsCompanion(
      clientUuid: Value(clientUuid),
      action: Value(action),
      happenedAt: Value(happenedAt),
      amountMinor: amountMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(amountMinor),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      approvedBy: approvedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedBy),
      needsReview: Value(needsReview),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      uploaded: Value(uploaded),
    );
  }

  factory AuditEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEvent(
      clientUuid: serializer.fromJson<String>(json['clientUuid']),
      action: serializer.fromJson<String>(json['action']),
      happenedAt: serializer.fromJson<DateTime>(json['happenedAt']),
      amountMinor: serializer.fromJson<int?>(json['amountMinor']),
      orderId: serializer.fromJson<int?>(json['orderId']),
      approvedBy: serializer.fromJson<int?>(json['approvedBy']),
      needsReview: serializer.fromJson<bool>(json['needsReview']),
      details: serializer.fromJson<String?>(json['details']),
      uploaded: serializer.fromJson<bool>(json['uploaded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientUuid': serializer.toJson<String>(clientUuid),
      'action': serializer.toJson<String>(action),
      'happenedAt': serializer.toJson<DateTime>(happenedAt),
      'amountMinor': serializer.toJson<int?>(amountMinor),
      'orderId': serializer.toJson<int?>(orderId),
      'approvedBy': serializer.toJson<int?>(approvedBy),
      'needsReview': serializer.toJson<bool>(needsReview),
      'details': serializer.toJson<String?>(details),
      'uploaded': serializer.toJson<bool>(uploaded),
    };
  }

  AuditEvent copyWith({
    String? clientUuid,
    String? action,
    DateTime? happenedAt,
    Value<int?> amountMinor = const Value.absent(),
    Value<int?> orderId = const Value.absent(),
    Value<int?> approvedBy = const Value.absent(),
    bool? needsReview,
    Value<String?> details = const Value.absent(),
    bool? uploaded,
  }) => AuditEvent(
    clientUuid: clientUuid ?? this.clientUuid,
    action: action ?? this.action,
    happenedAt: happenedAt ?? this.happenedAt,
    amountMinor: amountMinor.present ? amountMinor.value : this.amountMinor,
    orderId: orderId.present ? orderId.value : this.orderId,
    approvedBy: approvedBy.present ? approvedBy.value : this.approvedBy,
    needsReview: needsReview ?? this.needsReview,
    details: details.present ? details.value : this.details,
    uploaded: uploaded ?? this.uploaded,
  );
  AuditEvent copyWithCompanion(AuditEventsCompanion data) {
    return AuditEvent(
      clientUuid: data.clientUuid.present
          ? data.clientUuid.value
          : this.clientUuid,
      action: data.action.present ? data.action.value : this.action,
      happenedAt: data.happenedAt.present
          ? data.happenedAt.value
          : this.happenedAt,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      approvedBy: data.approvedBy.present
          ? data.approvedBy.value
          : this.approvedBy,
      needsReview: data.needsReview.present
          ? data.needsReview.value
          : this.needsReview,
      details: data.details.present ? data.details.value : this.details,
      uploaded: data.uploaded.present ? data.uploaded.value : this.uploaded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEvent(')
          ..write('clientUuid: $clientUuid, ')
          ..write('action: $action, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('orderId: $orderId, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('needsReview: $needsReview, ')
          ..write('details: $details, ')
          ..write('uploaded: $uploaded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientUuid,
    action,
    happenedAt,
    amountMinor,
    orderId,
    approvedBy,
    needsReview,
    details,
    uploaded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEvent &&
          other.clientUuid == this.clientUuid &&
          other.action == this.action &&
          other.happenedAt == this.happenedAt &&
          other.amountMinor == this.amountMinor &&
          other.orderId == this.orderId &&
          other.approvedBy == this.approvedBy &&
          other.needsReview == this.needsReview &&
          other.details == this.details &&
          other.uploaded == this.uploaded);
}

class AuditEventsCompanion extends UpdateCompanion<AuditEvent> {
  final Value<String> clientUuid;
  final Value<String> action;
  final Value<DateTime> happenedAt;
  final Value<int?> amountMinor;
  final Value<int?> orderId;
  final Value<int?> approvedBy;
  final Value<bool> needsReview;
  final Value<String?> details;
  final Value<bool> uploaded;
  final Value<int> rowid;
  const AuditEventsCompanion({
    this.clientUuid = const Value.absent(),
    this.action = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.orderId = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.details = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditEventsCompanion.insert({
    required String clientUuid,
    required String action,
    required DateTime happenedAt,
    this.amountMinor = const Value.absent(),
    this.orderId = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.needsReview = const Value.absent(),
    this.details = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientUuid = Value(clientUuid),
       action = Value(action),
       happenedAt = Value(happenedAt);
  static Insertable<AuditEvent> custom({
    Expression<String>? clientUuid,
    Expression<String>? action,
    Expression<DateTime>? happenedAt,
    Expression<int>? amountMinor,
    Expression<int>? orderId,
    Expression<int>? approvedBy,
    Expression<bool>? needsReview,
    Expression<String>? details,
    Expression<bool>? uploaded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientUuid != null) 'client_uuid': clientUuid,
      if (action != null) 'action': action,
      if (happenedAt != null) 'happened_at': happenedAt,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (orderId != null) 'order_id': orderId,
      if (approvedBy != null) 'approved_by': approvedBy,
      if (needsReview != null) 'needs_review': needsReview,
      if (details != null) 'details': details,
      if (uploaded != null) 'uploaded': uploaded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditEventsCompanion copyWith({
    Value<String>? clientUuid,
    Value<String>? action,
    Value<DateTime>? happenedAt,
    Value<int?>? amountMinor,
    Value<int?>? orderId,
    Value<int?>? approvedBy,
    Value<bool>? needsReview,
    Value<String?>? details,
    Value<bool>? uploaded,
    Value<int>? rowid,
  }) {
    return AuditEventsCompanion(
      clientUuid: clientUuid ?? this.clientUuid,
      action: action ?? this.action,
      happenedAt: happenedAt ?? this.happenedAt,
      amountMinor: amountMinor ?? this.amountMinor,
      orderId: orderId ?? this.orderId,
      approvedBy: approvedBy ?? this.approvedBy,
      needsReview: needsReview ?? this.needsReview,
      details: details ?? this.details,
      uploaded: uploaded ?? this.uploaded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientUuid.present) {
      map['client_uuid'] = Variable<String>(clientUuid.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (happenedAt.present) {
      map['happened_at'] = Variable<DateTime>(happenedAt.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<int>(orderId.value);
    }
    if (approvedBy.present) {
      map['approved_by'] = Variable<int>(approvedBy.value);
    }
    if (needsReview.present) {
      map['needs_review'] = Variable<bool>(needsReview.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (uploaded.present) {
      map['uploaded'] = Variable<bool>(uploaded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEventsCompanion(')
          ..write('clientUuid: $clientUuid, ')
          ..write('action: $action, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('orderId: $orderId, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('needsReview: $needsReview, ')
          ..write('details: $details, ')
          ..write('uploaded: $uploaded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StaffCredentialsTable extends StaffCredentials
    with TableInfo<$StaffCredentialsTable, StaffCredential> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffCredentialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _failedAttemptsMeta = const VerificationMeta(
    'failedAttempts',
  );
  @override
  late final GeneratedColumn<int> failedAttempts = GeneratedColumn<int>(
    'failed_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    name,
    token,
    pinHash,
    failedAttempts,
    locked,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staff_credentials';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffCredential> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('failed_attempts')) {
      context.handle(
        _failedAttemptsMeta,
        failedAttempts.isAcceptableOrUnknown(
          data['failed_attempts']!,
          _failedAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  StaffCredential map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffCredential(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      failedAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_attempts'],
      )!,
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StaffCredentialsTable createAlias(String alias) {
    return $StaffCredentialsTable(attachedDatabase, alias);
  }
}

class StaffCredential extends DataClass implements Insertable<StaffCredential> {
  final int userId;
  final String name;
  final String token;
  final String pinHash;
  final int failedAttempts;
  final bool locked;
  final DateTime updatedAt;
  const StaffCredential({
    required this.userId,
    required this.name,
    required this.token,
    required this.pinHash,
    required this.failedAttempts,
    required this.locked,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    map['name'] = Variable<String>(name);
    map['token'] = Variable<String>(token);
    map['pin_hash'] = Variable<String>(pinHash);
    map['failed_attempts'] = Variable<int>(failedAttempts);
    map['locked'] = Variable<bool>(locked);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StaffCredentialsCompanion toCompanion(bool nullToAbsent) {
    return StaffCredentialsCompanion(
      userId: Value(userId),
      name: Value(name),
      token: Value(token),
      pinHash: Value(pinHash),
      failedAttempts: Value(failedAttempts),
      locked: Value(locked),
      updatedAt: Value(updatedAt),
    );
  }

  factory StaffCredential.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffCredential(
      userId: serializer.fromJson<int>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      token: serializer.fromJson<String>(json['token']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      failedAttempts: serializer.fromJson<int>(json['failedAttempts']),
      locked: serializer.fromJson<bool>(json['locked']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'name': serializer.toJson<String>(name),
      'token': serializer.toJson<String>(token),
      'pinHash': serializer.toJson<String>(pinHash),
      'failedAttempts': serializer.toJson<int>(failedAttempts),
      'locked': serializer.toJson<bool>(locked),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StaffCredential copyWith({
    int? userId,
    String? name,
    String? token,
    String? pinHash,
    int? failedAttempts,
    bool? locked,
    DateTime? updatedAt,
  }) => StaffCredential(
    userId: userId ?? this.userId,
    name: name ?? this.name,
    token: token ?? this.token,
    pinHash: pinHash ?? this.pinHash,
    failedAttempts: failedAttempts ?? this.failedAttempts,
    locked: locked ?? this.locked,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StaffCredential copyWithCompanion(StaffCredentialsCompanion data) {
    return StaffCredential(
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      token: data.token.present ? data.token.value : this.token,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      failedAttempts: data.failedAttempts.present
          ? data.failedAttempts.value
          : this.failedAttempts,
      locked: data.locked.present ? data.locked.value : this.locked,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffCredential(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('token: $token, ')
          ..write('pinHash: $pinHash, ')
          ..write('failedAttempts: $failedAttempts, ')
          ..write('locked: $locked, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    name,
    token,
    pinHash,
    failedAttempts,
    locked,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffCredential &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.token == this.token &&
          other.pinHash == this.pinHash &&
          other.failedAttempts == this.failedAttempts &&
          other.locked == this.locked &&
          other.updatedAt == this.updatedAt);
}

class StaffCredentialsCompanion extends UpdateCompanion<StaffCredential> {
  final Value<int> userId;
  final Value<String> name;
  final Value<String> token;
  final Value<String> pinHash;
  final Value<int> failedAttempts;
  final Value<bool> locked;
  final Value<DateTime> updatedAt;
  const StaffCredentialsCompanion({
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.token = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.failedAttempts = const Value.absent(),
    this.locked = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StaffCredentialsCompanion.insert({
    this.userId = const Value.absent(),
    required String name,
    required String token,
    required String pinHash,
    this.failedAttempts = const Value.absent(),
    this.locked = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       token = Value(token),
       pinHash = Value(pinHash),
       updatedAt = Value(updatedAt);
  static Insertable<StaffCredential> custom({
    Expression<int>? userId,
    Expression<String>? name,
    Expression<String>? token,
    Expression<String>? pinHash,
    Expression<int>? failedAttempts,
    Expression<bool>? locked,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (token != null) 'token': token,
      if (pinHash != null) 'pin_hash': pinHash,
      if (failedAttempts != null) 'failed_attempts': failedAttempts,
      if (locked != null) 'locked': locked,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StaffCredentialsCompanion copyWith({
    Value<int>? userId,
    Value<String>? name,
    Value<String>? token,
    Value<String>? pinHash,
    Value<int>? failedAttempts,
    Value<bool>? locked,
    Value<DateTime>? updatedAt,
  }) {
    return StaffCredentialsCompanion(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      token: token ?? this.token,
      pinHash: pinHash ?? this.pinHash,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      locked: locked ?? this.locked,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (failedAttempts.present) {
      map['failed_attempts'] = Variable<int>(failedAttempts.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaffCredentialsCompanion(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('token: $token, ')
          ..write('pinHash: $pinHash, ')
          ..write('failedAttempts: $failedAttempts, ')
          ..write('locked: $locked, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LicenseTokensTable extends LicenseTokens
    with TableInfo<$LicenseTokensTable, LicenseToken> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LicenseTokensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _issuedAtMeta = const VerificationMeta(
    'issuedAt',
  );
  @override
  late final GeneratedColumn<int> issuedAt = GeneratedColumn<int>(
    'issued_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validUntilMeta = const VerificationMeta(
    'validUntil',
  );
  @override
  late final GeneratedColumn<int> validUntil = GeneratedColumn<int>(
    'valid_until',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedAtMeta = const VerificationMeta(
    'storedAt',
  );
  @override
  late final GeneratedColumn<DateTime> storedAt = GeneratedColumn<DateTime>(
    'stored_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    issuedAt,
    token,
    payload,
    validUntil,
    state,
    storedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'license_tokens';
  @override
  VerificationContext validateIntegrity(
    Insertable<LicenseToken> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('issued_at')) {
      context.handle(
        _issuedAtMeta,
        issuedAt.isAcceptableOrUnknown(data['issued_at']!, _issuedAtMeta),
      );
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('valid_until')) {
      context.handle(
        _validUntilMeta,
        validUntil.isAcceptableOrUnknown(data['valid_until']!, _validUntilMeta),
      );
    } else if (isInserting) {
      context.missing(_validUntilMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('stored_at')) {
      context.handle(
        _storedAtMeta,
        storedAt.isAcceptableOrUnknown(data['stored_at']!, _storedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_storedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {issuedAt};
  @override
  LicenseToken map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LicenseToken(
      issuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}issued_at'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      validUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_until'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      storedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}stored_at'],
      )!,
    );
  }

  @override
  $LicenseTokensTable createAlias(String alias) {
    return $LicenseTokensTable(attachedDatabase, alias);
  }
}

class LicenseToken extends DataClass implements Insertable<LicenseToken> {
  final int issuedAt;
  final String token;
  final String payload;
  final int validUntil;
  final String state;
  final DateTime storedAt;
  const LicenseToken({
    required this.issuedAt,
    required this.token,
    required this.payload,
    required this.validUntil,
    required this.state,
    required this.storedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['issued_at'] = Variable<int>(issuedAt);
    map['token'] = Variable<String>(token);
    map['payload'] = Variable<String>(payload);
    map['valid_until'] = Variable<int>(validUntil);
    map['state'] = Variable<String>(state);
    map['stored_at'] = Variable<DateTime>(storedAt);
    return map;
  }

  LicenseTokensCompanion toCompanion(bool nullToAbsent) {
    return LicenseTokensCompanion(
      issuedAt: Value(issuedAt),
      token: Value(token),
      payload: Value(payload),
      validUntil: Value(validUntil),
      state: Value(state),
      storedAt: Value(storedAt),
    );
  }

  factory LicenseToken.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LicenseToken(
      issuedAt: serializer.fromJson<int>(json['issuedAt']),
      token: serializer.fromJson<String>(json['token']),
      payload: serializer.fromJson<String>(json['payload']),
      validUntil: serializer.fromJson<int>(json['validUntil']),
      state: serializer.fromJson<String>(json['state']),
      storedAt: serializer.fromJson<DateTime>(json['storedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'issuedAt': serializer.toJson<int>(issuedAt),
      'token': serializer.toJson<String>(token),
      'payload': serializer.toJson<String>(payload),
      'validUntil': serializer.toJson<int>(validUntil),
      'state': serializer.toJson<String>(state),
      'storedAt': serializer.toJson<DateTime>(storedAt),
    };
  }

  LicenseToken copyWith({
    int? issuedAt,
    String? token,
    String? payload,
    int? validUntil,
    String? state,
    DateTime? storedAt,
  }) => LicenseToken(
    issuedAt: issuedAt ?? this.issuedAt,
    token: token ?? this.token,
    payload: payload ?? this.payload,
    validUntil: validUntil ?? this.validUntil,
    state: state ?? this.state,
    storedAt: storedAt ?? this.storedAt,
  );
  LicenseToken copyWithCompanion(LicenseTokensCompanion data) {
    return LicenseToken(
      issuedAt: data.issuedAt.present ? data.issuedAt.value : this.issuedAt,
      token: data.token.present ? data.token.value : this.token,
      payload: data.payload.present ? data.payload.value : this.payload,
      validUntil: data.validUntil.present
          ? data.validUntil.value
          : this.validUntil,
      state: data.state.present ? data.state.value : this.state,
      storedAt: data.storedAt.present ? data.storedAt.value : this.storedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LicenseToken(')
          ..write('issuedAt: $issuedAt, ')
          ..write('token: $token, ')
          ..write('payload: $payload, ')
          ..write('validUntil: $validUntil, ')
          ..write('state: $state, ')
          ..write('storedAt: $storedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(issuedAt, token, payload, validUntil, state, storedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LicenseToken &&
          other.issuedAt == this.issuedAt &&
          other.token == this.token &&
          other.payload == this.payload &&
          other.validUntil == this.validUntil &&
          other.state == this.state &&
          other.storedAt == this.storedAt);
}

class LicenseTokensCompanion extends UpdateCompanion<LicenseToken> {
  final Value<int> issuedAt;
  final Value<String> token;
  final Value<String> payload;
  final Value<int> validUntil;
  final Value<String> state;
  final Value<DateTime> storedAt;
  const LicenseTokensCompanion({
    this.issuedAt = const Value.absent(),
    this.token = const Value.absent(),
    this.payload = const Value.absent(),
    this.validUntil = const Value.absent(),
    this.state = const Value.absent(),
    this.storedAt = const Value.absent(),
  });
  LicenseTokensCompanion.insert({
    this.issuedAt = const Value.absent(),
    required String token,
    required String payload,
    required int validUntil,
    required String state,
    required DateTime storedAt,
  }) : token = Value(token),
       payload = Value(payload),
       validUntil = Value(validUntil),
       state = Value(state),
       storedAt = Value(storedAt);
  static Insertable<LicenseToken> custom({
    Expression<int>? issuedAt,
    Expression<String>? token,
    Expression<String>? payload,
    Expression<int>? validUntil,
    Expression<String>? state,
    Expression<DateTime>? storedAt,
  }) {
    return RawValuesInsertable({
      if (issuedAt != null) 'issued_at': issuedAt,
      if (token != null) 'token': token,
      if (payload != null) 'payload': payload,
      if (validUntil != null) 'valid_until': validUntil,
      if (state != null) 'state': state,
      if (storedAt != null) 'stored_at': storedAt,
    });
  }

  LicenseTokensCompanion copyWith({
    Value<int>? issuedAt,
    Value<String>? token,
    Value<String>? payload,
    Value<int>? validUntil,
    Value<String>? state,
    Value<DateTime>? storedAt,
  }) {
    return LicenseTokensCompanion(
      issuedAt: issuedAt ?? this.issuedAt,
      token: token ?? this.token,
      payload: payload ?? this.payload,
      validUntil: validUntil ?? this.validUntil,
      state: state ?? this.state,
      storedAt: storedAt ?? this.storedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (issuedAt.present) {
      map['issued_at'] = Variable<int>(issuedAt.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (validUntil.present) {
      map['valid_until'] = Variable<int>(validUntil.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (storedAt.present) {
      map['stored_at'] = Variable<DateTime>(storedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LicenseTokensCompanion(')
          ..write('issuedAt: $issuedAt, ')
          ..write('token: $token, ')
          ..write('payload: $payload, ')
          ..write('validUntil: $validUntil, ')
          ..write('state: $state, ')
          ..write('storedAt: $storedAt')
          ..write(')'))
        .toString();
  }
}

class $TaxSettingsRowsTable extends TaxSettingsRows
    with TableInfo<$TaxSettingsRowsTable, TaxSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaxSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<int> branchId = GeneratedColumn<int>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('order'),
  );
  static const VerificationMeta _inclusiveMeta = const VerificationMeta(
    'inclusive',
  );
  @override
  late final GeneratedColumn<bool> inclusive = GeneratedColumn<bool>(
    'inclusive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("inclusive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _chargesInBaseMeta = const VerificationMeta(
    'chargesInBase',
  );
  @override
  late final GeneratedColumn<bool> chargesInBase = GeneratedColumn<bool>(
    'charges_in_base',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("charges_in_base" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _chargesJsonMeta = const VerificationMeta(
    'chargesJson',
  );
  @override
  late final GeneratedColumn<String> chargesJson = GeneratedColumn<String>(
    'charges_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    branchId,
    mode,
    inclusive,
    chargesInBase,
    chargesJson,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tax_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('inclusive')) {
      context.handle(
        _inclusiveMeta,
        inclusive.isAcceptableOrUnknown(data['inclusive']!, _inclusiveMeta),
      );
    }
    if (data.containsKey('charges_in_base')) {
      context.handle(
        _chargesInBaseMeta,
        chargesInBase.isAcceptableOrUnknown(
          data['charges_in_base']!,
          _chargesInBaseMeta,
        ),
      );
    }
    if (data.containsKey('charges_json')) {
      context.handle(
        _chargesJsonMeta,
        chargesJson.isAcceptableOrUnknown(
          data['charges_json']!,
          _chargesJsonMeta,
        ),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {branchId};
  @override
  TaxSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxSettingsRow(
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}branch_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      inclusive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}inclusive'],
      )!,
      chargesInBase: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}charges_in_base'],
      )!,
      chargesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charges_json'],
      ),
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TaxSettingsRowsTable createAlias(String alias) {
    return $TaxSettingsRowsTable(attachedDatabase, alias);
  }
}

class TaxSettingsRow extends DataClass implements Insertable<TaxSettingsRow> {
  final int branchId;
  final String mode;
  final bool inclusive;
  final bool chargesInBase;
  final String? chargesJson;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const TaxSettingsRow({
    required this.branchId,
    required this.mode,
    required this.inclusive,
    required this.chargesInBase,
    this.chargesJson,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['branch_id'] = Variable<int>(branchId);
    map['mode'] = Variable<String>(mode);
    map['inclusive'] = Variable<bool>(inclusive);
    map['charges_in_base'] = Variable<bool>(chargesInBase);
    if (!nullToAbsent || chargesJson != null) {
      map['charges_json'] = Variable<String>(chargesJson);
    }
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TaxSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return TaxSettingsRowsCompanion(
      branchId: Value(branchId),
      mode: Value(mode),
      inclusive: Value(inclusive),
      chargesInBase: Value(chargesInBase),
      chargesJson: chargesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(chargesJson),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory TaxSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxSettingsRow(
      branchId: serializer.fromJson<int>(json['branchId']),
      mode: serializer.fromJson<String>(json['mode']),
      inclusive: serializer.fromJson<bool>(json['inclusive']),
      chargesInBase: serializer.fromJson<bool>(json['chargesInBase']),
      chargesJson: serializer.fromJson<String?>(json['chargesJson']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'branchId': serializer.toJson<int>(branchId),
      'mode': serializer.toJson<String>(mode),
      'inclusive': serializer.toJson<bool>(inclusive),
      'chargesInBase': serializer.toJson<bool>(chargesInBase),
      'chargesJson': serializer.toJson<String?>(chargesJson),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TaxSettingsRow copyWith({
    int? branchId,
    String? mode,
    bool? inclusive,
    bool? chargesInBase,
    Value<String?> chargesJson = const Value.absent(),
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => TaxSettingsRow(
    branchId: branchId ?? this.branchId,
    mode: mode ?? this.mode,
    inclusive: inclusive ?? this.inclusive,
    chargesInBase: chargesInBase ?? this.chargesInBase,
    chargesJson: chargesJson.present ? chargesJson.value : this.chargesJson,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TaxSettingsRow copyWithCompanion(TaxSettingsRowsCompanion data) {
    return TaxSettingsRow(
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      mode: data.mode.present ? data.mode.value : this.mode,
      inclusive: data.inclusive.present ? data.inclusive.value : this.inclusive,
      chargesInBase: data.chargesInBase.present
          ? data.chargesInBase.value
          : this.chargesInBase,
      chargesJson: data.chargesJson.present
          ? data.chargesJson.value
          : this.chargesJson,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxSettingsRow(')
          ..write('branchId: $branchId, ')
          ..write('mode: $mode, ')
          ..write('inclusive: $inclusive, ')
          ..write('chargesInBase: $chargesInBase, ')
          ..write('chargesJson: $chargesJson, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    branchId,
    mode,
    inclusive,
    chargesInBase,
    chargesJson,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxSettingsRow &&
          other.branchId == this.branchId &&
          other.mode == this.mode &&
          other.inclusive == this.inclusive &&
          other.chargesInBase == this.chargesInBase &&
          other.chargesJson == this.chargesJson &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class TaxSettingsRowsCompanion extends UpdateCompanion<TaxSettingsRow> {
  final Value<int> branchId;
  final Value<String> mode;
  final Value<bool> inclusive;
  final Value<bool> chargesInBase;
  final Value<String?> chargesJson;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const TaxSettingsRowsCompanion({
    this.branchId = const Value.absent(),
    this.mode = const Value.absent(),
    this.inclusive = const Value.absent(),
    this.chargesInBase = const Value.absent(),
    this.chargesJson = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TaxSettingsRowsCompanion.insert({
    this.branchId = const Value.absent(),
    this.mode = const Value.absent(),
    this.inclusive = const Value.absent(),
    this.chargesInBase = const Value.absent(),
    this.chargesJson = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<TaxSettingsRow> custom({
    Expression<int>? branchId,
    Expression<String>? mode,
    Expression<bool>? inclusive,
    Expression<bool>? chargesInBase,
    Expression<String>? chargesJson,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (branchId != null) 'branch_id': branchId,
      if (mode != null) 'mode': mode,
      if (inclusive != null) 'inclusive': inclusive,
      if (chargesInBase != null) 'charges_in_base': chargesInBase,
      if (chargesJson != null) 'charges_json': chargesJson,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TaxSettingsRowsCompanion copyWith({
    Value<int>? branchId,
    Value<String>? mode,
    Value<bool>? inclusive,
    Value<bool>? chargesInBase,
    Value<String?>? chargesJson,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return TaxSettingsRowsCompanion(
      branchId: branchId ?? this.branchId,
      mode: mode ?? this.mode,
      inclusive: inclusive ?? this.inclusive,
      chargesInBase: chargesInBase ?? this.chargesInBase,
      chargesJson: chargesJson ?? this.chargesJson,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (branchId.present) {
      map['branch_id'] = Variable<int>(branchId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (inclusive.present) {
      map['inclusive'] = Variable<bool>(inclusive.value);
    }
    if (chargesInBase.present) {
      map['charges_in_base'] = Variable<bool>(chargesInBase.value);
    }
    if (chargesJson.present) {
      map['charges_json'] = Variable<String>(chargesJson.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxSettingsRowsCompanion(')
          ..write('branchId: $branchId, ')
          ..write('mode: $mode, ')
          ..write('inclusive: $inclusive, ')
          ..write('chargesInBase: $chargesInBase, ')
          ..write('chargesJson: $chargesJson, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TaxRowsTable extends TaxRows with TableInfo<$TaxRowsTable, TaxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaxRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _percentMeta = const VerificationMeta(
    'percent',
  );
  @override
  late final GeneratedColumn<double> percent = GeneratedColumn<double>(
    'percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    percent,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tax_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('percent')) {
      context.handle(
        _percentMeta,
        percent.isAcceptableOrUnknown(data['percent']!, _percentMeta),
      );
    } else if (isInserting) {
      context.missing(_percentMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      percent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}percent'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TaxRowsTable createAlias(String alias) {
    return $TaxRowsTable(attachedDatabase, alias);
  }
}

class TaxRow extends DataClass implements Insertable<TaxRow> {
  final int id;
  final String name;
  final double percent;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const TaxRow({
    required this.id,
    required this.name,
    required this.percent,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['percent'] = Variable<double>(percent);
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TaxRowsCompanion toCompanion(bool nullToAbsent) {
    return TaxRowsCompanion(
      id: Value(id),
      name: Value(name),
      percent: Value(percent),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory TaxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      percent: serializer.fromJson<double>(json['percent']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'percent': serializer.toJson<double>(percent),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TaxRow copyWith({
    int? id,
    String? name,
    double? percent,
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => TaxRow(
    id: id ?? this.id,
    name: name ?? this.name,
    percent: percent ?? this.percent,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TaxRow copyWithCompanion(TaxRowsCompanion data) {
    return TaxRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      percent: data.percent.present ? data.percent.value : this.percent,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('percent: $percent, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    percent,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.percent == this.percent &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class TaxRowsCompanion extends UpdateCompanion<TaxRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> percent;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const TaxRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.percent = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TaxRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double percent,
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       percent = Value(percent),
       updatedAt = Value(updatedAt);
  static Insertable<TaxRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? percent,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (percent != null) 'percent': percent,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TaxRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? percent,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return TaxRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      percent: percent ?? this.percent,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (percent.present) {
      map['percent'] = Variable<double>(percent.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('percent: $percent, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReceiptSettingsRowsTable extends ReceiptSettingsRows
    with TableInfo<$ReceiptSettingsRowsTable, ReceiptSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<int> branchId = GeneratedColumn<int>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showCustomerMeta = const VerificationMeta(
    'showCustomer',
  );
  @override
  late final GeneratedColumn<bool> showCustomer = GeneratedColumn<bool>(
    'show_customer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_customer" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showTableMeta = const VerificationMeta(
    'showTable',
  );
  @override
  late final GeneratedColumn<bool> showTable = GeneratedColumn<bool>(
    'show_table',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_table" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showPaymentsMeta = const VerificationMeta(
    'showPayments',
  );
  @override
  late final GeneratedColumn<bool> showPayments = GeneratedColumn<bool>(
    'show_payments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_payments" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    branchId,
    showCustomer,
    showTable,
    showPayments,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('show_customer')) {
      context.handle(
        _showCustomerMeta,
        showCustomer.isAcceptableOrUnknown(
          data['show_customer']!,
          _showCustomerMeta,
        ),
      );
    }
    if (data.containsKey('show_table')) {
      context.handle(
        _showTableMeta,
        showTable.isAcceptableOrUnknown(data['show_table']!, _showTableMeta),
      );
    }
    if (data.containsKey('show_payments')) {
      context.handle(
        _showPaymentsMeta,
        showPayments.isAcceptableOrUnknown(
          data['show_payments']!,
          _showPaymentsMeta,
        ),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {branchId};
  @override
  ReceiptSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptSettingsRow(
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}branch_id'],
      )!,
      showCustomer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_customer'],
      )!,
      showTable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_table'],
      )!,
      showPayments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_payments'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReceiptSettingsRowsTable createAlias(String alias) {
    return $ReceiptSettingsRowsTable(attachedDatabase, alias);
  }
}

class ReceiptSettingsRow extends DataClass
    implements Insertable<ReceiptSettingsRow> {
  final int branchId;
  final bool showCustomer;
  final bool showTable;
  final bool showPayments;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const ReceiptSettingsRow({
    required this.branchId,
    required this.showCustomer,
    required this.showTable,
    required this.showPayments,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['branch_id'] = Variable<int>(branchId);
    map['show_customer'] = Variable<bool>(showCustomer);
    map['show_table'] = Variable<bool>(showTable);
    map['show_payments'] = Variable<bool>(showPayments);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReceiptSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptSettingsRowsCompanion(
      branchId: Value(branchId),
      showCustomer: Value(showCustomer),
      showTable: Value(showTable),
      showPayments: Value(showPayments),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReceiptSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptSettingsRow(
      branchId: serializer.fromJson<int>(json['branchId']),
      showCustomer: serializer.fromJson<bool>(json['showCustomer']),
      showTable: serializer.fromJson<bool>(json['showTable']),
      showPayments: serializer.fromJson<bool>(json['showPayments']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'branchId': serializer.toJson<int>(branchId),
      'showCustomer': serializer.toJson<bool>(showCustomer),
      'showTable': serializer.toJson<bool>(showTable),
      'showPayments': serializer.toJson<bool>(showPayments),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReceiptSettingsRow copyWith({
    int? branchId,
    bool? showCustomer,
    bool? showTable,
    bool? showPayments,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => ReceiptSettingsRow(
    branchId: branchId ?? this.branchId,
    showCustomer: showCustomer ?? this.showCustomer,
    showTable: showTable ?? this.showTable,
    showPayments: showPayments ?? this.showPayments,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReceiptSettingsRow copyWithCompanion(ReceiptSettingsRowsCompanion data) {
    return ReceiptSettingsRow(
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      showCustomer: data.showCustomer.present
          ? data.showCustomer.value
          : this.showCustomer,
      showTable: data.showTable.present ? data.showTable.value : this.showTable,
      showPayments: data.showPayments.present
          ? data.showPayments.value
          : this.showPayments,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptSettingsRow(')
          ..write('branchId: $branchId, ')
          ..write('showCustomer: $showCustomer, ')
          ..write('showTable: $showTable, ')
          ..write('showPayments: $showPayments, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    branchId,
    showCustomer,
    showTable,
    showPayments,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptSettingsRow &&
          other.branchId == this.branchId &&
          other.showCustomer == this.showCustomer &&
          other.showTable == this.showTable &&
          other.showPayments == this.showPayments &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class ReceiptSettingsRowsCompanion extends UpdateCompanion<ReceiptSettingsRow> {
  final Value<int> branchId;
  final Value<bool> showCustomer;
  final Value<bool> showTable;
  final Value<bool> showPayments;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const ReceiptSettingsRowsCompanion({
    this.branchId = const Value.absent(),
    this.showCustomer = const Value.absent(),
    this.showTable = const Value.absent(),
    this.showPayments = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReceiptSettingsRowsCompanion.insert({
    this.branchId = const Value.absent(),
    this.showCustomer = const Value.absent(),
    this.showTable = const Value.absent(),
    this.showPayments = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<ReceiptSettingsRow> custom({
    Expression<int>? branchId,
    Expression<bool>? showCustomer,
    Expression<bool>? showTable,
    Expression<bool>? showPayments,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (branchId != null) 'branch_id': branchId,
      if (showCustomer != null) 'show_customer': showCustomer,
      if (showTable != null) 'show_table': showTable,
      if (showPayments != null) 'show_payments': showPayments,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReceiptSettingsRowsCompanion copyWith({
    Value<int>? branchId,
    Value<bool>? showCustomer,
    Value<bool>? showTable,
    Value<bool>? showPayments,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return ReceiptSettingsRowsCompanion(
      branchId: branchId ?? this.branchId,
      showCustomer: showCustomer ?? this.showCustomer,
      showTable: showTable ?? this.showTable,
      showPayments: showPayments ?? this.showPayments,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (branchId.present) {
      map['branch_id'] = Variable<int>(branchId.value);
    }
    if (showCustomer.present) {
      map['show_customer'] = Variable<bool>(showCustomer.value);
    }
    if (showTable.present) {
      map['show_table'] = Variable<bool>(showTable.value);
    }
    if (showPayments.present) {
      map['show_payments'] = Variable<bool>(showPayments.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptSettingsRowsCompanion(')
          ..write('branchId: $branchId, ')
          ..write('showCustomer: $showCustomer, ')
          ..write('showTable: $showTable, ')
          ..write('showPayments: $showPayments, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RestaurantProfileRowsTable extends RestaurantProfileRows
    with TableInfo<$RestaurantProfileRowsTable, RestaurantProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestaurantProfileRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<int> branchId = GeneratedColumn<int>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    branchId,
    name,
    payloadJson,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restaurant_profile_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<RestaurantProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {branchId};
  @override
  RestaurantProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RestaurantProfileRow(
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}branch_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RestaurantProfileRowsTable createAlias(String alias) {
    return $RestaurantProfileRowsTable(attachedDatabase, alias);
  }
}

class RestaurantProfileRow extends DataClass
    implements Insertable<RestaurantProfileRow> {
  final int branchId;
  final String name;
  final String payloadJson;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const RestaurantProfileRow({
    required this.branchId,
    required this.name,
    required this.payloadJson,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['branch_id'] = Variable<int>(branchId);
    map['name'] = Variable<String>(name);
    map['payload_json'] = Variable<String>(payloadJson);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RestaurantProfileRowsCompanion toCompanion(bool nullToAbsent) {
    return RestaurantProfileRowsCompanion(
      branchId: Value(branchId),
      name: Value(name),
      payloadJson: Value(payloadJson),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory RestaurantProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RestaurantProfileRow(
      branchId: serializer.fromJson<int>(json['branchId']),
      name: serializer.fromJson<String>(json['name']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'branchId': serializer.toJson<int>(branchId),
      'name': serializer.toJson<String>(name),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RestaurantProfileRow copyWith({
    int? branchId,
    String? name,
    String? payloadJson,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => RestaurantProfileRow(
    branchId: branchId ?? this.branchId,
    name: name ?? this.name,
    payloadJson: payloadJson ?? this.payloadJson,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RestaurantProfileRow copyWithCompanion(RestaurantProfileRowsCompanion data) {
    return RestaurantProfileRow(
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      name: data.name.present ? data.name.value : this.name,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RestaurantProfileRow(')
          ..write('branchId: $branchId, ')
          ..write('name: $name, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    branchId,
    name,
    payloadJson,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RestaurantProfileRow &&
          other.branchId == this.branchId &&
          other.name == this.name &&
          other.payloadJson == this.payloadJson &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class RestaurantProfileRowsCompanion
    extends UpdateCompanion<RestaurantProfileRow> {
  final Value<int> branchId;
  final Value<String> name;
  final Value<String> payloadJson;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const RestaurantProfileRowsCompanion({
    this.branchId = const Value.absent(),
    this.name = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RestaurantProfileRowsCompanion.insert({
    this.branchId = const Value.absent(),
    required String name,
    required String payloadJson,
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<RestaurantProfileRow> custom({
    Expression<int>? branchId,
    Expression<String>? name,
    Expression<String>? payloadJson,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (branchId != null) 'branch_id': branchId,
      if (name != null) 'name': name,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RestaurantProfileRowsCompanion copyWith({
    Value<int>? branchId,
    Value<String>? name,
    Value<String>? payloadJson,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return RestaurantProfileRowsCompanion(
      branchId: branchId ?? this.branchId,
      name: name ?? this.name,
      payloadJson: payloadJson ?? this.payloadJson,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (branchId.present) {
      map['branch_id'] = Variable<int>(branchId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestaurantProfileRowsCompanion(')
          ..write('branchId: $branchId, ')
          ..write('name: $name, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RoleRowsTable extends RoleRows with TableInfo<$RoleRowsTable, RoleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usersCountMeta = const VerificationMeta(
    'usersCount',
  );
  @override
  late final GeneratedColumn<int> usersCount = GeneratedColumn<int>(
    'users_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _permissionsJsonMeta = const VerificationMeta(
    'permissionsJson',
  );
  @override
  late final GeneratedColumn<String> permissionsJson = GeneratedColumn<String>(
    'permissions_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    usersCount,
    permissionsJson,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'role_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('users_count')) {
      context.handle(
        _usersCountMeta,
        usersCount.isAcceptableOrUnknown(data['users_count']!, _usersCountMeta),
      );
    }
    if (data.containsKey('permissions_json')) {
      context.handle(
        _permissionsJsonMeta,
        permissionsJson.isAcceptableOrUnknown(
          data['permissions_json']!,
          _permissionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      usersCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}users_count'],
      )!,
      permissionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissions_json'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RoleRowsTable createAlias(String alias) {
    return $RoleRowsTable(attachedDatabase, alias);
  }
}

class RoleRow extends DataClass implements Insertable<RoleRow> {
  final int id;
  final String name;
  final int usersCount;
  final String? permissionsJson;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const RoleRow({
    required this.id,
    required this.name,
    required this.usersCount,
    this.permissionsJson,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['users_count'] = Variable<int>(usersCount);
    if (!nullToAbsent || permissionsJson != null) {
      map['permissions_json'] = Variable<String>(permissionsJson);
    }
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RoleRowsCompanion toCompanion(bool nullToAbsent) {
    return RoleRowsCompanion(
      id: Value(id),
      name: Value(name),
      usersCount: Value(usersCount),
      permissionsJson: permissionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(permissionsJson),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory RoleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoleRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      usersCount: serializer.fromJson<int>(json['usersCount']),
      permissionsJson: serializer.fromJson<String?>(json['permissionsJson']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'usersCount': serializer.toJson<int>(usersCount),
      'permissionsJson': serializer.toJson<String?>(permissionsJson),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RoleRow copyWith({
    int? id,
    String? name,
    int? usersCount,
    Value<String?> permissionsJson = const Value.absent(),
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => RoleRow(
    id: id ?? this.id,
    name: name ?? this.name,
    usersCount: usersCount ?? this.usersCount,
    permissionsJson: permissionsJson.present
        ? permissionsJson.value
        : this.permissionsJson,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RoleRow copyWithCompanion(RoleRowsCompanion data) {
    return RoleRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      usersCount: data.usersCount.present
          ? data.usersCount.value
          : this.usersCount,
      permissionsJson: data.permissionsJson.present
          ? data.permissionsJson.value
          : this.permissionsJson,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoleRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('usersCount: $usersCount, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    usersCount,
    permissionsJson,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoleRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.usersCount == this.usersCount &&
          other.permissionsJson == this.permissionsJson &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class RoleRowsCompanion extends UpdateCompanion<RoleRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> usersCount;
  final Value<String?> permissionsJson;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const RoleRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.usersCount = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RoleRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.usersCount = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<RoleRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? usersCount,
    Expression<String>? permissionsJson,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (usersCount != null) 'users_count': usersCount,
      if (permissionsJson != null) 'permissions_json': permissionsJson,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RoleRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? usersCount,
    Value<String?>? permissionsJson,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return RoleRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      usersCount: usersCount ?? this.usersCount,
      permissionsJson: permissionsJson ?? this.permissionsJson,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (usersCount.present) {
      map['users_count'] = Variable<int>(usersCount.value);
    }
    if (permissionsJson.present) {
      map['permissions_json'] = Variable<String>(permissionsJson.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoleRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('usersCount: $usersCount, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AreaRowsTable extends AreaRows with TableInfo<$AreaRowsTable, AreaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AreaRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'area_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AreaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AreaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AreaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AreaRowsTable createAlias(String alias) {
    return $AreaRowsTable(attachedDatabase, alias);
  }
}

class AreaRow extends DataClass implements Insertable<AreaRow> {
  final int id;
  final String name;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const AreaRow({
    required this.id,
    required this.name,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AreaRowsCompanion toCompanion(bool nullToAbsent) {
    return AreaRowsCompanion(
      id: Value(id),
      name: Value(name),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory AreaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AreaRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AreaRow copyWith({
    int? id,
    String? name,
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => AreaRow(
    id: id ?? this.id,
    name: name ?? this.name,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AreaRow copyWithCompanion(AreaRowsCompanion data) {
    return AreaRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AreaRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, deleted, pendingSync, lastError, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AreaRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class AreaRowsCompanion extends UpdateCompanion<AreaRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const AreaRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AreaRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<AreaRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AreaRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return AreaRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AreaRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TableRowsTable extends TableRows
    with TableInfo<$TableRowsTable, TableRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TableRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<int> areaId = GeneratedColumn<int>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seatsMeta = const VerificationMeta('seats');
  @override
  late final GeneratedColumn<int> seats = GeneratedColumn<int>(
    'seats',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    areaId,
    seats,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'table_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TableRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('seats')) {
      context.handle(
        _seatsMeta,
        seats.isAcceptableOrUnknown(data['seats']!, _seatsMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TableRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TableRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}area_id'],
      ),
      seats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seats'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TableRowsTable createAlias(String alias) {
    return $TableRowsTable(attachedDatabase, alias);
  }
}

class TableRow extends DataClass implements Insertable<TableRow> {
  final int id;
  final String code;
  final int? areaId;
  final int seats;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const TableRow({
    required this.id,
    required this.code,
    this.areaId,
    required this.seats,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<int>(areaId);
    }
    map['seats'] = Variable<int>(seats);
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TableRowsCompanion toCompanion(bool nullToAbsent) {
    return TableRowsCompanion(
      id: Value(id),
      code: Value(code),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      seats: Value(seats),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory TableRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TableRow(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      areaId: serializer.fromJson<int?>(json['areaId']),
      seats: serializer.fromJson<int>(json['seats']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'areaId': serializer.toJson<int?>(areaId),
      'seats': serializer.toJson<int>(seats),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TableRow copyWith({
    int? id,
    String? code,
    Value<int?> areaId = const Value.absent(),
    int? seats,
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => TableRow(
    id: id ?? this.id,
    code: code ?? this.code,
    areaId: areaId.present ? areaId.value : this.areaId,
    seats: seats ?? this.seats,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TableRow copyWithCompanion(TableRowsCompanion data) {
    return TableRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      seats: data.seats.present ? data.seats.value : this.seats,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TableRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('areaId: $areaId, ')
          ..write('seats: $seats, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    areaId,
    seats,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TableRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.areaId == this.areaId &&
          other.seats == this.seats &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class TableRowsCompanion extends UpdateCompanion<TableRow> {
  final Value<int> id;
  final Value<String> code;
  final Value<int?> areaId;
  final Value<int> seats;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const TableRowsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.areaId = const Value.absent(),
    this.seats = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TableRowsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    this.areaId = const Value.absent(),
    this.seats = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : code = Value(code),
       updatedAt = Value(updatedAt);
  static Insertable<TableRow> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<int>? areaId,
    Expression<int>? seats,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (areaId != null) 'area_id': areaId,
      if (seats != null) 'seats': seats,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TableRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<int?>? areaId,
    Value<int>? seats,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return TableRowsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      areaId: areaId ?? this.areaId,
      seats: seats ?? this.seats,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<int>(areaId.value);
    }
    if (seats.present) {
      map['seats'] = Variable<int>(seats.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TableRowsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('areaId: $areaId, ')
          ..write('seats: $seats, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $OrderTypeRowsTable extends OrderTypeRows
    with TableInfo<$OrderTypeRowsTable, OrderTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderTypeRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, slug, name, type, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_type_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OrderTypeRowsTable createAlias(String alias) {
    return $OrderTypeRowsTable(attachedDatabase, alias);
  }
}

class OrderTypeRow extends DataClass implements Insertable<OrderTypeRow> {
  final int id;
  final String slug;
  final String name;
  final String? type;
  final DateTime updatedAt;
  const OrderTypeRow({
    required this.id,
    required this.slug,
    required this.name,
    this.type,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OrderTypeRowsCompanion toCompanion(bool nullToAbsent) {
    return OrderTypeRowsCompanion(
      id: Value(id),
      slug: Value(slug),
      name: Value(name),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      updatedAt: Value(updatedAt),
    );
  }

  factory OrderTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderTypeRow(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String?>(json['type']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String?>(type),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OrderTypeRow copyWith({
    int? id,
    String? slug,
    String? name,
    Value<String?> type = const Value.absent(),
    DateTime? updatedAt,
  }) => OrderTypeRow(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    type: type.present ? type.value : this.type,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OrderTypeRow copyWithCompanion(OrderTypeRowsCompanion data) {
    return OrderTypeRow(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderTypeRow(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, slug, name, type, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderTypeRow &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.type == this.type &&
          other.updatedAt == this.updatedAt);
}

class OrderTypeRowsCompanion extends UpdateCompanion<OrderTypeRow> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> name;
  final Value<String?> type;
  final Value<DateTime> updatedAt;
  const OrderTypeRowsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  OrderTypeRowsCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String name,
    this.type = const Value.absent(),
    required DateTime updatedAt,
  }) : slug = Value(slug),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<OrderTypeRow> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? type,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  OrderTypeRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<String>? name,
    Value<String?>? type,
    Value<DateTime>? updatedAt,
  }) {
    return OrderTypeRowsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      type: type ?? this.type,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderTypeRowsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $KitchenRowsTable extends KitchenRows
    with TableInfo<$KitchenRowsTable, KitchenRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KitchenRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _printerIdMeta = const VerificationMeta(
    'printerId',
  );
  @override
  late final GeneratedColumn<int> printerId = GeneratedColumn<int>(
    'printer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isDefault,
    printerId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kitchen_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<KitchenRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('printer_id')) {
      context.handle(
        _printerIdMeta,
        printerId.isAcceptableOrUnknown(data['printer_id']!, _printerIdMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KitchenRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KitchenRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      printerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}printer_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KitchenRowsTable createAlias(String alias) {
    return $KitchenRowsTable(attachedDatabase, alias);
  }
}

class KitchenRow extends DataClass implements Insertable<KitchenRow> {
  final int id;
  final String name;
  final bool isDefault;
  final int? printerId;
  final DateTime updatedAt;
  const KitchenRow({
    required this.id,
    required this.name,
    required this.isDefault,
    this.printerId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || printerId != null) {
      map['printer_id'] = Variable<int>(printerId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  KitchenRowsCompanion toCompanion(bool nullToAbsent) {
    return KitchenRowsCompanion(
      id: Value(id),
      name: Value(name),
      isDefault: Value(isDefault),
      printerId: printerId == null && nullToAbsent
          ? const Value.absent()
          : Value(printerId),
      updatedAt: Value(updatedAt),
    );
  }

  factory KitchenRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KitchenRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      printerId: serializer.fromJson<int?>(json['printerId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isDefault': serializer.toJson<bool>(isDefault),
      'printerId': serializer.toJson<int?>(printerId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  KitchenRow copyWith({
    int? id,
    String? name,
    bool? isDefault,
    Value<int?> printerId = const Value.absent(),
    DateTime? updatedAt,
  }) => KitchenRow(
    id: id ?? this.id,
    name: name ?? this.name,
    isDefault: isDefault ?? this.isDefault,
    printerId: printerId.present ? printerId.value : this.printerId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  KitchenRow copyWithCompanion(KitchenRowsCompanion data) {
    return KitchenRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      printerId: data.printerId.present ? data.printerId.value : this.printerId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KitchenRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault, ')
          ..write('printerId: $printerId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isDefault, printerId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KitchenRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.isDefault == this.isDefault &&
          other.printerId == this.printerId &&
          other.updatedAt == this.updatedAt);
}

class KitchenRowsCompanion extends UpdateCompanion<KitchenRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isDefault;
  final Value<int?> printerId;
  final Value<DateTime> updatedAt;
  const KitchenRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.printerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  KitchenRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.isDefault = const Value.absent(),
    this.printerId = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<KitchenRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isDefault,
    Expression<int>? printerId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isDefault != null) 'is_default': isDefault,
      if (printerId != null) 'printer_id': printerId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  KitchenRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isDefault,
    Value<int?>? printerId,
    Value<DateTime>? updatedAt,
  }) {
    return KitchenRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      printerId: printerId ?? this.printerId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (printerId.present) {
      map['printer_id'] = Variable<int>(printerId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KitchenRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault, ')
          ..write('printerId: $printerId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DeliverySettingsRowsTable extends DeliverySettingsRows
    with TableInfo<$DeliverySettingsRowsTable, DeliverySettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeliverySettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<int> branchId = GeneratedColumn<int>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feeTypeMeta = const VerificationMeta(
    'feeType',
  );
  @override
  late final GeneratedColumn<String> feeType = GeneratedColumn<String>(
    'fee_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fixed'),
  );
  static const VerificationMeta _fixedFeeMinorMeta = const VerificationMeta(
    'fixedFeeMinor',
  );
  @override
  late final GeneratedColumn<int> fixedFeeMinor = GeneratedColumn<int>(
    'fixed_fee_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _perDistanceRateMinorMeta =
      const VerificationMeta('perDistanceRateMinor');
  @override
  late final GeneratedColumn<int> perDistanceRateMinor = GeneratedColumn<int>(
    'per_distance_rate_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('km'),
  );
  static const VerificationMeta _freeOverMinorMeta = const VerificationMeta(
    'freeOverMinor',
  );
  @override
  late final GeneratedColumn<int> freeOverMinor = GeneratedColumn<int>(
    'free_over_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tiersJsonMeta = const VerificationMeta(
    'tiersJson',
  );
  @override
  late final GeneratedColumn<String> tiersJson = GeneratedColumn<String>(
    'tiers_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    branchId,
    feeType,
    fixedFeeMinor,
    perDistanceRateMinor,
    unit,
    freeOverMinor,
    tiersJson,
    enabled,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'delivery_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliverySettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('fee_type')) {
      context.handle(
        _feeTypeMeta,
        feeType.isAcceptableOrUnknown(data['fee_type']!, _feeTypeMeta),
      );
    }
    if (data.containsKey('fixed_fee_minor')) {
      context.handle(
        _fixedFeeMinorMeta,
        fixedFeeMinor.isAcceptableOrUnknown(
          data['fixed_fee_minor']!,
          _fixedFeeMinorMeta,
        ),
      );
    }
    if (data.containsKey('per_distance_rate_minor')) {
      context.handle(
        _perDistanceRateMinorMeta,
        perDistanceRateMinor.isAcceptableOrUnknown(
          data['per_distance_rate_minor']!,
          _perDistanceRateMinorMeta,
        ),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('free_over_minor')) {
      context.handle(
        _freeOverMinorMeta,
        freeOverMinor.isAcceptableOrUnknown(
          data['free_over_minor']!,
          _freeOverMinorMeta,
        ),
      );
    }
    if (data.containsKey('tiers_json')) {
      context.handle(
        _tiersJsonMeta,
        tiersJson.isAcceptableOrUnknown(data['tiers_json']!, _tiersJsonMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {branchId};
  @override
  DeliverySettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliverySettingsRow(
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}branch_id'],
      )!,
      feeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fee_type'],
      )!,
      fixedFeeMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_fee_minor'],
      )!,
      perDistanceRateMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}per_distance_rate_minor'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      freeOverMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_over_minor'],
      ),
      tiersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tiers_json'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DeliverySettingsRowsTable createAlias(String alias) {
    return $DeliverySettingsRowsTable(attachedDatabase, alias);
  }
}

class DeliverySettingsRow extends DataClass
    implements Insertable<DeliverySettingsRow> {
  final int branchId;
  final String feeType;
  final int fixedFeeMinor;
  final int perDistanceRateMinor;
  final String unit;
  final int? freeOverMinor;
  final String? tiersJson;
  final bool enabled;
  final DateTime updatedAt;
  const DeliverySettingsRow({
    required this.branchId,
    required this.feeType,
    required this.fixedFeeMinor,
    required this.perDistanceRateMinor,
    required this.unit,
    this.freeOverMinor,
    this.tiersJson,
    required this.enabled,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['branch_id'] = Variable<int>(branchId);
    map['fee_type'] = Variable<String>(feeType);
    map['fixed_fee_minor'] = Variable<int>(fixedFeeMinor);
    map['per_distance_rate_minor'] = Variable<int>(perDistanceRateMinor);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || freeOverMinor != null) {
      map['free_over_minor'] = Variable<int>(freeOverMinor);
    }
    if (!nullToAbsent || tiersJson != null) {
      map['tiers_json'] = Variable<String>(tiersJson);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DeliverySettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return DeliverySettingsRowsCompanion(
      branchId: Value(branchId),
      feeType: Value(feeType),
      fixedFeeMinor: Value(fixedFeeMinor),
      perDistanceRateMinor: Value(perDistanceRateMinor),
      unit: Value(unit),
      freeOverMinor: freeOverMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(freeOverMinor),
      tiersJson: tiersJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tiersJson),
      enabled: Value(enabled),
      updatedAt: Value(updatedAt),
    );
  }

  factory DeliverySettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliverySettingsRow(
      branchId: serializer.fromJson<int>(json['branchId']),
      feeType: serializer.fromJson<String>(json['feeType']),
      fixedFeeMinor: serializer.fromJson<int>(json['fixedFeeMinor']),
      perDistanceRateMinor: serializer.fromJson<int>(
        json['perDistanceRateMinor'],
      ),
      unit: serializer.fromJson<String>(json['unit']),
      freeOverMinor: serializer.fromJson<int?>(json['freeOverMinor']),
      tiersJson: serializer.fromJson<String?>(json['tiersJson']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'branchId': serializer.toJson<int>(branchId),
      'feeType': serializer.toJson<String>(feeType),
      'fixedFeeMinor': serializer.toJson<int>(fixedFeeMinor),
      'perDistanceRateMinor': serializer.toJson<int>(perDistanceRateMinor),
      'unit': serializer.toJson<String>(unit),
      'freeOverMinor': serializer.toJson<int?>(freeOverMinor),
      'tiersJson': serializer.toJson<String?>(tiersJson),
      'enabled': serializer.toJson<bool>(enabled),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DeliverySettingsRow copyWith({
    int? branchId,
    String? feeType,
    int? fixedFeeMinor,
    int? perDistanceRateMinor,
    String? unit,
    Value<int?> freeOverMinor = const Value.absent(),
    Value<String?> tiersJson = const Value.absent(),
    bool? enabled,
    DateTime? updatedAt,
  }) => DeliverySettingsRow(
    branchId: branchId ?? this.branchId,
    feeType: feeType ?? this.feeType,
    fixedFeeMinor: fixedFeeMinor ?? this.fixedFeeMinor,
    perDistanceRateMinor: perDistanceRateMinor ?? this.perDistanceRateMinor,
    unit: unit ?? this.unit,
    freeOverMinor: freeOverMinor.present
        ? freeOverMinor.value
        : this.freeOverMinor,
    tiersJson: tiersJson.present ? tiersJson.value : this.tiersJson,
    enabled: enabled ?? this.enabled,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DeliverySettingsRow copyWithCompanion(DeliverySettingsRowsCompanion data) {
    return DeliverySettingsRow(
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      feeType: data.feeType.present ? data.feeType.value : this.feeType,
      fixedFeeMinor: data.fixedFeeMinor.present
          ? data.fixedFeeMinor.value
          : this.fixedFeeMinor,
      perDistanceRateMinor: data.perDistanceRateMinor.present
          ? data.perDistanceRateMinor.value
          : this.perDistanceRateMinor,
      unit: data.unit.present ? data.unit.value : this.unit,
      freeOverMinor: data.freeOverMinor.present
          ? data.freeOverMinor.value
          : this.freeOverMinor,
      tiersJson: data.tiersJson.present ? data.tiersJson.value : this.tiersJson,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliverySettingsRow(')
          ..write('branchId: $branchId, ')
          ..write('feeType: $feeType, ')
          ..write('fixedFeeMinor: $fixedFeeMinor, ')
          ..write('perDistanceRateMinor: $perDistanceRateMinor, ')
          ..write('unit: $unit, ')
          ..write('freeOverMinor: $freeOverMinor, ')
          ..write('tiersJson: $tiersJson, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    branchId,
    feeType,
    fixedFeeMinor,
    perDistanceRateMinor,
    unit,
    freeOverMinor,
    tiersJson,
    enabled,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliverySettingsRow &&
          other.branchId == this.branchId &&
          other.feeType == this.feeType &&
          other.fixedFeeMinor == this.fixedFeeMinor &&
          other.perDistanceRateMinor == this.perDistanceRateMinor &&
          other.unit == this.unit &&
          other.freeOverMinor == this.freeOverMinor &&
          other.tiersJson == this.tiersJson &&
          other.enabled == this.enabled &&
          other.updatedAt == this.updatedAt);
}

class DeliverySettingsRowsCompanion
    extends UpdateCompanion<DeliverySettingsRow> {
  final Value<int> branchId;
  final Value<String> feeType;
  final Value<int> fixedFeeMinor;
  final Value<int> perDistanceRateMinor;
  final Value<String> unit;
  final Value<int?> freeOverMinor;
  final Value<String?> tiersJson;
  final Value<bool> enabled;
  final Value<DateTime> updatedAt;
  const DeliverySettingsRowsCompanion({
    this.branchId = const Value.absent(),
    this.feeType = const Value.absent(),
    this.fixedFeeMinor = const Value.absent(),
    this.perDistanceRateMinor = const Value.absent(),
    this.unit = const Value.absent(),
    this.freeOverMinor = const Value.absent(),
    this.tiersJson = const Value.absent(),
    this.enabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DeliverySettingsRowsCompanion.insert({
    this.branchId = const Value.absent(),
    this.feeType = const Value.absent(),
    this.fixedFeeMinor = const Value.absent(),
    this.perDistanceRateMinor = const Value.absent(),
    this.unit = const Value.absent(),
    this.freeOverMinor = const Value.absent(),
    this.tiersJson = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<DeliverySettingsRow> custom({
    Expression<int>? branchId,
    Expression<String>? feeType,
    Expression<int>? fixedFeeMinor,
    Expression<int>? perDistanceRateMinor,
    Expression<String>? unit,
    Expression<int>? freeOverMinor,
    Expression<String>? tiersJson,
    Expression<bool>? enabled,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (branchId != null) 'branch_id': branchId,
      if (feeType != null) 'fee_type': feeType,
      if (fixedFeeMinor != null) 'fixed_fee_minor': fixedFeeMinor,
      if (perDistanceRateMinor != null)
        'per_distance_rate_minor': perDistanceRateMinor,
      if (unit != null) 'unit': unit,
      if (freeOverMinor != null) 'free_over_minor': freeOverMinor,
      if (tiersJson != null) 'tiers_json': tiersJson,
      if (enabled != null) 'enabled': enabled,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DeliverySettingsRowsCompanion copyWith({
    Value<int>? branchId,
    Value<String>? feeType,
    Value<int>? fixedFeeMinor,
    Value<int>? perDistanceRateMinor,
    Value<String>? unit,
    Value<int?>? freeOverMinor,
    Value<String?>? tiersJson,
    Value<bool>? enabled,
    Value<DateTime>? updatedAt,
  }) {
    return DeliverySettingsRowsCompanion(
      branchId: branchId ?? this.branchId,
      feeType: feeType ?? this.feeType,
      fixedFeeMinor: fixedFeeMinor ?? this.fixedFeeMinor,
      perDistanceRateMinor: perDistanceRateMinor ?? this.perDistanceRateMinor,
      unit: unit ?? this.unit,
      freeOverMinor: freeOverMinor ?? this.freeOverMinor,
      tiersJson: tiersJson ?? this.tiersJson,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (branchId.present) {
      map['branch_id'] = Variable<int>(branchId.value);
    }
    if (feeType.present) {
      map['fee_type'] = Variable<String>(feeType.value);
    }
    if (fixedFeeMinor.present) {
      map['fixed_fee_minor'] = Variable<int>(fixedFeeMinor.value);
    }
    if (perDistanceRateMinor.present) {
      map['per_distance_rate_minor'] = Variable<int>(
        perDistanceRateMinor.value,
      );
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (freeOverMinor.present) {
      map['free_over_minor'] = Variable<int>(freeOverMinor.value);
    }
    if (tiersJson.present) {
      map['tiers_json'] = Variable<String>(tiersJson.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliverySettingsRowsCompanion(')
          ..write('branchId: $branchId, ')
          ..write('feeType: $feeType, ')
          ..write('fixedFeeMinor: $fixedFeeMinor, ')
          ..write('perDistanceRateMinor: $perDistanceRateMinor, ')
          ..write('unit: $unit, ')
          ..write('freeOverMinor: $freeOverMinor, ')
          ..write('tiersJson: $tiersJson, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PaymentMethodRowsTable extends PaymentMethodRows
    with TableInfo<$PaymentMethodRowsTable, PaymentMethodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentMethodRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDueMeta = const VerificationMeta('isDue');
  @override
  late final GeneratedColumn<bool> isDue = GeneratedColumn<bool>(
    'is_due',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_due" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _rawJsonMeta = const VerificationMeta(
    'rawJson',
  );
  @override
  late final GeneratedColumn<String> rawJson = GeneratedColumn<String>(
    'raw_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    key,
    isDue,
    rawJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_method_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentMethodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    }
    if (data.containsKey('is_due')) {
      context.handle(
        _isDueMeta,
        isDue.isAcceptableOrUnknown(data['is_due']!, _isDueMeta),
      );
    }
    if (data.containsKey('raw_json')) {
      context.handle(
        _rawJsonMeta,
        rawJson.isAcceptableOrUnknown(data['raw_json']!, _rawJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rawJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentMethodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentMethodRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      ),
      isDue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_due'],
      )!,
      rawJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PaymentMethodRowsTable createAlias(String alias) {
    return $PaymentMethodRowsTable(attachedDatabase, alias);
  }
}

class PaymentMethodRow extends DataClass
    implements Insertable<PaymentMethodRow> {
  final int id;
  final String name;
  final String? key;
  final bool isDue;
  final String rawJson;
  final DateTime updatedAt;
  const PaymentMethodRow({
    required this.id,
    required this.name,
    this.key,
    required this.isDue,
    required this.rawJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || key != null) {
      map['key'] = Variable<String>(key);
    }
    map['is_due'] = Variable<bool>(isDue);
    map['raw_json'] = Variable<String>(rawJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PaymentMethodRowsCompanion toCompanion(bool nullToAbsent) {
    return PaymentMethodRowsCompanion(
      id: Value(id),
      name: Value(name),
      key: key == null && nullToAbsent ? const Value.absent() : Value(key),
      isDue: Value(isDue),
      rawJson: Value(rawJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory PaymentMethodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentMethodRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      key: serializer.fromJson<String?>(json['key']),
      isDue: serializer.fromJson<bool>(json['isDue']),
      rawJson: serializer.fromJson<String>(json['rawJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'key': serializer.toJson<String?>(key),
      'isDue': serializer.toJson<bool>(isDue),
      'rawJson': serializer.toJson<String>(rawJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PaymentMethodRow copyWith({
    int? id,
    String? name,
    Value<String?> key = const Value.absent(),
    bool? isDue,
    String? rawJson,
    DateTime? updatedAt,
  }) => PaymentMethodRow(
    id: id ?? this.id,
    name: name ?? this.name,
    key: key.present ? key.value : this.key,
    isDue: isDue ?? this.isDue,
    rawJson: rawJson ?? this.rawJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PaymentMethodRow copyWithCompanion(PaymentMethodRowsCompanion data) {
    return PaymentMethodRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      key: data.key.present ? data.key.value : this.key,
      isDue: data.isDue.present ? data.isDue.value : this.isDue,
      rawJson: data.rawJson.present ? data.rawJson.value : this.rawJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentMethodRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('key: $key, ')
          ..write('isDue: $isDue, ')
          ..write('rawJson: $rawJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, key, isDue, rawJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentMethodRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.key == this.key &&
          other.isDue == this.isDue &&
          other.rawJson == this.rawJson &&
          other.updatedAt == this.updatedAt);
}

class PaymentMethodRowsCompanion extends UpdateCompanion<PaymentMethodRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> key;
  final Value<bool> isDue;
  final Value<String> rawJson;
  final Value<DateTime> updatedAt;
  const PaymentMethodRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.key = const Value.absent(),
    this.isDue = const Value.absent(),
    this.rawJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PaymentMethodRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.key = const Value.absent(),
    this.isDue = const Value.absent(),
    required String rawJson,
    required DateTime updatedAt,
  }) : name = Value(name),
       rawJson = Value(rawJson),
       updatedAt = Value(updatedAt);
  static Insertable<PaymentMethodRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? key,
    Expression<bool>? isDue,
    Expression<String>? rawJson,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (key != null) 'key': key,
      if (isDue != null) 'is_due': isDue,
      if (rawJson != null) 'raw_json': rawJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PaymentMethodRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? key,
    Value<bool>? isDue,
    Value<String>? rawJson,
    Value<DateTime>? updatedAt,
  }) {
    return PaymentMethodRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      key: key ?? this.key,
      isDue: isDue ?? this.isDue,
      rawJson: rawJson ?? this.rawJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (isDue.present) {
      map['is_due'] = Variable<bool>(isDue.value);
    }
    if (rawJson.present) {
      map['raw_json'] = Variable<String>(rawJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentMethodRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('key: $key, ')
          ..write('isDue: $isDue, ')
          ..write('rawJson: $rawJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PrinterRowsTable extends PrinterRows
    with TableInfo<$PrinterRowsTable, PrinterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrinterRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paperMeta = const VerificationMeta('paper');
  @override
  late final GeneratedColumn<String> paper = GeneratedColumn<String>(
    'paper',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('thermal80mm'),
  );
  static const VerificationMeta _kitchenIdsJsonMeta = const VerificationMeta(
    'kitchenIdsJson',
  );
  @override
  late final GeneratedColumn<String> kitchenIdsJson = GeneratedColumn<String>(
    'kitchen_ids_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _opensDrawerMeta = const VerificationMeta(
    'opensDrawer',
  );
  @override
  late final GeneratedColumn<bool> opensDrawer = GeneratedColumn<bool>(
    'opens_drawer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("opens_drawer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    paper,
    kitchenIdsJson,
    isDefault,
    isActive,
    opensDrawer,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'printer_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrinterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('paper')) {
      context.handle(
        _paperMeta,
        paper.isAcceptableOrUnknown(data['paper']!, _paperMeta),
      );
    }
    if (data.containsKey('kitchen_ids_json')) {
      context.handle(
        _kitchenIdsJsonMeta,
        kitchenIdsJson.isAcceptableOrUnknown(
          data['kitchen_ids_json']!,
          _kitchenIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('opens_drawer')) {
      context.handle(
        _opensDrawerMeta,
        opensDrawer.isAcceptableOrUnknown(
          data['opens_drawer']!,
          _opensDrawerMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrinterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrinterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      paper: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paper'],
      )!,
      kitchenIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kitchen_ids_json'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      opensDrawer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}opens_drawer'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PrinterRowsTable createAlias(String alias) {
    return $PrinterRowsTable(attachedDatabase, alias);
  }
}

class PrinterRow extends DataClass implements Insertable<PrinterRow> {
  final int id;
  final String name;
  final String paper;
  final String? kitchenIdsJson;
  final bool isDefault;
  final bool isActive;
  final bool opensDrawer;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const PrinterRow({
    required this.id,
    required this.name,
    required this.paper,
    this.kitchenIdsJson,
    required this.isDefault,
    required this.isActive,
    required this.opensDrawer,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['paper'] = Variable<String>(paper);
    if (!nullToAbsent || kitchenIdsJson != null) {
      map['kitchen_ids_json'] = Variable<String>(kitchenIdsJson);
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['is_active'] = Variable<bool>(isActive);
    map['opens_drawer'] = Variable<bool>(opensDrawer);
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PrinterRowsCompanion toCompanion(bool nullToAbsent) {
    return PrinterRowsCompanion(
      id: Value(id),
      name: Value(name),
      paper: Value(paper),
      kitchenIdsJson: kitchenIdsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(kitchenIdsJson),
      isDefault: Value(isDefault),
      isActive: Value(isActive),
      opensDrawer: Value(opensDrawer),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory PrinterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrinterRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      paper: serializer.fromJson<String>(json['paper']),
      kitchenIdsJson: serializer.fromJson<String?>(json['kitchenIdsJson']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      opensDrawer: serializer.fromJson<bool>(json['opensDrawer']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'paper': serializer.toJson<String>(paper),
      'kitchenIdsJson': serializer.toJson<String?>(kitchenIdsJson),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isActive': serializer.toJson<bool>(isActive),
      'opensDrawer': serializer.toJson<bool>(opensDrawer),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PrinterRow copyWith({
    int? id,
    String? name,
    String? paper,
    Value<String?> kitchenIdsJson = const Value.absent(),
    bool? isDefault,
    bool? isActive,
    bool? opensDrawer,
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => PrinterRow(
    id: id ?? this.id,
    name: name ?? this.name,
    paper: paper ?? this.paper,
    kitchenIdsJson: kitchenIdsJson.present
        ? kitchenIdsJson.value
        : this.kitchenIdsJson,
    isDefault: isDefault ?? this.isDefault,
    isActive: isActive ?? this.isActive,
    opensDrawer: opensDrawer ?? this.opensDrawer,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PrinterRow copyWithCompanion(PrinterRowsCompanion data) {
    return PrinterRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      paper: data.paper.present ? data.paper.value : this.paper,
      kitchenIdsJson: data.kitchenIdsJson.present
          ? data.kitchenIdsJson.value
          : this.kitchenIdsJson,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      opensDrawer: data.opensDrawer.present
          ? data.opensDrawer.value
          : this.opensDrawer,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrinterRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('paper: $paper, ')
          ..write('kitchenIdsJson: $kitchenIdsJson, ')
          ..write('isDefault: $isDefault, ')
          ..write('isActive: $isActive, ')
          ..write('opensDrawer: $opensDrawer, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    paper,
    kitchenIdsJson,
    isDefault,
    isActive,
    opensDrawer,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrinterRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.paper == this.paper &&
          other.kitchenIdsJson == this.kitchenIdsJson &&
          other.isDefault == this.isDefault &&
          other.isActive == this.isActive &&
          other.opensDrawer == this.opensDrawer &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class PrinterRowsCompanion extends UpdateCompanion<PrinterRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> paper;
  final Value<String?> kitchenIdsJson;
  final Value<bool> isDefault;
  final Value<bool> isActive;
  final Value<bool> opensDrawer;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const PrinterRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.paper = const Value.absent(),
    this.kitchenIdsJson = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isActive = const Value.absent(),
    this.opensDrawer = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PrinterRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.paper = const Value.absent(),
    this.kitchenIdsJson = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isActive = const Value.absent(),
    this.opensDrawer = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<PrinterRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? paper,
    Expression<String>? kitchenIdsJson,
    Expression<bool>? isDefault,
    Expression<bool>? isActive,
    Expression<bool>? opensDrawer,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (paper != null) 'paper': paper,
      if (kitchenIdsJson != null) 'kitchen_ids_json': kitchenIdsJson,
      if (isDefault != null) 'is_default': isDefault,
      if (isActive != null) 'is_active': isActive,
      if (opensDrawer != null) 'opens_drawer': opensDrawer,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PrinterRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? paper,
    Value<String?>? kitchenIdsJson,
    Value<bool>? isDefault,
    Value<bool>? isActive,
    Value<bool>? opensDrawer,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return PrinterRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      paper: paper ?? this.paper,
      kitchenIdsJson: kitchenIdsJson ?? this.kitchenIdsJson,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      opensDrawer: opensDrawer ?? this.opensDrawer,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (paper.present) {
      map['paper'] = Variable<String>(paper.value);
    }
    if (kitchenIdsJson.present) {
      map['kitchen_ids_json'] = Variable<String>(kitchenIdsJson.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (opensDrawer.present) {
      map['opens_drawer'] = Variable<bool>(opensDrawer.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrinterRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('paper: $paper, ')
          ..write('kitchenIdsJson: $kitchenIdsJson, ')
          ..write('isDefault: $isDefault, ')
          ..write('isActive: $isActive, ')
          ..write('opensDrawer: $opensDrawer, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StaffRowsTable extends StaffRows
    with TableInfo<$StaffRowsTable, StaffRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<int> branchId = GeneratedColumn<int>(
    'branch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleNameMeta = const VerificationMeta(
    'roleName',
  );
  @override
  late final GeneratedColumn<String> roleName = GeneratedColumn<String>(
    'role_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleIdMeta = const VerificationMeta('roleId');
  @override
  late final GeneratedColumn<int> roleId = GeneratedColumn<int>(
    'role_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasPinMeta = const VerificationMeta('hasPin');
  @override
  late final GeneratedColumn<bool> hasPin = GeneratedColumn<bool>(
    'has_pin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_pin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _permissionsJsonMeta = const VerificationMeta(
    'permissionsJson',
  );
  @override
  late final GeneratedColumn<String> permissionsJson = GeneratedColumn<String>(
    'permissions_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    email,
    branchId,
    roleName,
    roleId,
    phone,
    hasPin,
    permissionsJson,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staff_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('role_name')) {
      context.handle(
        _roleNameMeta,
        roleName.isAcceptableOrUnknown(data['role_name']!, _roleNameMeta),
      );
    }
    if (data.containsKey('role_id')) {
      context.handle(
        _roleIdMeta,
        roleId.isAcceptableOrUnknown(data['role_id']!, _roleIdMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('has_pin')) {
      context.handle(
        _hasPinMeta,
        hasPin.isAcceptableOrUnknown(data['has_pin']!, _hasPinMeta),
      );
    }
    if (data.containsKey('permissions_json')) {
      context.handle(
        _permissionsJsonMeta,
        permissionsJson.isAcceptableOrUnknown(
          data['permissions_json']!,
          _permissionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StaffRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}branch_id'],
      ),
      roleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_name'],
      ),
      roleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}role_id'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      hasPin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_pin'],
      )!,
      permissionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissions_json'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StaffRowsTable createAlias(String alias) {
    return $StaffRowsTable(attachedDatabase, alias);
  }
}

class StaffRow extends DataClass implements Insertable<StaffRow> {
  final int id;
  final String name;
  final String? email;
  final int? branchId;
  final String? roleName;
  final int? roleId;
  final String? phone;
  final bool hasPin;
  final String? permissionsJson;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const StaffRow({
    required this.id,
    required this.name,
    this.email,
    this.branchId,
    this.roleName,
    this.roleId,
    this.phone,
    required this.hasPin,
    this.permissionsJson,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || branchId != null) {
      map['branch_id'] = Variable<int>(branchId);
    }
    if (!nullToAbsent || roleName != null) {
      map['role_name'] = Variable<String>(roleName);
    }
    if (!nullToAbsent || roleId != null) {
      map['role_id'] = Variable<int>(roleId);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['has_pin'] = Variable<bool>(hasPin);
    if (!nullToAbsent || permissionsJson != null) {
      map['permissions_json'] = Variable<String>(permissionsJson);
    }
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StaffRowsCompanion toCompanion(bool nullToAbsent) {
    return StaffRowsCompanion(
      id: Value(id),
      name: Value(name),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      branchId: branchId == null && nullToAbsent
          ? const Value.absent()
          : Value(branchId),
      roleName: roleName == null && nullToAbsent
          ? const Value.absent()
          : Value(roleName),
      roleId: roleId == null && nullToAbsent
          ? const Value.absent()
          : Value(roleId),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      hasPin: Value(hasPin),
      permissionsJson: permissionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(permissionsJson),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory StaffRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String?>(json['email']),
      branchId: serializer.fromJson<int?>(json['branchId']),
      roleName: serializer.fromJson<String?>(json['roleName']),
      roleId: serializer.fromJson<int?>(json['roleId']),
      phone: serializer.fromJson<String?>(json['phone']),
      hasPin: serializer.fromJson<bool>(json['hasPin']),
      permissionsJson: serializer.fromJson<String?>(json['permissionsJson']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String?>(email),
      'branchId': serializer.toJson<int?>(branchId),
      'roleName': serializer.toJson<String?>(roleName),
      'roleId': serializer.toJson<int?>(roleId),
      'phone': serializer.toJson<String?>(phone),
      'hasPin': serializer.toJson<bool>(hasPin),
      'permissionsJson': serializer.toJson<String?>(permissionsJson),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StaffRow copyWith({
    int? id,
    String? name,
    Value<String?> email = const Value.absent(),
    Value<int?> branchId = const Value.absent(),
    Value<String?> roleName = const Value.absent(),
    Value<int?> roleId = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    bool? hasPin,
    Value<String?> permissionsJson = const Value.absent(),
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => StaffRow(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email.present ? email.value : this.email,
    branchId: branchId.present ? branchId.value : this.branchId,
    roleName: roleName.present ? roleName.value : this.roleName,
    roleId: roleId.present ? roleId.value : this.roleId,
    phone: phone.present ? phone.value : this.phone,
    hasPin: hasPin ?? this.hasPin,
    permissionsJson: permissionsJson.present
        ? permissionsJson.value
        : this.permissionsJson,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StaffRow copyWithCompanion(StaffRowsCompanion data) {
    return StaffRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      roleName: data.roleName.present ? data.roleName.value : this.roleName,
      roleId: data.roleId.present ? data.roleId.value : this.roleId,
      phone: data.phone.present ? data.phone.value : this.phone,
      hasPin: data.hasPin.present ? data.hasPin.value : this.hasPin,
      permissionsJson: data.permissionsJson.present
          ? data.permissionsJson.value
          : this.permissionsJson,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('branchId: $branchId, ')
          ..write('roleName: $roleName, ')
          ..write('roleId: $roleId, ')
          ..write('phone: $phone, ')
          ..write('hasPin: $hasPin, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    branchId,
    roleName,
    roleId,
    phone,
    hasPin,
    permissionsJson,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.branchId == this.branchId &&
          other.roleName == this.roleName &&
          other.roleId == this.roleId &&
          other.phone == this.phone &&
          other.hasPin == this.hasPin &&
          other.permissionsJson == this.permissionsJson &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class StaffRowsCompanion extends UpdateCompanion<StaffRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> email;
  final Value<int?> branchId;
  final Value<String?> roleName;
  final Value<int?> roleId;
  final Value<String?> phone;
  final Value<bool> hasPin;
  final Value<String?> permissionsJson;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const StaffRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.branchId = const Value.absent(),
    this.roleName = const Value.absent(),
    this.roleId = const Value.absent(),
    this.phone = const Value.absent(),
    this.hasPin = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StaffRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.email = const Value.absent(),
    this.branchId = const Value.absent(),
    this.roleName = const Value.absent(),
    this.roleId = const Value.absent(),
    this.phone = const Value.absent(),
    this.hasPin = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<StaffRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<int>? branchId,
    Expression<String>? roleName,
    Expression<int>? roleId,
    Expression<String>? phone,
    Expression<bool>? hasPin,
    Expression<String>? permissionsJson,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (branchId != null) 'branch_id': branchId,
      if (roleName != null) 'role_name': roleName,
      if (roleId != null) 'role_id': roleId,
      if (phone != null) 'phone': phone,
      if (hasPin != null) 'has_pin': hasPin,
      if (permissionsJson != null) 'permissions_json': permissionsJson,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StaffRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? email,
    Value<int?>? branchId,
    Value<String?>? roleName,
    Value<int?>? roleId,
    Value<String?>? phone,
    Value<bool>? hasPin,
    Value<String?>? permissionsJson,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return StaffRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      branchId: branchId ?? this.branchId,
      roleName: roleName ?? this.roleName,
      roleId: roleId ?? this.roleId,
      phone: phone ?? this.phone,
      hasPin: hasPin ?? this.hasPin,
      permissionsJson: permissionsJson ?? this.permissionsJson,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<int>(branchId.value);
    }
    if (roleName.present) {
      map['role_name'] = Variable<String>(roleName.value);
    }
    if (roleId.present) {
      map['role_id'] = Variable<int>(roleId.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (hasPin.present) {
      map['has_pin'] = Variable<bool>(hasPin.value);
    }
    if (permissionsJson.present) {
      map['permissions_json'] = Variable<String>(permissionsJson.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaffRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('branchId: $branchId, ')
          ..write('roleName: $roleName, ')
          ..write('roleId: $roleId, ')
          ..write('phone: $phone, ')
          ..write('hasPin: $hasPin, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MenuCategoryRowsTable extends MenuCategoryRows
    with TableInfo<$MenuCategoryRowsTable, MenuCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MenuCategoryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    sortOrder,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'menu_category_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MenuCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MenuCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MenuCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MenuCategoryRowsTable createAlias(String alias) {
    return $MenuCategoryRowsTable(attachedDatabase, alias);
  }
}

class MenuCategoryRow extends DataClass implements Insertable<MenuCategoryRow> {
  final int id;
  final String name;
  final int sortOrder;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const MenuCategoryRow({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MenuCategoryRowsCompanion toCompanion(bool nullToAbsent) {
    return MenuCategoryRowsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory MenuCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MenuCategoryRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MenuCategoryRow copyWith({
    int? id,
    String? name,
    int? sortOrder,
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => MenuCategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MenuCategoryRow copyWithCompanion(MenuCategoryRowsCompanion data) {
    return MenuCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MenuCategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    sortOrder,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MenuCategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class MenuCategoryRowsCompanion extends UpdateCompanion<MenuCategoryRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const MenuCategoryRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MenuCategoryRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<MenuCategoryRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MenuCategoryRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return MenuCategoryRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MenuCategoryRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MenuItemRowsTable extends MenuItemRows
    with TableInfo<$MenuItemRowsTable, MenuItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MenuItemRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _menuIdMeta = const VerificationMeta('menuId');
  @override
  late final GeneratedColumn<int> menuId = GeneratedColumn<int>(
    'menu_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendingSyncMeta = const VerificationMeta(
    'pendingSync',
  );
  @override
  late final GeneratedColumn<bool> pendingSync = GeneratedColumn<bool>(
    'pending_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    menuId,
    name,
    description,
    priceMinor,
    isAvailable,
    sortOrder,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'menu_item_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MenuItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('menu_id')) {
      context.handle(
        _menuIdMeta,
        menuId.isAcceptableOrUnknown(data['menu_id']!, _menuIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('pending_sync')) {
      context.handle(
        _pendingSyncMeta,
        pendingSync.isAcceptableOrUnknown(
          data['pending_sync']!,
          _pendingSyncMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MenuItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MenuItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      menuId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}menu_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      pendingSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_sync'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MenuItemRowsTable createAlias(String alias) {
    return $MenuItemRowsTable(attachedDatabase, alias);
  }
}

class MenuItemRow extends DataClass implements Insertable<MenuItemRow> {
  final int id;
  final int? categoryId;
  final int? menuId;
  final String name;
  final String? description;
  final int priceMinor;
  final bool isAvailable;
  final int sortOrder;
  final bool deleted;
  final bool pendingSync;
  final String? lastError;
  final DateTime updatedAt;
  const MenuItemRow({
    required this.id,
    this.categoryId,
    this.menuId,
    required this.name,
    this.description,
    required this.priceMinor,
    required this.isAvailable,
    required this.sortOrder,
    required this.deleted,
    required this.pendingSync,
    this.lastError,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || menuId != null) {
      map['menu_id'] = Variable<int>(menuId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['price_minor'] = Variable<int>(priceMinor);
    map['is_available'] = Variable<bool>(isAvailable);
    map['sort_order'] = Variable<int>(sortOrder);
    map['deleted'] = Variable<bool>(deleted);
    map['pending_sync'] = Variable<bool>(pendingSync);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MenuItemRowsCompanion toCompanion(bool nullToAbsent) {
    return MenuItemRowsCompanion(
      id: Value(id),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      menuId: menuId == null && nullToAbsent
          ? const Value.absent()
          : Value(menuId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      priceMinor: Value(priceMinor),
      isAvailable: Value(isAvailable),
      sortOrder: Value(sortOrder),
      deleted: Value(deleted),
      pendingSync: Value(pendingSync),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      updatedAt: Value(updatedAt),
    );
  }

  factory MenuItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MenuItemRow(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      menuId: serializer.fromJson<int?>(json['menuId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      priceMinor: serializer.fromJson<int>(json['priceMinor']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      pendingSync: serializer.fromJson<bool>(json['pendingSync']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int?>(categoryId),
      'menuId': serializer.toJson<int?>(menuId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'priceMinor': serializer.toJson<int>(priceMinor),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'deleted': serializer.toJson<bool>(deleted),
      'pendingSync': serializer.toJson<bool>(pendingSync),
      'lastError': serializer.toJson<String?>(lastError),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MenuItemRow copyWith({
    int? id,
    Value<int?> categoryId = const Value.absent(),
    Value<int?> menuId = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    int? priceMinor,
    bool? isAvailable,
    int? sortOrder,
    bool? deleted,
    bool? pendingSync,
    Value<String?> lastError = const Value.absent(),
    DateTime? updatedAt,
  }) => MenuItemRow(
    id: id ?? this.id,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    menuId: menuId.present ? menuId.value : this.menuId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    priceMinor: priceMinor ?? this.priceMinor,
    isAvailable: isAvailable ?? this.isAvailable,
    sortOrder: sortOrder ?? this.sortOrder,
    deleted: deleted ?? this.deleted,
    pendingSync: pendingSync ?? this.pendingSync,
    lastError: lastError.present ? lastError.value : this.lastError,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MenuItemRow copyWithCompanion(MenuItemRowsCompanion data) {
    return MenuItemRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      menuId: data.menuId.present ? data.menuId.value : this.menuId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      pendingSync: data.pendingSync.present
          ? data.pendingSync.value
          : this.pendingSync,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MenuItemRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('menuId: $menuId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    menuId,
    name,
    description,
    priceMinor,
    isAvailable,
    sortOrder,
    deleted,
    pendingSync,
    lastError,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MenuItemRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.menuId == this.menuId &&
          other.name == this.name &&
          other.description == this.description &&
          other.priceMinor == this.priceMinor &&
          other.isAvailable == this.isAvailable &&
          other.sortOrder == this.sortOrder &&
          other.deleted == this.deleted &&
          other.pendingSync == this.pendingSync &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt);
}

class MenuItemRowsCompanion extends UpdateCompanion<MenuItemRow> {
  final Value<int> id;
  final Value<int?> categoryId;
  final Value<int?> menuId;
  final Value<String> name;
  final Value<String?> description;
  final Value<int> priceMinor;
  final Value<bool> isAvailable;
  final Value<int> sortOrder;
  final Value<bool> deleted;
  final Value<bool> pendingSync;
  final Value<String?> lastError;
  final Value<DateTime> updatedAt;
  const MenuItemRowsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.menuId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MenuItemRowsCompanion.insert({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.menuId = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.deleted = const Value.absent(),
    this.pendingSync = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<MenuItemRow> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<int>? menuId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? priceMinor,
    Expression<bool>? isAvailable,
    Expression<int>? sortOrder,
    Expression<bool>? deleted,
    Expression<bool>? pendingSync,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (menuId != null) 'menu_id': menuId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (isAvailable != null) 'is_available': isAvailable,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (deleted != null) 'deleted': deleted,
      if (pendingSync != null) 'pending_sync': pendingSync,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MenuItemRowsCompanion copyWith({
    Value<int>? id,
    Value<int?>? categoryId,
    Value<int?>? menuId,
    Value<String>? name,
    Value<String?>? description,
    Value<int>? priceMinor,
    Value<bool>? isAvailable,
    Value<int>? sortOrder,
    Value<bool>? deleted,
    Value<bool>? pendingSync,
    Value<String?>? lastError,
    Value<DateTime>? updatedAt,
  }) {
    return MenuItemRowsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      menuId: menuId ?? this.menuId,
      name: name ?? this.name,
      description: description ?? this.description,
      priceMinor: priceMinor ?? this.priceMinor,
      isAvailable: isAvailable ?? this.isAvailable,
      sortOrder: sortOrder ?? this.sortOrder,
      deleted: deleted ?? this.deleted,
      pendingSync: pendingSync ?? this.pendingSync,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (menuId.present) {
      map['menu_id'] = Variable<int>(menuId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (pendingSync.present) {
      map['pending_sync'] = Variable<bool>(pendingSync.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MenuItemRowsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('menuId: $menuId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('deleted: $deleted, ')
          ..write('pendingSync: $pendingSync, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$PosDatabase extends GeneratedDatabase {
  _$PosDatabase(QueryExecutor e) : super(e);
  $PosDatabaseManager get managers => $PosDatabaseManager(this);
  late final $KvEntriesTable kvEntries = $KvEntriesTable(this);
  late final $CachedMenusTable cachedMenus = $CachedMenusTable(this);
  late final $CachedCategoriesTable cachedCategories = $CachedCategoriesTable(
    this,
  );
  late final $CachedItemsTable cachedItems = $CachedItemsTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $OfflineOrdersTable offlineOrders = $OfflineOrdersTable(this);
  late final $AuditEventsTable auditEvents = $AuditEventsTable(this);
  late final $StaffCredentialsTable staffCredentials = $StaffCredentialsTable(
    this,
  );
  late final $LicenseTokensTable licenseTokens = $LicenseTokensTable(this);
  late final $TaxSettingsRowsTable taxSettingsRows = $TaxSettingsRowsTable(
    this,
  );
  late final $TaxRowsTable taxRows = $TaxRowsTable(this);
  late final $ReceiptSettingsRowsTable receiptSettingsRows =
      $ReceiptSettingsRowsTable(this);
  late final $RestaurantProfileRowsTable restaurantProfileRows =
      $RestaurantProfileRowsTable(this);
  late final $RoleRowsTable roleRows = $RoleRowsTable(this);
  late final $AreaRowsTable areaRows = $AreaRowsTable(this);
  late final $TableRowsTable tableRows = $TableRowsTable(this);
  late final $OrderTypeRowsTable orderTypeRows = $OrderTypeRowsTable(this);
  late final $KitchenRowsTable kitchenRows = $KitchenRowsTable(this);
  late final $DeliverySettingsRowsTable deliverySettingsRows =
      $DeliverySettingsRowsTable(this);
  late final $PaymentMethodRowsTable paymentMethodRows =
      $PaymentMethodRowsTable(this);
  late final $PrinterRowsTable printerRows = $PrinterRowsTable(this);
  late final $StaffRowsTable staffRows = $StaffRowsTable(this);
  late final $MenuCategoryRowsTable menuCategoryRows = $MenuCategoryRowsTable(
    this,
  );
  late final $MenuItemRowsTable menuItemRows = $MenuItemRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kvEntries,
    cachedMenus,
    cachedCategories,
    cachedItems,
    outboxEntries,
    offlineOrders,
    auditEvents,
    staffCredentials,
    licenseTokens,
    taxSettingsRows,
    taxRows,
    receiptSettingsRows,
    restaurantProfileRows,
    roleRows,
    areaRows,
    tableRows,
    orderTypeRows,
    kitchenRows,
    deliverySettingsRows,
    paymentMethodRows,
    printerRows,
    staffRows,
    menuCategoryRows,
    menuItemRows,
  ];
}

typedef $$KvEntriesTableCreateCompanionBuilder = KvEntriesCompanion Function({
  required String key,
  required String value,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$KvEntriesTableUpdateCompanionBuilder = KvEntriesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$KvEntriesTableFilterComposer
    extends Composer<_$PosDatabase, $KvEntriesTable> {
  $$KvEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KvEntriesTableOrderingComposer
    extends Composer<_$PosDatabase, $KvEntriesTable> {
  $$KvEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KvEntriesTableAnnotationComposer
    extends Composer<_$PosDatabase, $KvEntriesTable> {
  $$KvEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KvEntriesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $KvEntriesTable,
          KvEntry,
          $$KvEntriesTableFilterComposer,
          $$KvEntriesTableOrderingComposer,
          $$KvEntriesTableAnnotationComposer,
          $$KvEntriesTableCreateCompanionBuilder,
          $$KvEntriesTableUpdateCompanionBuilder,
          (KvEntry, BaseReferences<_$PosDatabase, $KvEntriesTable, KvEntry>),
          KvEntry,
          PrefetchHooks Function()
        > {
  $$KvEntriesTableTableManager(_$PosDatabase db, $KvEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KvEntriesCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => KvEntriesCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KvEntriesTable, KvEntry>(table),
                  BaseReferences<_$PosDatabase, $KvEntriesTable, KvEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KvEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $KvEntriesTable,
      KvEntry,
      $$KvEntriesTableFilterComposer,
      $$KvEntriesTableOrderingComposer,
      $$KvEntriesTableAnnotationComposer,
      $$KvEntriesTableCreateCompanionBuilder,
      $$KvEntriesTableUpdateCompanionBuilder,
      (KvEntry, BaseReferences<_$PosDatabase, $KvEntriesTable, KvEntry>),
      KvEntry,
      PrefetchHooks Function()
    >;
typedef $$CachedMenusTableCreateCompanionBuilder =
    CachedMenusCompanion Function({
      Value<int> id,
      required String name,
      Value<int> sortOrder,
    });
typedef $$CachedMenusTableUpdateCompanionBuilder =
    CachedMenusCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> sortOrder,
    });

class $$CachedMenusTableFilterComposer
    extends Composer<_$PosDatabase, $CachedMenusTable> {
  $$CachedMenusTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMenusTableOrderingComposer
    extends Composer<_$PosDatabase, $CachedMenusTable> {
  $$CachedMenusTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMenusTableAnnotationComposer
    extends Composer<_$PosDatabase, $CachedMenusTable> {
  $$CachedMenusTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CachedMenusTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CachedMenusTable,
          CachedMenusData,
          $$CachedMenusTableFilterComposer,
          $$CachedMenusTableOrderingComposer,
          $$CachedMenusTableAnnotationComposer,
          $$CachedMenusTableCreateCompanionBuilder,
          $$CachedMenusTableUpdateCompanionBuilder,
          (
            CachedMenusData,
            BaseReferences<_$PosDatabase, $CachedMenusTable, CachedMenusData>,
          ),
          CachedMenusData,
          PrefetchHooks Function()
        > {
  $$CachedMenusTableTableManager(_$PosDatabase db, $CachedMenusTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMenusTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMenusTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMenusTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
          }) => CachedMenusCompanion(id: id, name: name, sortOrder: sortOrder),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> sortOrder = const Value.absent(),
              }) => CachedMenusCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMenusTable, CachedMenusData>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $CachedMenusTable,
                    CachedMenusData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMenusTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CachedMenusTable,
      CachedMenusData,
      $$CachedMenusTableFilterComposer,
      $$CachedMenusTableOrderingComposer,
      $$CachedMenusTableAnnotationComposer,
      $$CachedMenusTableCreateCompanionBuilder,
      $$CachedMenusTableUpdateCompanionBuilder,
      (
        CachedMenusData,
        BaseReferences<_$PosDatabase, $CachedMenusTable, CachedMenusData>,
      ),
      CachedMenusData,
      PrefetchHooks Function()
    >;
typedef $$CachedCategoriesTableCreateCompanionBuilder =
    CachedCategoriesCompanion Function({
      Value<int> id,
      required String name,
      Value<int> sortOrder,
      Value<int> itemCount,
    });
typedef $$CachedCategoriesTableUpdateCompanionBuilder =
    CachedCategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<int> itemCount,
    });

class $$CachedCategoriesTableFilterComposer
    extends Composer<_$PosDatabase, $CachedCategoriesTable> {
  $$CachedCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedCategoriesTableOrderingComposer
    extends Composer<_$PosDatabase, $CachedCategoriesTable> {
  $$CachedCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedCategoriesTableAnnotationComposer
    extends Composer<_$PosDatabase, $CachedCategoriesTable> {
  $$CachedCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get itemCount =>
      $composableBuilder(column: $table.itemCount, builder: (column) => column);
}

class $$CachedCategoriesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CachedCategoriesTable,
          CachedCategory,
          $$CachedCategoriesTableFilterComposer,
          $$CachedCategoriesTableOrderingComposer,
          $$CachedCategoriesTableAnnotationComposer,
          $$CachedCategoriesTableCreateCompanionBuilder,
          $$CachedCategoriesTableUpdateCompanionBuilder,
          (
            CachedCategory,
            BaseReferences<
              _$PosDatabase,
              $CachedCategoriesTable,
              CachedCategory
            >,
          ),
          CachedCategory,
          PrefetchHooks Function()
        > {
  $$CachedCategoriesTableTableManager(
    _$PosDatabase db,
    $CachedCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> itemCount = const Value.absent(),
              }) => CachedCategoriesCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                itemCount: itemCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int> itemCount = const Value.absent(),
              }) => CachedCategoriesCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                itemCount: itemCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedCategoriesTable, CachedCategory>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $CachedCategoriesTable,
                    CachedCategory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CachedCategoriesTable,
      CachedCategory,
      $$CachedCategoriesTableFilterComposer,
      $$CachedCategoriesTableOrderingComposer,
      $$CachedCategoriesTableAnnotationComposer,
      $$CachedCategoriesTableCreateCompanionBuilder,
      $$CachedCategoriesTableUpdateCompanionBuilder,
      (
        CachedCategory,
        BaseReferences<_$PosDatabase, $CachedCategoriesTable, CachedCategory>,
      ),
      CachedCategory,
      PrefetchHooks Function()
    >;
typedef $$CachedItemsTableCreateCompanionBuilder =
    CachedItemsCompanion Function({
      Value<int> id,
      Value<int?> categoryId,
      Value<int?> menuId,
      required String name,
      Value<String?> description,
      Value<String?> imageUrl,
      required String payload,
      Value<int> sortOrder,
    });
typedef $$CachedItemsTableUpdateCompanionBuilder =
    CachedItemsCompanion Function({
      Value<int> id,
      Value<int?> categoryId,
      Value<int?> menuId,
      Value<String> name,
      Value<String?> description,
      Value<String?> imageUrl,
      Value<String> payload,
      Value<int> sortOrder,
    });

class $$CachedItemsTableFilterComposer
    extends Composer<_$PosDatabase, $CachedItemsTable> {
  $$CachedItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get menuId => $composableBuilder(
    column: $table.menuId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedItemsTableOrderingComposer
    extends Composer<_$PosDatabase, $CachedItemsTable> {
  $$CachedItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get menuId => $composableBuilder(
    column: $table.menuId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedItemsTableAnnotationComposer
    extends Composer<_$PosDatabase, $CachedItemsTable> {
  $$CachedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get menuId =>
      $composableBuilder(column: $table.menuId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CachedItemsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $CachedItemsTable,
          CachedItem,
          $$CachedItemsTableFilterComposer,
          $$CachedItemsTableOrderingComposer,
          $$CachedItemsTableAnnotationComposer,
          $$CachedItemsTableCreateCompanionBuilder,
          $$CachedItemsTableUpdateCompanionBuilder,
          (
            CachedItem,
            BaseReferences<_$PosDatabase, $CachedItemsTable, CachedItem>,
          ),
          CachedItem,
          PrefetchHooks Function()
        > {
  $$CachedItemsTableTableManager(_$PosDatabase db, $CachedItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> menuId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => CachedItemsCompanion(
                id: id,
                categoryId: categoryId,
                menuId: menuId,
                name: name,
                description: description,
                imageUrl: imageUrl,
                payload: payload,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> menuId = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                required String payload,
                Value<int> sortOrder = const Value.absent(),
              }) => CachedItemsCompanion.insert(
                id: id,
                categoryId: categoryId,
                menuId: menuId,
                name: name,
                description: description,
                imageUrl: imageUrl,
                payload: payload,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedItemsTable, CachedItem>(table),
                  BaseReferences<_$PosDatabase, $CachedItemsTable, CachedItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $CachedItemsTable,
      CachedItem,
      $$CachedItemsTableFilterComposer,
      $$CachedItemsTableOrderingComposer,
      $$CachedItemsTableAnnotationComposer,
      $$CachedItemsTableCreateCompanionBuilder,
      $$CachedItemsTableUpdateCompanionBuilder,
      (
        CachedItem,
        BaseReferences<_$PosDatabase, $CachedItemsTable, CachedItem>,
      ),
      CachedItem,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      required String uuid,
      required String kind,
      required String payload,
      required DateTime createdAt,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> responseJson,
      Value<int?> userId,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> kind,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> responseJson,
      Value<int?> userId,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$PosDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responseJson => $composableBuilder(
    column: $table.responseJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$PosDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responseJson => $composableBuilder(
    column: $table.responseJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$PosDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get responseJson => $composableBuilder(
    column: $table.responseJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$PosDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$PosDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> responseJson = const Value.absent(),
                Value<int?> userId = const Value.absent(),
              }) => OutboxEntriesCompanion(
                id: id,
                uuid: uuid,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
                responseJson: responseJson,
                userId: userId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String kind,
                required String payload,
                required DateTime createdAt,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> responseJson = const Value.absent(),
                Value<int?> userId = const Value.absent(),
              }) => OutboxEntriesCompanion.insert(
                id: id,
                uuid: uuid,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
                responseJson: responseJson,
                userId: userId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEntriesTable, OutboxEntry>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $OutboxEntriesTable,
                    OutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$PosDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$OfflineOrdersTableCreateCompanionBuilder =
    OfflineOrdersCompanion Function({
      required String uuid,
      required String payload,
      Value<String?> paymentJson,
      required DateTime createdAt,
      required String tempNumber,
      Value<String> status,
      Value<int?> orderId,
      Value<String?> realNumber,
      Value<String?> lastError,
      Value<int?> userId,
      Value<String?> userName,
      Value<int> rowid,
    });
typedef $$OfflineOrdersTableUpdateCompanionBuilder =
    OfflineOrdersCompanion Function({
      Value<String> uuid,
      Value<String> payload,
      Value<String?> paymentJson,
      Value<DateTime> createdAt,
      Value<String> tempNumber,
      Value<String> status,
      Value<int?> orderId,
      Value<String?> realNumber,
      Value<String?> lastError,
      Value<int?> userId,
      Value<String?> userName,
      Value<int> rowid,
    });

class $$OfflineOrdersTableFilterComposer
    extends Composer<_$PosDatabase, $OfflineOrdersTable> {
  $$OfflineOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentJson => $composableBuilder(
    column: $table.paymentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tempNumber => $composableBuilder(
    column: $table.tempNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realNumber => $composableBuilder(
    column: $table.realNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineOrdersTableOrderingComposer
    extends Composer<_$PosDatabase, $OfflineOrdersTable> {
  $$OfflineOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentJson => $composableBuilder(
    column: $table.paymentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tempNumber => $composableBuilder(
    column: $table.tempNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realNumber => $composableBuilder(
    column: $table.realNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineOrdersTableAnnotationComposer
    extends Composer<_$PosDatabase, $OfflineOrdersTable> {
  $$OfflineOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get paymentJson => $composableBuilder(
    column: $table.paymentJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get tempNumber => $composableBuilder(
    column: $table.tempNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get realNumber => $composableBuilder(
    column: $table.realNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);
}

class $$OfflineOrdersTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $OfflineOrdersTable,
          OfflineOrder,
          $$OfflineOrdersTableFilterComposer,
          $$OfflineOrdersTableOrderingComposer,
          $$OfflineOrdersTableAnnotationComposer,
          $$OfflineOrdersTableCreateCompanionBuilder,
          $$OfflineOrdersTableUpdateCompanionBuilder,
          (
            OfflineOrder,
            BaseReferences<_$PosDatabase, $OfflineOrdersTable, OfflineOrder>,
          ),
          OfflineOrder,
          PrefetchHooks Function()
        > {
  $$OfflineOrdersTableTableManager(_$PosDatabase db, $OfflineOrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String?> paymentJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> tempNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<String?> realNumber = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                Value<String?> userName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineOrdersCompanion(
                uuid: uuid,
                payload: payload,
                paymentJson: paymentJson,
                createdAt: createdAt,
                tempNumber: tempNumber,
                status: status,
                orderId: orderId,
                realNumber: realNumber,
                lastError: lastError,
                userId: userId,
                userName: userName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String payload,
                Value<String?> paymentJson = const Value.absent(),
                required DateTime createdAt,
                required String tempNumber,
                Value<String> status = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<String?> realNumber = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                Value<String?> userName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineOrdersCompanion.insert(
                uuid: uuid,
                payload: payload,
                paymentJson: paymentJson,
                createdAt: createdAt,
                tempNumber: tempNumber,
                status: status,
                orderId: orderId,
                realNumber: realNumber,
                lastError: lastError,
                userId: userId,
                userName: userName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineOrdersTable, OfflineOrder>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $OfflineOrdersTable,
                    OfflineOrder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $OfflineOrdersTable,
      OfflineOrder,
      $$OfflineOrdersTableFilterComposer,
      $$OfflineOrdersTableOrderingComposer,
      $$OfflineOrdersTableAnnotationComposer,
      $$OfflineOrdersTableCreateCompanionBuilder,
      $$OfflineOrdersTableUpdateCompanionBuilder,
      (
        OfflineOrder,
        BaseReferences<_$PosDatabase, $OfflineOrdersTable, OfflineOrder>,
      ),
      OfflineOrder,
      PrefetchHooks Function()
    >;
typedef $$AuditEventsTableCreateCompanionBuilder =
    AuditEventsCompanion Function({
      required String clientUuid,
      required String action,
      required DateTime happenedAt,
      Value<int?> amountMinor,
      Value<int?> orderId,
      Value<int?> approvedBy,
      Value<bool> needsReview,
      Value<String?> details,
      Value<bool> uploaded,
      Value<int> rowid,
    });
typedef $$AuditEventsTableUpdateCompanionBuilder =
    AuditEventsCompanion Function({
      Value<String> clientUuid,
      Value<String> action,
      Value<DateTime> happenedAt,
      Value<int?> amountMinor,
      Value<int?> orderId,
      Value<int?> approvedBy,
      Value<bool> needsReview,
      Value<String?> details,
      Value<bool> uploaded,
      Value<int> rowid,
    });

class $$AuditEventsTableFilterComposer
    extends Composer<_$PosDatabase, $AuditEventsTable> {
  $$AuditEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get approvedBy => $composableBuilder(
    column: $table.approvedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditEventsTableOrderingComposer
    extends Composer<_$PosDatabase, $AuditEventsTable> {
  $$AuditEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get approvedBy => $composableBuilder(
    column: $table.approvedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditEventsTableAnnotationComposer
    extends Composer<_$PosDatabase, $AuditEventsTable> {
  $$AuditEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<DateTime> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get approvedBy => $composableBuilder(
    column: $table.approvedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsReview => $composableBuilder(
    column: $table.needsReview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => column);
}

class $$AuditEventsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $AuditEventsTable,
          AuditEvent,
          $$AuditEventsTableFilterComposer,
          $$AuditEventsTableOrderingComposer,
          $$AuditEventsTableAnnotationComposer,
          $$AuditEventsTableCreateCompanionBuilder,
          $$AuditEventsTableUpdateCompanionBuilder,
          (
            AuditEvent,
            BaseReferences<_$PosDatabase, $AuditEventsTable, AuditEvent>,
          ),
          AuditEvent,
          PrefetchHooks Function()
        > {
  $$AuditEventsTableTableManager(_$PosDatabase db, $AuditEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientUuid = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<DateTime> happenedAt = const Value.absent(),
                Value<int?> amountMinor = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<int?> approvedBy = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEventsCompanion(
                clientUuid: clientUuid,
                action: action,
                happenedAt: happenedAt,
                amountMinor: amountMinor,
                orderId: orderId,
                approvedBy: approvedBy,
                needsReview: needsReview,
                details: details,
                uploaded: uploaded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientUuid,
                required String action,
                required DateTime happenedAt,
                Value<int?> amountMinor = const Value.absent(),
                Value<int?> orderId = const Value.absent(),
                Value<int?> approvedBy = const Value.absent(),
                Value<bool> needsReview = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEventsCompanion.insert(
                clientUuid: clientUuid,
                action: action,
                happenedAt: happenedAt,
                amountMinor: amountMinor,
                orderId: orderId,
                approvedBy: approvedBy,
                needsReview: needsReview,
                details: details,
                uploaded: uploaded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditEventsTable, AuditEvent>(table),
                  BaseReferences<_$PosDatabase, $AuditEventsTable, AuditEvent>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $AuditEventsTable,
      AuditEvent,
      $$AuditEventsTableFilterComposer,
      $$AuditEventsTableOrderingComposer,
      $$AuditEventsTableAnnotationComposer,
      $$AuditEventsTableCreateCompanionBuilder,
      $$AuditEventsTableUpdateCompanionBuilder,
      (
        AuditEvent,
        BaseReferences<_$PosDatabase, $AuditEventsTable, AuditEvent>,
      ),
      AuditEvent,
      PrefetchHooks Function()
    >;
typedef $$StaffCredentialsTableCreateCompanionBuilder =
    StaffCredentialsCompanion Function({
      Value<int> userId,
      required String name,
      required String token,
      required String pinHash,
      Value<int> failedAttempts,
      Value<bool> locked,
      required DateTime updatedAt,
    });
typedef $$StaffCredentialsTableUpdateCompanionBuilder =
    StaffCredentialsCompanion Function({
      Value<int> userId,
      Value<String> name,
      Value<String> token,
      Value<String> pinHash,
      Value<int> failedAttempts,
      Value<bool> locked,
      Value<DateTime> updatedAt,
    });

class $$StaffCredentialsTableFilterComposer
    extends Composer<_$PosDatabase, $StaffCredentialsTable> {
  $$StaffCredentialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StaffCredentialsTableOrderingComposer
    extends Composer<_$PosDatabase, $StaffCredentialsTable> {
  $$StaffCredentialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffCredentialsTableAnnotationComposer
    extends Composer<_$PosDatabase, $StaffCredentialsTable> {
  $$StaffCredentialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StaffCredentialsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $StaffCredentialsTable,
          StaffCredential,
          $$StaffCredentialsTableFilterComposer,
          $$StaffCredentialsTableOrderingComposer,
          $$StaffCredentialsTableAnnotationComposer,
          $$StaffCredentialsTableCreateCompanionBuilder,
          $$StaffCredentialsTableUpdateCompanionBuilder,
          (
            StaffCredential,
            BaseReferences<
              _$PosDatabase,
              $StaffCredentialsTable,
              StaffCredential
            >,
          ),
          StaffCredential,
          PrefetchHooks Function()
        > {
  $$StaffCredentialsTableTableManager(
    _$PosDatabase db,
    $StaffCredentialsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaffCredentialsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaffCredentialsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaffCredentialsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<int> failedAttempts = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StaffCredentialsCompanion(
                userId: userId,
                name: name,
                token: token,
                pinHash: pinHash,
                failedAttempts: failedAttempts,
                locked: locked,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                required String name,
                required String token,
                required String pinHash,
                Value<int> failedAttempts = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                required DateTime updatedAt,
              }) => StaffCredentialsCompanion.insert(
                userId: userId,
                name: name,
                token: token,
                pinHash: pinHash,
                failedAttempts: failedAttempts,
                locked: locked,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StaffCredentialsTable, StaffCredential>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $StaffCredentialsTable,
                    StaffCredential
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StaffCredentialsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $StaffCredentialsTable,
      StaffCredential,
      $$StaffCredentialsTableFilterComposer,
      $$StaffCredentialsTableOrderingComposer,
      $$StaffCredentialsTableAnnotationComposer,
      $$StaffCredentialsTableCreateCompanionBuilder,
      $$StaffCredentialsTableUpdateCompanionBuilder,
      (
        StaffCredential,
        BaseReferences<_$PosDatabase, $StaffCredentialsTable, StaffCredential>,
      ),
      StaffCredential,
      PrefetchHooks Function()
    >;
typedef $$LicenseTokensTableCreateCompanionBuilder =
    LicenseTokensCompanion Function({
      Value<int> issuedAt,
      required String token,
      required String payload,
      required int validUntil,
      required String state,
      required DateTime storedAt,
    });
typedef $$LicenseTokensTableUpdateCompanionBuilder =
    LicenseTokensCompanion Function({
      Value<int> issuedAt,
      Value<String> token,
      Value<String> payload,
      Value<int> validUntil,
      Value<String> state,
      Value<DateTime> storedAt,
    });

class $$LicenseTokensTableFilterComposer
    extends Composer<_$PosDatabase, $LicenseTokensTable> {
  $$LicenseTokensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get issuedAt => $composableBuilder(
    column: $table.issuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get storedAt => $composableBuilder(
    column: $table.storedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LicenseTokensTableOrderingComposer
    extends Composer<_$PosDatabase, $LicenseTokensTable> {
  $$LicenseTokensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get issuedAt => $composableBuilder(
    column: $table.issuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get storedAt => $composableBuilder(
    column: $table.storedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LicenseTokensTableAnnotationComposer
    extends Composer<_$PosDatabase, $LicenseTokensTable> {
  $$LicenseTokensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get issuedAt =>
      $composableBuilder(column: $table.issuedAt, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => column);
}

class $$LicenseTokensTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $LicenseTokensTable,
          LicenseToken,
          $$LicenseTokensTableFilterComposer,
          $$LicenseTokensTableOrderingComposer,
          $$LicenseTokensTableAnnotationComposer,
          $$LicenseTokensTableCreateCompanionBuilder,
          $$LicenseTokensTableUpdateCompanionBuilder,
          (
            LicenseToken,
            BaseReferences<_$PosDatabase, $LicenseTokensTable, LicenseToken>,
          ),
          LicenseToken,
          PrefetchHooks Function()
        > {
  $$LicenseTokensTableTableManager(_$PosDatabase db, $LicenseTokensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LicenseTokensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LicenseTokensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LicenseTokensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> issuedAt = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> validUntil = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> storedAt = const Value.absent(),
              }) => LicenseTokensCompanion(
                issuedAt: issuedAt,
                token: token,
                payload: payload,
                validUntil: validUntil,
                state: state,
                storedAt: storedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> issuedAt = const Value.absent(),
                required String token,
                required String payload,
                required int validUntil,
                required String state,
                required DateTime storedAt,
              }) => LicenseTokensCompanion.insert(
                issuedAt: issuedAt,
                token: token,
                payload: payload,
                validUntil: validUntil,
                state: state,
                storedAt: storedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LicenseTokensTable, LicenseToken>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $LicenseTokensTable,
                    LicenseToken
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LicenseTokensTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $LicenseTokensTable,
      LicenseToken,
      $$LicenseTokensTableFilterComposer,
      $$LicenseTokensTableOrderingComposer,
      $$LicenseTokensTableAnnotationComposer,
      $$LicenseTokensTableCreateCompanionBuilder,
      $$LicenseTokensTableUpdateCompanionBuilder,
      (
        LicenseToken,
        BaseReferences<_$PosDatabase, $LicenseTokensTable, LicenseToken>,
      ),
      LicenseToken,
      PrefetchHooks Function()
    >;
typedef $$TaxSettingsRowsTableCreateCompanionBuilder =
    TaxSettingsRowsCompanion Function({
      Value<int> branchId,
      Value<String> mode,
      Value<bool> inclusive,
      Value<bool> chargesInBase,
      Value<String?> chargesJson,
      Value<bool> pendingSync,
      Value<String?> lastError,
      required DateTime updatedAt,
    });
typedef $$TaxSettingsRowsTableUpdateCompanionBuilder =
    TaxSettingsRowsCompanion Function({
      Value<int> branchId,
      Value<String> mode,
      Value<bool> inclusive,
      Value<bool> chargesInBase,
      Value<String?> chargesJson,
      Value<bool> pendingSync,
      Value<String?> lastError,
      Value<DateTime> updatedAt,
    });

class $$TaxSettingsRowsTableFilterComposer
    extends Composer<_$PosDatabase, $TaxSettingsRowsTable> {
  $$TaxSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inclusive => $composableBuilder(
    column: $table.inclusive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get chargesInBase => $composableBuilder(
    column: $table.chargesInBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chargesJson => $composableBuilder(
    column: $table.chargesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaxSettingsRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $TaxSettingsRowsTable> {
  $$TaxSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inclusive => $composableBuilder(
    column: $table.inclusive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get chargesInBase => $composableBuilder(
    column: $table.chargesInBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chargesJson => $composableBuilder(
    column: $table.chargesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaxSettingsRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $TaxSettingsRowsTable> {
  $$TaxSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<bool> get inclusive =>
      $composableBuilder(column: $table.inclusive, builder: (column) => column);

  GeneratedColumn<bool> get chargesInBase => $composableBuilder(
    column: $table.chargesInBase,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chargesJson => $composableBuilder(
    column: $table.chargesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TaxSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $TaxSettingsRowsTable,
          TaxSettingsRow,
          $$TaxSettingsRowsTableFilterComposer,
          $$TaxSettingsRowsTableOrderingComposer,
          $$TaxSettingsRowsTableAnnotationComposer,
          $$TaxSettingsRowsTableCreateCompanionBuilder,
          $$TaxSettingsRowsTableUpdateCompanionBuilder,
          (
            TaxSettingsRow,
            BaseReferences<
              _$PosDatabase,
              $TaxSettingsRowsTable,
              TaxSettingsRow
            >,
          ),
          TaxSettingsRow,
          PrefetchHooks Function()
        > {
  $$TaxSettingsRowsTableTableManager(
    _$PosDatabase db,
    $TaxSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaxSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaxSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaxSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<bool> inclusive = const Value.absent(),
                Value<bool> chargesInBase = const Value.absent(),
                Value<String?> chargesJson = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TaxSettingsRowsCompanion(
                branchId: branchId,
                mode: mode,
                inclusive: inclusive,
                chargesInBase: chargesInBase,
                chargesJson: chargesJson,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<bool> inclusive = const Value.absent(),
                Value<bool> chargesInBase = const Value.absent(),
                Value<String?> chargesJson = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => TaxSettingsRowsCompanion.insert(
                branchId: branchId,
                mode: mode,
                inclusive: inclusive,
                chargesInBase: chargesInBase,
                chargesJson: chargesJson,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaxSettingsRowsTable, TaxSettingsRow>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $TaxSettingsRowsTable,
                    TaxSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaxSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $TaxSettingsRowsTable,
      TaxSettingsRow,
      $$TaxSettingsRowsTableFilterComposer,
      $$TaxSettingsRowsTableOrderingComposer,
      $$TaxSettingsRowsTableAnnotationComposer,
      $$TaxSettingsRowsTableCreateCompanionBuilder,
      $$TaxSettingsRowsTableUpdateCompanionBuilder,
      (
        TaxSettingsRow,
        BaseReferences<_$PosDatabase, $TaxSettingsRowsTable, TaxSettingsRow>,
      ),
      TaxSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$TaxRowsTableCreateCompanionBuilder = TaxRowsCompanion Function({
  Value<int> id,
  required String name,
  required double percent,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  required DateTime updatedAt,
});
typedef $$TaxRowsTableUpdateCompanionBuilder = TaxRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<double> percent,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  Value<DateTime> updatedAt,
});

class $$TaxRowsTableFilterComposer
    extends Composer<_$PosDatabase, $TaxRowsTable> {
  $$TaxRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaxRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $TaxRowsTable> {
  $$TaxRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaxRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $TaxRowsTable> {
  $$TaxRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get percent =>
      $composableBuilder(column: $table.percent, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TaxRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $TaxRowsTable,
          TaxRow,
          $$TaxRowsTableFilterComposer,
          $$TaxRowsTableOrderingComposer,
          $$TaxRowsTableAnnotationComposer,
          $$TaxRowsTableCreateCompanionBuilder,
          $$TaxRowsTableUpdateCompanionBuilder,
          (TaxRow, BaseReferences<_$PosDatabase, $TaxRowsTable, TaxRow>),
          TaxRow,
          PrefetchHooks Function()
        > {
  $$TaxRowsTableTableManager(_$PosDatabase db, $TaxRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaxRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaxRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaxRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> percent = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TaxRowsCompanion(
                id: id,
                name: name,
                percent: percent,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double percent,
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => TaxRowsCompanion.insert(
                id: id,
                name: name,
                percent: percent,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaxRowsTable, TaxRow>(table),
                  BaseReferences<_$PosDatabase, $TaxRowsTable, TaxRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaxRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $TaxRowsTable,
      TaxRow,
      $$TaxRowsTableFilterComposer,
      $$TaxRowsTableOrderingComposer,
      $$TaxRowsTableAnnotationComposer,
      $$TaxRowsTableCreateCompanionBuilder,
      $$TaxRowsTableUpdateCompanionBuilder,
      (TaxRow, BaseReferences<_$PosDatabase, $TaxRowsTable, TaxRow>),
      TaxRow,
      PrefetchHooks Function()
    >;
typedef $$ReceiptSettingsRowsTableCreateCompanionBuilder =
    ReceiptSettingsRowsCompanion Function({
      Value<int> branchId,
      Value<bool> showCustomer,
      Value<bool> showTable,
      Value<bool> showPayments,
      Value<bool> pendingSync,
      Value<String?> lastError,
      required DateTime updatedAt,
    });
typedef $$ReceiptSettingsRowsTableUpdateCompanionBuilder =
    ReceiptSettingsRowsCompanion Function({
      Value<int> branchId,
      Value<bool> showCustomer,
      Value<bool> showTable,
      Value<bool> showPayments,
      Value<bool> pendingSync,
      Value<String?> lastError,
      Value<DateTime> updatedAt,
    });

class $$ReceiptSettingsRowsTableFilterComposer
    extends Composer<_$PosDatabase, $ReceiptSettingsRowsTable> {
  $$ReceiptSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showCustomer => $composableBuilder(
    column: $table.showCustomer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showTable => $composableBuilder(
    column: $table.showTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showPayments => $composableBuilder(
    column: $table.showPayments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceiptSettingsRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $ReceiptSettingsRowsTable> {
  $$ReceiptSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showCustomer => $composableBuilder(
    column: $table.showCustomer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showTable => $composableBuilder(
    column: $table.showTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showPayments => $composableBuilder(
    column: $table.showPayments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceiptSettingsRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $ReceiptSettingsRowsTable> {
  $$ReceiptSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<bool> get showCustomer => $composableBuilder(
    column: $table.showCustomer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showTable =>
      $composableBuilder(column: $table.showTable, builder: (column) => column);

  GeneratedColumn<bool> get showPayments => $composableBuilder(
    column: $table.showPayments,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReceiptSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $ReceiptSettingsRowsTable,
          ReceiptSettingsRow,
          $$ReceiptSettingsRowsTableFilterComposer,
          $$ReceiptSettingsRowsTableOrderingComposer,
          $$ReceiptSettingsRowsTableAnnotationComposer,
          $$ReceiptSettingsRowsTableCreateCompanionBuilder,
          $$ReceiptSettingsRowsTableUpdateCompanionBuilder,
          (
            ReceiptSettingsRow,
            BaseReferences<
              _$PosDatabase,
              $ReceiptSettingsRowsTable,
              ReceiptSettingsRow
            >,
          ),
          ReceiptSettingsRow,
          PrefetchHooks Function()
        > {
  $$ReceiptSettingsRowsTableTableManager(
    _$PosDatabase db,
    $ReceiptSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptSettingsRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReceiptSettingsRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<bool> showCustomer = const Value.absent(),
                Value<bool> showTable = const Value.absent(),
                Value<bool> showPayments = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReceiptSettingsRowsCompanion(
                branchId: branchId,
                showCustomer: showCustomer,
                showTable: showTable,
                showPayments: showPayments,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<bool> showCustomer = const Value.absent(),
                Value<bool> showTable = const Value.absent(),
                Value<bool> showPayments = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => ReceiptSettingsRowsCompanion.insert(
                branchId: branchId,
                showCustomer: showCustomer,
                showTable: showTable,
                showPayments: showPayments,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptSettingsRowsTable, ReceiptSettingsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$PosDatabase,
                    $ReceiptSettingsRowsTable,
                    ReceiptSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReceiptSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $ReceiptSettingsRowsTable,
      ReceiptSettingsRow,
      $$ReceiptSettingsRowsTableFilterComposer,
      $$ReceiptSettingsRowsTableOrderingComposer,
      $$ReceiptSettingsRowsTableAnnotationComposer,
      $$ReceiptSettingsRowsTableCreateCompanionBuilder,
      $$ReceiptSettingsRowsTableUpdateCompanionBuilder,
      (
        ReceiptSettingsRow,
        BaseReferences<
          _$PosDatabase,
          $ReceiptSettingsRowsTable,
          ReceiptSettingsRow
        >,
      ),
      ReceiptSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$RestaurantProfileRowsTableCreateCompanionBuilder =
    RestaurantProfileRowsCompanion Function({
      Value<int> branchId,
      required String name,
      required String payloadJson,
      Value<bool> pendingSync,
      Value<String?> lastError,
      required DateTime updatedAt,
    });
typedef $$RestaurantProfileRowsTableUpdateCompanionBuilder =
    RestaurantProfileRowsCompanion Function({
      Value<int> branchId,
      Value<String> name,
      Value<String> payloadJson,
      Value<bool> pendingSync,
      Value<String?> lastError,
      Value<DateTime> updatedAt,
    });

class $$RestaurantProfileRowsTableFilterComposer
    extends Composer<_$PosDatabase, $RestaurantProfileRowsTable> {
  $$RestaurantProfileRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RestaurantProfileRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $RestaurantProfileRowsTable> {
  $$RestaurantProfileRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RestaurantProfileRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $RestaurantProfileRowsTable> {
  $$RestaurantProfileRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RestaurantProfileRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $RestaurantProfileRowsTable,
          RestaurantProfileRow,
          $$RestaurantProfileRowsTableFilterComposer,
          $$RestaurantProfileRowsTableOrderingComposer,
          $$RestaurantProfileRowsTableAnnotationComposer,
          $$RestaurantProfileRowsTableCreateCompanionBuilder,
          $$RestaurantProfileRowsTableUpdateCompanionBuilder,
          (
            RestaurantProfileRow,
            BaseReferences<
              _$PosDatabase,
              $RestaurantProfileRowsTable,
              RestaurantProfileRow
            >,
          ),
          RestaurantProfileRow,
          PrefetchHooks Function()
        > {
  $$RestaurantProfileRowsTableTableManager(
    _$PosDatabase db,
    $RestaurantProfileRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestaurantProfileRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RestaurantProfileRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RestaurantProfileRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RestaurantProfileRowsCompanion(
                branchId: branchId,
                name: name,
                payloadJson: payloadJson,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                required String name,
                required String payloadJson,
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => RestaurantProfileRowsCompanion.insert(
                branchId: branchId,
                name: name,
                payloadJson: payloadJson,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RestaurantProfileRowsTable,
                    RestaurantProfileRow
                  >(table),
                  BaseReferences<
                    _$PosDatabase,
                    $RestaurantProfileRowsTable,
                    RestaurantProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RestaurantProfileRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $RestaurantProfileRowsTable,
      RestaurantProfileRow,
      $$RestaurantProfileRowsTableFilterComposer,
      $$RestaurantProfileRowsTableOrderingComposer,
      $$RestaurantProfileRowsTableAnnotationComposer,
      $$RestaurantProfileRowsTableCreateCompanionBuilder,
      $$RestaurantProfileRowsTableUpdateCompanionBuilder,
      (
        RestaurantProfileRow,
        BaseReferences<
          _$PosDatabase,
          $RestaurantProfileRowsTable,
          RestaurantProfileRow
        >,
      ),
      RestaurantProfileRow,
      PrefetchHooks Function()
    >;
typedef $$RoleRowsTableCreateCompanionBuilder = RoleRowsCompanion Function({
  Value<int> id,
  required String name,
  Value<int> usersCount,
  Value<String?> permissionsJson,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  required DateTime updatedAt,
});
typedef $$RoleRowsTableUpdateCompanionBuilder = RoleRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> usersCount,
  Value<String?> permissionsJson,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  Value<DateTime> updatedAt,
});

class $$RoleRowsTableFilterComposer
    extends Composer<_$PosDatabase, $RoleRowsTable> {
  $$RoleRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usersCount => $composableBuilder(
    column: $table.usersCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoleRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $RoleRowsTable> {
  $$RoleRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usersCount => $composableBuilder(
    column: $table.usersCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoleRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $RoleRowsTable> {
  $$RoleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get usersCount => $composableBuilder(
    column: $table.usersCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RoleRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $RoleRowsTable,
          RoleRow,
          $$RoleRowsTableFilterComposer,
          $$RoleRowsTableOrderingComposer,
          $$RoleRowsTableAnnotationComposer,
          $$RoleRowsTableCreateCompanionBuilder,
          $$RoleRowsTableUpdateCompanionBuilder,
          (RoleRow, BaseReferences<_$PosDatabase, $RoleRowsTable, RoleRow>),
          RoleRow,
          PrefetchHooks Function()
        > {
  $$RoleRowsTableTableManager(_$PosDatabase db, $RoleRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoleRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoleRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> usersCount = const Value.absent(),
                Value<String?> permissionsJson = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RoleRowsCompanion(
                id: id,
                name: name,
                usersCount: usersCount,
                permissionsJson: permissionsJson,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> usersCount = const Value.absent(),
                Value<String?> permissionsJson = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => RoleRowsCompanion.insert(
                id: id,
                name: name,
                usersCount: usersCount,
                permissionsJson: permissionsJson,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoleRowsTable, RoleRow>(table),
                  BaseReferences<_$PosDatabase, $RoleRowsTable, RoleRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $RoleRowsTable,
      RoleRow,
      $$RoleRowsTableFilterComposer,
      $$RoleRowsTableOrderingComposer,
      $$RoleRowsTableAnnotationComposer,
      $$RoleRowsTableCreateCompanionBuilder,
      $$RoleRowsTableUpdateCompanionBuilder,
      (RoleRow, BaseReferences<_$PosDatabase, $RoleRowsTable, RoleRow>),
      RoleRow,
      PrefetchHooks Function()
    >;
typedef $$AreaRowsTableCreateCompanionBuilder = AreaRowsCompanion Function({
  Value<int> id,
  required String name,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  required DateTime updatedAt,
});
typedef $$AreaRowsTableUpdateCompanionBuilder = AreaRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  Value<DateTime> updatedAt,
});

class $$AreaRowsTableFilterComposer
    extends Composer<_$PosDatabase, $AreaRowsTable> {
  $$AreaRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AreaRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $AreaRowsTable> {
  $$AreaRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AreaRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $AreaRowsTable> {
  $$AreaRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AreaRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $AreaRowsTable,
          AreaRow,
          $$AreaRowsTableFilterComposer,
          $$AreaRowsTableOrderingComposer,
          $$AreaRowsTableAnnotationComposer,
          $$AreaRowsTableCreateCompanionBuilder,
          $$AreaRowsTableUpdateCompanionBuilder,
          (AreaRow, BaseReferences<_$PosDatabase, $AreaRowsTable, AreaRow>),
          AreaRow,
          PrefetchHooks Function()
        > {
  $$AreaRowsTableTableManager(_$PosDatabase db, $AreaRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AreaRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AreaRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AreaRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AreaRowsCompanion(
                id: id,
                name: name,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => AreaRowsCompanion.insert(
                id: id,
                name: name,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AreaRowsTable, AreaRow>(table),
                  BaseReferences<_$PosDatabase, $AreaRowsTable, AreaRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AreaRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $AreaRowsTable,
      AreaRow,
      $$AreaRowsTableFilterComposer,
      $$AreaRowsTableOrderingComposer,
      $$AreaRowsTableAnnotationComposer,
      $$AreaRowsTableCreateCompanionBuilder,
      $$AreaRowsTableUpdateCompanionBuilder,
      (AreaRow, BaseReferences<_$PosDatabase, $AreaRowsTable, AreaRow>),
      AreaRow,
      PrefetchHooks Function()
    >;
typedef $$TableRowsTableCreateCompanionBuilder = TableRowsCompanion Function({
  Value<int> id,
  required String code,
  Value<int?> areaId,
  Value<int> seats,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  required DateTime updatedAt,
});
typedef $$TableRowsTableUpdateCompanionBuilder = TableRowsCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<int?> areaId,
  Value<int> seats,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  Value<DateTime> updatedAt,
});

class $$TableRowsTableFilterComposer
    extends Composer<_$PosDatabase, $TableRowsTable> {
  $$TableRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seats => $composableBuilder(
    column: $table.seats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TableRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $TableRowsTable> {
  $$TableRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seats => $composableBuilder(
    column: $table.seats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TableRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $TableRowsTable> {
  $$TableRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<int> get seats =>
      $composableBuilder(column: $table.seats, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TableRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $TableRowsTable,
          TableRow,
          $$TableRowsTableFilterComposer,
          $$TableRowsTableOrderingComposer,
          $$TableRowsTableAnnotationComposer,
          $$TableRowsTableCreateCompanionBuilder,
          $$TableRowsTableUpdateCompanionBuilder,
          (TableRow, BaseReferences<_$PosDatabase, $TableRowsTable, TableRow>),
          TableRow,
          PrefetchHooks Function()
        > {
  $$TableRowsTableTableManager(_$PosDatabase db, $TableRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TableRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TableRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TableRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int?> areaId = const Value.absent(),
                Value<int> seats = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TableRowsCompanion(
                id: id,
                code: code,
                areaId: areaId,
                seats: seats,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                Value<int?> areaId = const Value.absent(),
                Value<int> seats = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => TableRowsCompanion.insert(
                id: id,
                code: code,
                areaId: areaId,
                seats: seats,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TableRowsTable, TableRow>(table),
                  BaseReferences<_$PosDatabase, $TableRowsTable, TableRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TableRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $TableRowsTable,
      TableRow,
      $$TableRowsTableFilterComposer,
      $$TableRowsTableOrderingComposer,
      $$TableRowsTableAnnotationComposer,
      $$TableRowsTableCreateCompanionBuilder,
      $$TableRowsTableUpdateCompanionBuilder,
      (TableRow, BaseReferences<_$PosDatabase, $TableRowsTable, TableRow>),
      TableRow,
      PrefetchHooks Function()
    >;
typedef $$OrderTypeRowsTableCreateCompanionBuilder =
    OrderTypeRowsCompanion Function({
      Value<int> id,
      required String slug,
      required String name,
      Value<String?> type,
      required DateTime updatedAt,
    });
typedef $$OrderTypeRowsTableUpdateCompanionBuilder =
    OrderTypeRowsCompanion Function({
      Value<int> id,
      Value<String> slug,
      Value<String> name,
      Value<String?> type,
      Value<DateTime> updatedAt,
    });

class $$OrderTypeRowsTableFilterComposer
    extends Composer<_$PosDatabase, $OrderTypeRowsTable> {
  $$OrderTypeRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderTypeRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $OrderTypeRowsTable> {
  $$OrderTypeRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderTypeRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $OrderTypeRowsTable> {
  $$OrderTypeRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OrderTypeRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $OrderTypeRowsTable,
          OrderTypeRow,
          $$OrderTypeRowsTableFilterComposer,
          $$OrderTypeRowsTableOrderingComposer,
          $$OrderTypeRowsTableAnnotationComposer,
          $$OrderTypeRowsTableCreateCompanionBuilder,
          $$OrderTypeRowsTableUpdateCompanionBuilder,
          (
            OrderTypeRow,
            BaseReferences<_$PosDatabase, $OrderTypeRowsTable, OrderTypeRow>,
          ),
          OrderTypeRow,
          PrefetchHooks Function()
        > {
  $$OrderTypeRowsTableTableManager(_$PosDatabase db, $OrderTypeRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderTypeRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderTypeRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderTypeRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => OrderTypeRowsCompanion(
                id: id,
                slug: slug,
                name: name,
                type: type,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                required String name,
                Value<String?> type = const Value.absent(),
                required DateTime updatedAt,
              }) => OrderTypeRowsCompanion.insert(
                id: id,
                slug: slug,
                name: name,
                type: type,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrderTypeRowsTable, OrderTypeRow>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $OrderTypeRowsTable,
                    OrderTypeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderTypeRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $OrderTypeRowsTable,
      OrderTypeRow,
      $$OrderTypeRowsTableFilterComposer,
      $$OrderTypeRowsTableOrderingComposer,
      $$OrderTypeRowsTableAnnotationComposer,
      $$OrderTypeRowsTableCreateCompanionBuilder,
      $$OrderTypeRowsTableUpdateCompanionBuilder,
      (
        OrderTypeRow,
        BaseReferences<_$PosDatabase, $OrderTypeRowsTable, OrderTypeRow>,
      ),
      OrderTypeRow,
      PrefetchHooks Function()
    >;
typedef $$KitchenRowsTableCreateCompanionBuilder =
    KitchenRowsCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> isDefault,
      Value<int?> printerId,
      required DateTime updatedAt,
    });
typedef $$KitchenRowsTableUpdateCompanionBuilder =
    KitchenRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> isDefault,
      Value<int?> printerId,
      Value<DateTime> updatedAt,
    });

class $$KitchenRowsTableFilterComposer
    extends Composer<_$PosDatabase, $KitchenRowsTable> {
  $$KitchenRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get printerId => $composableBuilder(
    column: $table.printerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KitchenRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $KitchenRowsTable> {
  $$KitchenRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get printerId => $composableBuilder(
    column: $table.printerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KitchenRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $KitchenRowsTable> {
  $$KitchenRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<int> get printerId =>
      $composableBuilder(column: $table.printerId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KitchenRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $KitchenRowsTable,
          KitchenRow,
          $$KitchenRowsTableFilterComposer,
          $$KitchenRowsTableOrderingComposer,
          $$KitchenRowsTableAnnotationComposer,
          $$KitchenRowsTableCreateCompanionBuilder,
          $$KitchenRowsTableUpdateCompanionBuilder,
          (
            KitchenRow,
            BaseReferences<_$PosDatabase, $KitchenRowsTable, KitchenRow>,
          ),
          KitchenRow,
          PrefetchHooks Function()
        > {
  $$KitchenRowsTableTableManager(_$PosDatabase db, $KitchenRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KitchenRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KitchenRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KitchenRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int?> printerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => KitchenRowsCompanion(
                id: id,
                name: name,
                isDefault: isDefault,
                printerId: printerId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> isDefault = const Value.absent(),
                Value<int?> printerId = const Value.absent(),
                required DateTime updatedAt,
              }) => KitchenRowsCompanion.insert(
                id: id,
                name: name,
                isDefault: isDefault,
                printerId: printerId,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KitchenRowsTable, KitchenRow>(table),
                  BaseReferences<_$PosDatabase, $KitchenRowsTable, KitchenRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KitchenRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $KitchenRowsTable,
      KitchenRow,
      $$KitchenRowsTableFilterComposer,
      $$KitchenRowsTableOrderingComposer,
      $$KitchenRowsTableAnnotationComposer,
      $$KitchenRowsTableCreateCompanionBuilder,
      $$KitchenRowsTableUpdateCompanionBuilder,
      (
        KitchenRow,
        BaseReferences<_$PosDatabase, $KitchenRowsTable, KitchenRow>,
      ),
      KitchenRow,
      PrefetchHooks Function()
    >;
typedef $$DeliverySettingsRowsTableCreateCompanionBuilder =
    DeliverySettingsRowsCompanion Function({
      Value<int> branchId,
      Value<String> feeType,
      Value<int> fixedFeeMinor,
      Value<int> perDistanceRateMinor,
      Value<String> unit,
      Value<int?> freeOverMinor,
      Value<String?> tiersJson,
      Value<bool> enabled,
      required DateTime updatedAt,
    });
typedef $$DeliverySettingsRowsTableUpdateCompanionBuilder =
    DeliverySettingsRowsCompanion Function({
      Value<int> branchId,
      Value<String> feeType,
      Value<int> fixedFeeMinor,
      Value<int> perDistanceRateMinor,
      Value<String> unit,
      Value<int?> freeOverMinor,
      Value<String?> tiersJson,
      Value<bool> enabled,
      Value<DateTime> updatedAt,
    });

class $$DeliverySettingsRowsTableFilterComposer
    extends Composer<_$PosDatabase, $DeliverySettingsRowsTable> {
  $$DeliverySettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeType => $composableBuilder(
    column: $table.feeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixedFeeMinor => $composableBuilder(
    column: $table.fixedFeeMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get perDistanceRateMinor => $composableBuilder(
    column: $table.perDistanceRateMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeOverMinor => $composableBuilder(
    column: $table.freeOverMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tiersJson => $composableBuilder(
    column: $table.tiersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeliverySettingsRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $DeliverySettingsRowsTable> {
  $$DeliverySettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeType => $composableBuilder(
    column: $table.feeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedFeeMinor => $composableBuilder(
    column: $table.fixedFeeMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get perDistanceRateMinor => $composableBuilder(
    column: $table.perDistanceRateMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeOverMinor => $composableBuilder(
    column: $table.freeOverMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tiersJson => $composableBuilder(
    column: $table.tiersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeliverySettingsRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $DeliverySettingsRowsTable> {
  $$DeliverySettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get feeType =>
      $composableBuilder(column: $table.feeType, builder: (column) => column);

  GeneratedColumn<int> get fixedFeeMinor => $composableBuilder(
    column: $table.fixedFeeMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get perDistanceRateMinor => $composableBuilder(
    column: $table.perDistanceRateMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get freeOverMinor => $composableBuilder(
    column: $table.freeOverMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tiersJson =>
      $composableBuilder(column: $table.tiersJson, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DeliverySettingsRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $DeliverySettingsRowsTable,
          DeliverySettingsRow,
          $$DeliverySettingsRowsTableFilterComposer,
          $$DeliverySettingsRowsTableOrderingComposer,
          $$DeliverySettingsRowsTableAnnotationComposer,
          $$DeliverySettingsRowsTableCreateCompanionBuilder,
          $$DeliverySettingsRowsTableUpdateCompanionBuilder,
          (
            DeliverySettingsRow,
            BaseReferences<
              _$PosDatabase,
              $DeliverySettingsRowsTable,
              DeliverySettingsRow
            >,
          ),
          DeliverySettingsRow,
          PrefetchHooks Function()
        > {
  $$DeliverySettingsRowsTableTableManager(
    _$PosDatabase db,
    $DeliverySettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeliverySettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeliverySettingsRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DeliverySettingsRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<String> feeType = const Value.absent(),
                Value<int> fixedFeeMinor = const Value.absent(),
                Value<int> perDistanceRateMinor = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int?> freeOverMinor = const Value.absent(),
                Value<String?> tiersJson = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DeliverySettingsRowsCompanion(
                branchId: branchId,
                feeType: feeType,
                fixedFeeMinor: fixedFeeMinor,
                perDistanceRateMinor: perDistanceRateMinor,
                unit: unit,
                freeOverMinor: freeOverMinor,
                tiersJson: tiersJson,
                enabled: enabled,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> branchId = const Value.absent(),
                Value<String> feeType = const Value.absent(),
                Value<int> fixedFeeMinor = const Value.absent(),
                Value<int> perDistanceRateMinor = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int?> freeOverMinor = const Value.absent(),
                Value<String?> tiersJson = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required DateTime updatedAt,
              }) => DeliverySettingsRowsCompanion.insert(
                branchId: branchId,
                feeType: feeType,
                fixedFeeMinor: fixedFeeMinor,
                perDistanceRateMinor: perDistanceRateMinor,
                unit: unit,
                freeOverMinor: freeOverMinor,
                tiersJson: tiersJson,
                enabled: enabled,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeliverySettingsRowsTable, DeliverySettingsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$PosDatabase,
                    $DeliverySettingsRowsTable,
                    DeliverySettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeliverySettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $DeliverySettingsRowsTable,
      DeliverySettingsRow,
      $$DeliverySettingsRowsTableFilterComposer,
      $$DeliverySettingsRowsTableOrderingComposer,
      $$DeliverySettingsRowsTableAnnotationComposer,
      $$DeliverySettingsRowsTableCreateCompanionBuilder,
      $$DeliverySettingsRowsTableUpdateCompanionBuilder,
      (
        DeliverySettingsRow,
        BaseReferences<
          _$PosDatabase,
          $DeliverySettingsRowsTable,
          DeliverySettingsRow
        >,
      ),
      DeliverySettingsRow,
      PrefetchHooks Function()
    >;
typedef $$PaymentMethodRowsTableCreateCompanionBuilder =
    PaymentMethodRowsCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> key,
      Value<bool> isDue,
      required String rawJson,
      required DateTime updatedAt,
    });
typedef $$PaymentMethodRowsTableUpdateCompanionBuilder =
    PaymentMethodRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> key,
      Value<bool> isDue,
      Value<String> rawJson,
      Value<DateTime> updatedAt,
    });

class $$PaymentMethodRowsTableFilterComposer
    extends Composer<_$PosDatabase, $PaymentMethodRowsTable> {
  $$PaymentMethodRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDue => $composableBuilder(
    column: $table.isDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaymentMethodRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $PaymentMethodRowsTable> {
  $$PaymentMethodRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDue => $composableBuilder(
    column: $table.isDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentMethodRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $PaymentMethodRowsTable> {
  $$PaymentMethodRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<bool> get isDue =>
      $composableBuilder(column: $table.isDue, builder: (column) => column);

  GeneratedColumn<String> get rawJson =>
      $composableBuilder(column: $table.rawJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PaymentMethodRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $PaymentMethodRowsTable,
          PaymentMethodRow,
          $$PaymentMethodRowsTableFilterComposer,
          $$PaymentMethodRowsTableOrderingComposer,
          $$PaymentMethodRowsTableAnnotationComposer,
          $$PaymentMethodRowsTableCreateCompanionBuilder,
          $$PaymentMethodRowsTableUpdateCompanionBuilder,
          (
            PaymentMethodRow,
            BaseReferences<
              _$PosDatabase,
              $PaymentMethodRowsTable,
              PaymentMethodRow
            >,
          ),
          PaymentMethodRow,
          PrefetchHooks Function()
        > {
  $$PaymentMethodRowsTableTableManager(
    _$PosDatabase db,
    $PaymentMethodRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentMethodRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentMethodRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentMethodRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> key = const Value.absent(),
                Value<bool> isDue = const Value.absent(),
                Value<String> rawJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PaymentMethodRowsCompanion(
                id: id,
                name: name,
                key: key,
                isDue: isDue,
                rawJson: rawJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> key = const Value.absent(),
                Value<bool> isDue = const Value.absent(),
                required String rawJson,
                required DateTime updatedAt,
              }) => PaymentMethodRowsCompanion.insert(
                id: id,
                name: name,
                key: key,
                isDue: isDue,
                rawJson: rawJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentMethodRowsTable, PaymentMethodRow>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $PaymentMethodRowsTable,
                    PaymentMethodRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaymentMethodRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $PaymentMethodRowsTable,
      PaymentMethodRow,
      $$PaymentMethodRowsTableFilterComposer,
      $$PaymentMethodRowsTableOrderingComposer,
      $$PaymentMethodRowsTableAnnotationComposer,
      $$PaymentMethodRowsTableCreateCompanionBuilder,
      $$PaymentMethodRowsTableUpdateCompanionBuilder,
      (
        PaymentMethodRow,
        BaseReferences<
          _$PosDatabase,
          $PaymentMethodRowsTable,
          PaymentMethodRow
        >,
      ),
      PaymentMethodRow,
      PrefetchHooks Function()
    >;
typedef $$PrinterRowsTableCreateCompanionBuilder =
    PrinterRowsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> paper,
      Value<String?> kitchenIdsJson,
      Value<bool> isDefault,
      Value<bool> isActive,
      Value<bool> opensDrawer,
      Value<bool> deleted,
      Value<bool> pendingSync,
      Value<String?> lastError,
      required DateTime updatedAt,
    });
typedef $$PrinterRowsTableUpdateCompanionBuilder =
    PrinterRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> paper,
      Value<String?> kitchenIdsJson,
      Value<bool> isDefault,
      Value<bool> isActive,
      Value<bool> opensDrawer,
      Value<bool> deleted,
      Value<bool> pendingSync,
      Value<String?> lastError,
      Value<DateTime> updatedAt,
    });

class $$PrinterRowsTableFilterComposer
    extends Composer<_$PosDatabase, $PrinterRowsTable> {
  $$PrinterRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paper => $composableBuilder(
    column: $table.paper,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kitchenIdsJson => $composableBuilder(
    column: $table.kitchenIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get opensDrawer => $composableBuilder(
    column: $table.opensDrawer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrinterRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $PrinterRowsTable> {
  $$PrinterRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paper => $composableBuilder(
    column: $table.paper,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kitchenIdsJson => $composableBuilder(
    column: $table.kitchenIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get opensDrawer => $composableBuilder(
    column: $table.opensDrawer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrinterRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $PrinterRowsTable> {
  $$PrinterRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get paper =>
      $composableBuilder(column: $table.paper, builder: (column) => column);

  GeneratedColumn<String> get kitchenIdsJson => $composableBuilder(
    column: $table.kitchenIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get opensDrawer => $composableBuilder(
    column: $table.opensDrawer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PrinterRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $PrinterRowsTable,
          PrinterRow,
          $$PrinterRowsTableFilterComposer,
          $$PrinterRowsTableOrderingComposer,
          $$PrinterRowsTableAnnotationComposer,
          $$PrinterRowsTableCreateCompanionBuilder,
          $$PrinterRowsTableUpdateCompanionBuilder,
          (
            PrinterRow,
            BaseReferences<_$PosDatabase, $PrinterRowsTable, PrinterRow>,
          ),
          PrinterRow,
          PrefetchHooks Function()
        > {
  $$PrinterRowsTableTableManager(_$PosDatabase db, $PrinterRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrinterRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrinterRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrinterRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> paper = const Value.absent(),
                Value<String?> kitchenIdsJson = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> opensDrawer = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PrinterRowsCompanion(
                id: id,
                name: name,
                paper: paper,
                kitchenIdsJson: kitchenIdsJson,
                isDefault: isDefault,
                isActive: isActive,
                opensDrawer: opensDrawer,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> paper = const Value.absent(),
                Value<String?> kitchenIdsJson = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> opensDrawer = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => PrinterRowsCompanion.insert(
                id: id,
                name: name,
                paper: paper,
                kitchenIdsJson: kitchenIdsJson,
                isDefault: isDefault,
                isActive: isActive,
                opensDrawer: opensDrawer,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrinterRowsTable, PrinterRow>(table),
                  BaseReferences<_$PosDatabase, $PrinterRowsTable, PrinterRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrinterRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $PrinterRowsTable,
      PrinterRow,
      $$PrinterRowsTableFilterComposer,
      $$PrinterRowsTableOrderingComposer,
      $$PrinterRowsTableAnnotationComposer,
      $$PrinterRowsTableCreateCompanionBuilder,
      $$PrinterRowsTableUpdateCompanionBuilder,
      (
        PrinterRow,
        BaseReferences<_$PosDatabase, $PrinterRowsTable, PrinterRow>,
      ),
      PrinterRow,
      PrefetchHooks Function()
    >;
typedef $$StaffRowsTableCreateCompanionBuilder = StaffRowsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> email,
  Value<int?> branchId,
  Value<String?> roleName,
  Value<int?> roleId,
  Value<String?> phone,
  Value<bool> hasPin,
  Value<String?> permissionsJson,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  required DateTime updatedAt,
});
typedef $$StaffRowsTableUpdateCompanionBuilder = StaffRowsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> email,
  Value<int?> branchId,
  Value<String?> roleName,
  Value<int?> roleId,
  Value<String?> phone,
  Value<bool> hasPin,
  Value<String?> permissionsJson,
  Value<bool> deleted,
  Value<bool> pendingSync,
  Value<String?> lastError,
  Value<DateTime> updatedAt,
});

class $$StaffRowsTableFilterComposer
    extends Composer<_$PosDatabase, $StaffRowsTable> {
  $$StaffRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleName => $composableBuilder(
    column: $table.roleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roleId => $composableBuilder(
    column: $table.roleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPin => $composableBuilder(
    column: $table.hasPin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StaffRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $StaffRowsTable> {
  $$StaffRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get branchId => $composableBuilder(
    column: $table.branchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleName => $composableBuilder(
    column: $table.roleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roleId => $composableBuilder(
    column: $table.roleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPin => $composableBuilder(
    column: $table.hasPin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $StaffRowsTable> {
  $$StaffRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<int> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get roleName =>
      $composableBuilder(column: $table.roleName, builder: (column) => column);

  GeneratedColumn<int> get roleId =>
      $composableBuilder(column: $table.roleId, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<bool> get hasPin =>
      $composableBuilder(column: $table.hasPin, builder: (column) => column);

  GeneratedColumn<String> get permissionsJson => $composableBuilder(
    column: $table.permissionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StaffRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $StaffRowsTable,
          StaffRow,
          $$StaffRowsTableFilterComposer,
          $$StaffRowsTableOrderingComposer,
          $$StaffRowsTableAnnotationComposer,
          $$StaffRowsTableCreateCompanionBuilder,
          $$StaffRowsTableUpdateCompanionBuilder,
          (StaffRow, BaseReferences<_$PosDatabase, $StaffRowsTable, StaffRow>),
          StaffRow,
          PrefetchHooks Function()
        > {
  $$StaffRowsTableTableManager(_$PosDatabase db, $StaffRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaffRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaffRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaffRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int?> branchId = const Value.absent(),
                Value<String?> roleName = const Value.absent(),
                Value<int?> roleId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<bool> hasPin = const Value.absent(),
                Value<String?> permissionsJson = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => StaffRowsCompanion(
                id: id,
                name: name,
                email: email,
                branchId: branchId,
                roleName: roleName,
                roleId: roleId,
                phone: phone,
                hasPin: hasPin,
                permissionsJson: permissionsJson,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> email = const Value.absent(),
                Value<int?> branchId = const Value.absent(),
                Value<String?> roleName = const Value.absent(),
                Value<int?> roleId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<bool> hasPin = const Value.absent(),
                Value<String?> permissionsJson = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => StaffRowsCompanion.insert(
                id: id,
                name: name,
                email: email,
                branchId: branchId,
                roleName: roleName,
                roleId: roleId,
                phone: phone,
                hasPin: hasPin,
                permissionsJson: permissionsJson,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StaffRowsTable, StaffRow>(table),
                  BaseReferences<_$PosDatabase, $StaffRowsTable, StaffRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StaffRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $StaffRowsTable,
      StaffRow,
      $$StaffRowsTableFilterComposer,
      $$StaffRowsTableOrderingComposer,
      $$StaffRowsTableAnnotationComposer,
      $$StaffRowsTableCreateCompanionBuilder,
      $$StaffRowsTableUpdateCompanionBuilder,
      (StaffRow, BaseReferences<_$PosDatabase, $StaffRowsTable, StaffRow>),
      StaffRow,
      PrefetchHooks Function()
    >;
typedef $$MenuCategoryRowsTableCreateCompanionBuilder =
    MenuCategoryRowsCompanion Function({
      Value<int> id,
      required String name,
      Value<int> sortOrder,
      Value<bool> deleted,
      Value<bool> pendingSync,
      Value<String?> lastError,
      required DateTime updatedAt,
    });
typedef $$MenuCategoryRowsTableUpdateCompanionBuilder =
    MenuCategoryRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<bool> deleted,
      Value<bool> pendingSync,
      Value<String?> lastError,
      Value<DateTime> updatedAt,
    });

class $$MenuCategoryRowsTableFilterComposer
    extends Composer<_$PosDatabase, $MenuCategoryRowsTable> {
  $$MenuCategoryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MenuCategoryRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $MenuCategoryRowsTable> {
  $$MenuCategoryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MenuCategoryRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $MenuCategoryRowsTable> {
  $$MenuCategoryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MenuCategoryRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $MenuCategoryRowsTable,
          MenuCategoryRow,
          $$MenuCategoryRowsTableFilterComposer,
          $$MenuCategoryRowsTableOrderingComposer,
          $$MenuCategoryRowsTableAnnotationComposer,
          $$MenuCategoryRowsTableCreateCompanionBuilder,
          $$MenuCategoryRowsTableUpdateCompanionBuilder,
          (
            MenuCategoryRow,
            BaseReferences<
              _$PosDatabase,
              $MenuCategoryRowsTable,
              MenuCategoryRow
            >,
          ),
          MenuCategoryRow,
          PrefetchHooks Function()
        > {
  $$MenuCategoryRowsTableTableManager(
    _$PosDatabase db,
    $MenuCategoryRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MenuCategoryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MenuCategoryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MenuCategoryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MenuCategoryRowsCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => MenuCategoryRowsCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MenuCategoryRowsTable, MenuCategoryRow>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $MenuCategoryRowsTable,
                    MenuCategoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MenuCategoryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $MenuCategoryRowsTable,
      MenuCategoryRow,
      $$MenuCategoryRowsTableFilterComposer,
      $$MenuCategoryRowsTableOrderingComposer,
      $$MenuCategoryRowsTableAnnotationComposer,
      $$MenuCategoryRowsTableCreateCompanionBuilder,
      $$MenuCategoryRowsTableUpdateCompanionBuilder,
      (
        MenuCategoryRow,
        BaseReferences<_$PosDatabase, $MenuCategoryRowsTable, MenuCategoryRow>,
      ),
      MenuCategoryRow,
      PrefetchHooks Function()
    >;
typedef $$MenuItemRowsTableCreateCompanionBuilder =
    MenuItemRowsCompanion Function({
      Value<int> id,
      Value<int?> categoryId,
      Value<int?> menuId,
      required String name,
      Value<String?> description,
      Value<int> priceMinor,
      Value<bool> isAvailable,
      Value<int> sortOrder,
      Value<bool> deleted,
      Value<bool> pendingSync,
      Value<String?> lastError,
      required DateTime updatedAt,
    });
typedef $$MenuItemRowsTableUpdateCompanionBuilder =
    MenuItemRowsCompanion Function({
      Value<int> id,
      Value<int?> categoryId,
      Value<int?> menuId,
      Value<String> name,
      Value<String?> description,
      Value<int> priceMinor,
      Value<bool> isAvailable,
      Value<int> sortOrder,
      Value<bool> deleted,
      Value<bool> pendingSync,
      Value<String?> lastError,
      Value<DateTime> updatedAt,
    });

class $$MenuItemRowsTableFilterComposer
    extends Composer<_$PosDatabase, $MenuItemRowsTable> {
  $$MenuItemRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get menuId => $composableBuilder(
    column: $table.menuId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MenuItemRowsTableOrderingComposer
    extends Composer<_$PosDatabase, $MenuItemRowsTable> {
  $$MenuItemRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get menuId => $composableBuilder(
    column: $table.menuId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MenuItemRowsTableAnnotationComposer
    extends Composer<_$PosDatabase, $MenuItemRowsTable> {
  $$MenuItemRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get menuId =>
      $composableBuilder(column: $table.menuId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get pendingSync => $composableBuilder(
    column: $table.pendingSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MenuItemRowsTableTableManager
    extends
        RootTableManager<
          _$PosDatabase,
          $MenuItemRowsTable,
          MenuItemRow,
          $$MenuItemRowsTableFilterComposer,
          $$MenuItemRowsTableOrderingComposer,
          $$MenuItemRowsTableAnnotationComposer,
          $$MenuItemRowsTableCreateCompanionBuilder,
          $$MenuItemRowsTableUpdateCompanionBuilder,
          (
            MenuItemRow,
            BaseReferences<_$PosDatabase, $MenuItemRowsTable, MenuItemRow>,
          ),
          MenuItemRow,
          PrefetchHooks Function()
        > {
  $$MenuItemRowsTableTableManager(_$PosDatabase db, $MenuItemRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MenuItemRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MenuItemRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MenuItemRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> menuId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MenuItemRowsCompanion(
                id: id,
                categoryId: categoryId,
                menuId: menuId,
                name: name,
                description: description,
                priceMinor: priceMinor,
                isAvailable: isAvailable,
                sortOrder: sortOrder,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> menuId = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> pendingSync = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime updatedAt,
              }) => MenuItemRowsCompanion.insert(
                id: id,
                categoryId: categoryId,
                menuId: menuId,
                name: name,
                description: description,
                priceMinor: priceMinor,
                isAvailable: isAvailable,
                sortOrder: sortOrder,
                deleted: deleted,
                pendingSync: pendingSync,
                lastError: lastError,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MenuItemRowsTable, MenuItemRow>(table),
                  BaseReferences<
                    _$PosDatabase,
                    $MenuItemRowsTable,
                    MenuItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MenuItemRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$PosDatabase,
      $MenuItemRowsTable,
      MenuItemRow,
      $$MenuItemRowsTableFilterComposer,
      $$MenuItemRowsTableOrderingComposer,
      $$MenuItemRowsTableAnnotationComposer,
      $$MenuItemRowsTableCreateCompanionBuilder,
      $$MenuItemRowsTableUpdateCompanionBuilder,
      (
        MenuItemRow,
        BaseReferences<_$PosDatabase, $MenuItemRowsTable, MenuItemRow>,
      ),
      MenuItemRow,
      PrefetchHooks Function()
    >;

class $PosDatabaseManager {
  final _$PosDatabase _db;
  $PosDatabaseManager(this._db);
  $$KvEntriesTableTableManager get kvEntries =>
      $$KvEntriesTableTableManager(_db, _db.kvEntries);
  $$CachedMenusTableTableManager get cachedMenus =>
      $$CachedMenusTableTableManager(_db, _db.cachedMenus);
  $$CachedCategoriesTableTableManager get cachedCategories =>
      $$CachedCategoriesTableTableManager(_db, _db.cachedCategories);
  $$CachedItemsTableTableManager get cachedItems =>
      $$CachedItemsTableTableManager(_db, _db.cachedItems);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$OfflineOrdersTableTableManager get offlineOrders =>
      $$OfflineOrdersTableTableManager(_db, _db.offlineOrders);
  $$AuditEventsTableTableManager get auditEvents =>
      $$AuditEventsTableTableManager(_db, _db.auditEvents);
  $$StaffCredentialsTableTableManager get staffCredentials =>
      $$StaffCredentialsTableTableManager(_db, _db.staffCredentials);
  $$LicenseTokensTableTableManager get licenseTokens =>
      $$LicenseTokensTableTableManager(_db, _db.licenseTokens);
  $$TaxSettingsRowsTableTableManager get taxSettingsRows =>
      $$TaxSettingsRowsTableTableManager(_db, _db.taxSettingsRows);
  $$TaxRowsTableTableManager get taxRows =>
      $$TaxRowsTableTableManager(_db, _db.taxRows);
  $$ReceiptSettingsRowsTableTableManager get receiptSettingsRows =>
      $$ReceiptSettingsRowsTableTableManager(_db, _db.receiptSettingsRows);
  $$RestaurantProfileRowsTableTableManager get restaurantProfileRows =>
      $$RestaurantProfileRowsTableTableManager(_db, _db.restaurantProfileRows);
  $$RoleRowsTableTableManager get roleRows =>
      $$RoleRowsTableTableManager(_db, _db.roleRows);
  $$AreaRowsTableTableManager get areaRows =>
      $$AreaRowsTableTableManager(_db, _db.areaRows);
  $$TableRowsTableTableManager get tableRows =>
      $$TableRowsTableTableManager(_db, _db.tableRows);
  $$OrderTypeRowsTableTableManager get orderTypeRows =>
      $$OrderTypeRowsTableTableManager(_db, _db.orderTypeRows);
  $$KitchenRowsTableTableManager get kitchenRows =>
      $$KitchenRowsTableTableManager(_db, _db.kitchenRows);
  $$DeliverySettingsRowsTableTableManager get deliverySettingsRows =>
      $$DeliverySettingsRowsTableTableManager(_db, _db.deliverySettingsRows);
  $$PaymentMethodRowsTableTableManager get paymentMethodRows =>
      $$PaymentMethodRowsTableTableManager(_db, _db.paymentMethodRows);
  $$PrinterRowsTableTableManager get printerRows =>
      $$PrinterRowsTableTableManager(_db, _db.printerRows);
  $$StaffRowsTableTableManager get staffRows =>
      $$StaffRowsTableTableManager(_db, _db.staffRows);
  $$MenuCategoryRowsTableTableManager get menuCategoryRows =>
      $$MenuCategoryRowsTableTableManager(_db, _db.menuCategoryRows);
  $$MenuItemRowsTableTableManager get menuItemRows =>
      $$MenuItemRowsTableTableManager(_db, _db.menuItemRows);
}
