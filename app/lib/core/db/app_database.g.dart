// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LevelProgressTableTable extends LevelProgressTable
    with TableInfo<$LevelProgressTableTable, LevelProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _solvedMeta = const VerificationMeta('solved');
  @override
  late final GeneratedColumn<bool> solved = GeneratedColumn<bool>(
    'solved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("solved" IN (0, 1))',
    ),
  );
  static const VerificationMeta _withinParMeta = const VerificationMeta(
    'withinPar',
  );
  @override
  late final GeneratedColumn<bool> withinPar = GeneratedColumn<bool>(
    'within_par',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("within_par" IN (0, 1))',
    ),
  );
  static const VerificationMeta _noHintsMeta = const VerificationMeta(
    'noHints',
  );
  @override
  late final GeneratedColumn<bool> noHints = GeneratedColumn<bool>(
    'no_hints',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("no_hints" IN (0, 1))',
    ),
  );
  static const VerificationMeta _bestWiresMeta = const VerificationMeta(
    'bestWires',
  );
  @override
  late final GeneratedColumn<int> bestWires = GeneratedColumn<int>(
    'best_wires',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _bestWiringMeta = const VerificationMeta(
    'bestWiring',
  );
  @override
  late final GeneratedColumn<String> bestWiring = GeneratedColumn<String>(
    'best_wiring',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    levelId,
    solved,
    withinPar,
    noHints,
    bestWires,
    updatedAt,
    bestWiring,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('solved')) {
      context.handle(
        _solvedMeta,
        solved.isAcceptableOrUnknown(data['solved']!, _solvedMeta),
      );
    } else if (isInserting) {
      context.missing(_solvedMeta);
    }
    if (data.containsKey('within_par')) {
      context.handle(
        _withinParMeta,
        withinPar.isAcceptableOrUnknown(data['within_par']!, _withinParMeta),
      );
    } else if (isInserting) {
      context.missing(_withinParMeta);
    }
    if (data.containsKey('no_hints')) {
      context.handle(
        _noHintsMeta,
        noHints.isAcceptableOrUnknown(data['no_hints']!, _noHintsMeta),
      );
    } else if (isInserting) {
      context.missing(_noHintsMeta);
    }
    if (data.containsKey('best_wires')) {
      context.handle(
        _bestWiresMeta,
        bestWires.isAcceptableOrUnknown(data['best_wires']!, _bestWiresMeta),
      );
    } else if (isInserting) {
      context.missing(_bestWiresMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('best_wiring')) {
      context.handle(
        _bestWiringMeta,
        bestWiring.isAcceptableOrUnknown(data['best_wiring']!, _bestWiringMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {levelId};
  @override
  LevelProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelProgressRow(
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      solved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}solved'],
      )!,
      withinPar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}within_par'],
      )!,
      noHints: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}no_hints'],
      )!,
      bestWires: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_wires'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      bestWiring: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}best_wiring'],
      )!,
    );
  }

  @override
  $LevelProgressTableTable createAlias(String alias) {
    return $LevelProgressTableTable(attachedDatabase, alias);
  }
}

class LevelProgressRow extends DataClass
    implements Insertable<LevelProgressRow> {
  final String levelId;
  final bool solved;
  final bool withinPar;
  final bool noHints;

  /// Fewest wires placed in a passing run.
  final int bestWires;
  final DateTime updatedAt;

  /// The wires placed in that best run, in order, as JSON
  /// (`[["db.P","s1.C"], ...]`). Added in schema 2.
  final String bestWiring;
  const LevelProgressRow({
    required this.levelId,
    required this.solved,
    required this.withinPar,
    required this.noHints,
    required this.bestWires,
    required this.updatedAt,
    required this.bestWiring,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level_id'] = Variable<String>(levelId);
    map['solved'] = Variable<bool>(solved);
    map['within_par'] = Variable<bool>(withinPar);
    map['no_hints'] = Variable<bool>(noHints);
    map['best_wires'] = Variable<int>(bestWires);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['best_wiring'] = Variable<String>(bestWiring);
    return map;
  }

  LevelProgressTableCompanion toCompanion(bool nullToAbsent) {
    return LevelProgressTableCompanion(
      levelId: Value(levelId),
      solved: Value(solved),
      withinPar: Value(withinPar),
      noHints: Value(noHints),
      bestWires: Value(bestWires),
      updatedAt: Value(updatedAt),
      bestWiring: Value(bestWiring),
    );
  }

  factory LevelProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelProgressRow(
      levelId: serializer.fromJson<String>(json['levelId']),
      solved: serializer.fromJson<bool>(json['solved']),
      withinPar: serializer.fromJson<bool>(json['withinPar']),
      noHints: serializer.fromJson<bool>(json['noHints']),
      bestWires: serializer.fromJson<int>(json['bestWires']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      bestWiring: serializer.fromJson<String>(json['bestWiring']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'levelId': serializer.toJson<String>(levelId),
      'solved': serializer.toJson<bool>(solved),
      'withinPar': serializer.toJson<bool>(withinPar),
      'noHints': serializer.toJson<bool>(noHints),
      'bestWires': serializer.toJson<int>(bestWires),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'bestWiring': serializer.toJson<String>(bestWiring),
    };
  }

  LevelProgressRow copyWith({
    String? levelId,
    bool? solved,
    bool? withinPar,
    bool? noHints,
    int? bestWires,
    DateTime? updatedAt,
    String? bestWiring,
  }) => LevelProgressRow(
    levelId: levelId ?? this.levelId,
    solved: solved ?? this.solved,
    withinPar: withinPar ?? this.withinPar,
    noHints: noHints ?? this.noHints,
    bestWires: bestWires ?? this.bestWires,
    updatedAt: updatedAt ?? this.updatedAt,
    bestWiring: bestWiring ?? this.bestWiring,
  );
  LevelProgressRow copyWithCompanion(LevelProgressTableCompanion data) {
    return LevelProgressRow(
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      solved: data.solved.present ? data.solved.value : this.solved,
      withinPar: data.withinPar.present ? data.withinPar.value : this.withinPar,
      noHints: data.noHints.present ? data.noHints.value : this.noHints,
      bestWires: data.bestWires.present ? data.bestWires.value : this.bestWires,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      bestWiring: data.bestWiring.present
          ? data.bestWiring.value
          : this.bestWiring,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressRow(')
          ..write('levelId: $levelId, ')
          ..write('solved: $solved, ')
          ..write('withinPar: $withinPar, ')
          ..write('noHints: $noHints, ')
          ..write('bestWires: $bestWires, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('bestWiring: $bestWiring')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    levelId,
    solved,
    withinPar,
    noHints,
    bestWires,
    updatedAt,
    bestWiring,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelProgressRow &&
          other.levelId == this.levelId &&
          other.solved == this.solved &&
          other.withinPar == this.withinPar &&
          other.noHints == this.noHints &&
          other.bestWires == this.bestWires &&
          other.updatedAt == this.updatedAt &&
          other.bestWiring == this.bestWiring);
}

class LevelProgressTableCompanion extends UpdateCompanion<LevelProgressRow> {
  final Value<String> levelId;
  final Value<bool> solved;
  final Value<bool> withinPar;
  final Value<bool> noHints;
  final Value<int> bestWires;
  final Value<DateTime> updatedAt;
  final Value<String> bestWiring;
  final Value<int> rowid;
  const LevelProgressTableCompanion({
    this.levelId = const Value.absent(),
    this.solved = const Value.absent(),
    this.withinPar = const Value.absent(),
    this.noHints = const Value.absent(),
    this.bestWires = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.bestWiring = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelProgressTableCompanion.insert({
    required String levelId,
    required bool solved,
    required bool withinPar,
    required bool noHints,
    required int bestWires,
    required DateTime updatedAt,
    this.bestWiring = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : levelId = Value(levelId),
       solved = Value(solved),
       withinPar = Value(withinPar),
       noHints = Value(noHints),
       bestWires = Value(bestWires),
       updatedAt = Value(updatedAt);
  static Insertable<LevelProgressRow> custom({
    Expression<String>? levelId,
    Expression<bool>? solved,
    Expression<bool>? withinPar,
    Expression<bool>? noHints,
    Expression<int>? bestWires,
    Expression<DateTime>? updatedAt,
    Expression<String>? bestWiring,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (levelId != null) 'level_id': levelId,
      if (solved != null) 'solved': solved,
      if (withinPar != null) 'within_par': withinPar,
      if (noHints != null) 'no_hints': noHints,
      if (bestWires != null) 'best_wires': bestWires,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (bestWiring != null) 'best_wiring': bestWiring,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelProgressTableCompanion copyWith({
    Value<String>? levelId,
    Value<bool>? solved,
    Value<bool>? withinPar,
    Value<bool>? noHints,
    Value<int>? bestWires,
    Value<DateTime>? updatedAt,
    Value<String>? bestWiring,
    Value<int>? rowid,
  }) {
    return LevelProgressTableCompanion(
      levelId: levelId ?? this.levelId,
      solved: solved ?? this.solved,
      withinPar: withinPar ?? this.withinPar,
      noHints: noHints ?? this.noHints,
      bestWires: bestWires ?? this.bestWires,
      updatedAt: updatedAt ?? this.updatedAt,
      bestWiring: bestWiring ?? this.bestWiring,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (solved.present) {
      map['solved'] = Variable<bool>(solved.value);
    }
    if (withinPar.present) {
      map['within_par'] = Variable<bool>(withinPar.value);
    }
    if (noHints.present) {
      map['no_hints'] = Variable<bool>(noHints.value);
    }
    if (bestWires.present) {
      map['best_wires'] = Variable<int>(bestWires.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (bestWiring.present) {
      map['best_wiring'] = Variable<String>(bestWiring.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelProgressTableCompanion(')
          ..write('levelId: $levelId, ')
          ..write('solved: $solved, ')
          ..write('withinPar: $withinPar, ')
          ..write('noHints: $noHints, ')
          ..write('bestWires: $bestWires, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('bestWiring: $bestWiring, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetaTableTable extends MetaTable
    with TableInfo<$MetaTableTable, MetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaTableTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaRow> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $MetaTableTable createAlias(String alias) {
    return $MetaTableTable(attachedDatabase, alias);
  }
}

class MetaRow extends DataClass implements Insertable<MetaRow> {
  final String key;
  final String value;
  const MetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  MetaTableCompanion toCompanion(bool nullToAbsent) {
    return MetaTableCompanion(key: Value(key), value: Value(value));
  }

  factory MetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  MetaRow copyWith({String? key, String? value}) =>
      MetaRow(key: key ?? this.key, value: value ?? this.value);
  MetaRow copyWithCompanion(MetaTableCompanion data) {
    return MetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaRow && other.key == this.key && other.value == this.value);
}

class MetaTableCompanion extends UpdateCompanion<MetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const MetaTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<MetaRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return MetaTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetaTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LevelDraftTableTable extends LevelDraftTable
    with TableInfo<$LevelDraftTableTable, LevelDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelDraftTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wiresMeta = const VerificationMeta('wires');
  @override
  late final GeneratedColumn<String> wires = GeneratedColumn<String>(
    'wires',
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
  List<GeneratedColumn> get $columns => [levelId, wires, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_draft';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('wires')) {
      context.handle(
        _wiresMeta,
        wires.isAcceptableOrUnknown(data['wires']!, _wiresMeta),
      );
    } else if (isInserting) {
      context.missing(_wiresMeta);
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
  Set<GeneratedColumn> get $primaryKey => {levelId};
  @override
  LevelDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelDraftRow(
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      wires: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wires'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LevelDraftTableTable createAlias(String alias) {
    return $LevelDraftTableTable(attachedDatabase, alias);
  }
}

class LevelDraftRow extends DataClass implements Insertable<LevelDraftRow> {
  final String levelId;

  /// Placed wires in order, same JSON as `bestWiring`.
  final String wires;
  final DateTime updatedAt;
  const LevelDraftRow({
    required this.levelId,
    required this.wires,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level_id'] = Variable<String>(levelId);
    map['wires'] = Variable<String>(wires);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LevelDraftTableCompanion toCompanion(bool nullToAbsent) {
    return LevelDraftTableCompanion(
      levelId: Value(levelId),
      wires: Value(wires),
      updatedAt: Value(updatedAt),
    );
  }

  factory LevelDraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelDraftRow(
      levelId: serializer.fromJson<String>(json['levelId']),
      wires: serializer.fromJson<String>(json['wires']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'levelId': serializer.toJson<String>(levelId),
      'wires': serializer.toJson<String>(wires),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LevelDraftRow copyWith({
    String? levelId,
    String? wires,
    DateTime? updatedAt,
  }) => LevelDraftRow(
    levelId: levelId ?? this.levelId,
    wires: wires ?? this.wires,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LevelDraftRow copyWithCompanion(LevelDraftTableCompanion data) {
    return LevelDraftRow(
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      wires: data.wires.present ? data.wires.value : this.wires,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelDraftRow(')
          ..write('levelId: $levelId, ')
          ..write('wires: $wires, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(levelId, wires, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelDraftRow &&
          other.levelId == this.levelId &&
          other.wires == this.wires &&
          other.updatedAt == this.updatedAt);
}

class LevelDraftTableCompanion extends UpdateCompanion<LevelDraftRow> {
  final Value<String> levelId;
  final Value<String> wires;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LevelDraftTableCompanion({
    this.levelId = const Value.absent(),
    this.wires = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelDraftTableCompanion.insert({
    required String levelId,
    required String wires,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : levelId = Value(levelId),
       wires = Value(wires),
       updatedAt = Value(updatedAt);
  static Insertable<LevelDraftRow> custom({
    Expression<String>? levelId,
    Expression<String>? wires,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (levelId != null) 'level_id': levelId,
      if (wires != null) 'wires': wires,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelDraftTableCompanion copyWith({
    Value<String>? levelId,
    Value<String>? wires,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LevelDraftTableCompanion(
      levelId: levelId ?? this.levelId,
      wires: wires ?? this.wires,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (wires.present) {
      map['wires'] = Variable<String>(wires.value);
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
    return (StringBuffer('LevelDraftTableCompanion(')
          ..write('levelId: $levelId, ')
          ..write('wires: $wires, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LevelProgressTableTable levelProgressTable =
      $LevelProgressTableTable(this);
  late final $MetaTableTable metaTable = $MetaTableTable(this);
  late final $LevelDraftTableTable levelDraftTable = $LevelDraftTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    levelProgressTable,
    metaTable,
    levelDraftTable,
  ];
}

typedef $$LevelProgressTableTableCreateCompanionBuilder =
    LevelProgressTableCompanion Function({
      required String levelId,
      required bool solved,
      required bool withinPar,
      required bool noHints,
      required int bestWires,
      required DateTime updatedAt,
      Value<String> bestWiring,
      Value<int> rowid,
    });
typedef $$LevelProgressTableTableUpdateCompanionBuilder =
    LevelProgressTableCompanion Function({
      Value<String> levelId,
      Value<bool> solved,
      Value<bool> withinPar,
      Value<bool> noHints,
      Value<int> bestWires,
      Value<DateTime> updatedAt,
      Value<String> bestWiring,
      Value<int> rowid,
    });

class $$LevelProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $LevelProgressTableTable> {
  $$LevelProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get solved => $composableBuilder(
    column: $table.solved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get withinPar => $composableBuilder(
    column: $table.withinPar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get noHints => $composableBuilder(
    column: $table.noHints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestWires => $composableBuilder(
    column: $table.bestWires,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bestWiring => $composableBuilder(
    column: $table.bestWiring,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelProgressTableTable> {
  $$LevelProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get solved => $composableBuilder(
    column: $table.solved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get withinPar => $composableBuilder(
    column: $table.withinPar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get noHints => $composableBuilder(
    column: $table.noHints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestWires => $composableBuilder(
    column: $table.bestWires,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bestWiring => $composableBuilder(
    column: $table.bestWiring,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelProgressTableTable> {
  $$LevelProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<bool> get solved =>
      $composableBuilder(column: $table.solved, builder: (column) => column);

  GeneratedColumn<bool> get withinPar =>
      $composableBuilder(column: $table.withinPar, builder: (column) => column);

  GeneratedColumn<bool> get noHints =>
      $composableBuilder(column: $table.noHints, builder: (column) => column);

  GeneratedColumn<int> get bestWires =>
      $composableBuilder(column: $table.bestWires, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get bestWiring => $composableBuilder(
    column: $table.bestWiring,
    builder: (column) => column,
  );
}

class $$LevelProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelProgressTableTable,
          LevelProgressRow,
          $$LevelProgressTableTableFilterComposer,
          $$LevelProgressTableTableOrderingComposer,
          $$LevelProgressTableTableAnnotationComposer,
          $$LevelProgressTableTableCreateCompanionBuilder,
          $$LevelProgressTableTableUpdateCompanionBuilder,
          (
            LevelProgressRow,
            BaseReferences<
              _$AppDatabase,
              $LevelProgressTableTable,
              LevelProgressRow
            >,
          ),
          LevelProgressRow,
          PrefetchHooks Function()
        > {
  $$LevelProgressTableTableTableManager(
    _$AppDatabase db,
    $LevelProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> levelId = const Value.absent(),
                Value<bool> solved = const Value.absent(),
                Value<bool> withinPar = const Value.absent(),
                Value<bool> noHints = const Value.absent(),
                Value<int> bestWires = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> bestWiring = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressTableCompanion(
                levelId: levelId,
                solved: solved,
                withinPar: withinPar,
                noHints: noHints,
                bestWires: bestWires,
                updatedAt: updatedAt,
                bestWiring: bestWiring,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String levelId,
                required bool solved,
                required bool withinPar,
                required bool noHints,
                required int bestWires,
                required DateTime updatedAt,
                Value<String> bestWiring = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelProgressTableCompanion.insert(
                levelId: levelId,
                solved: solved,
                withinPar: withinPar,
                noHints: noHints,
                bestWires: bestWires,
                updatedAt: updatedAt,
                bestWiring: bestWiring,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelProgressTableTable, LevelProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LevelProgressTableTable,
                    LevelProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelProgressTableTable,
      LevelProgressRow,
      $$LevelProgressTableTableFilterComposer,
      $$LevelProgressTableTableOrderingComposer,
      $$LevelProgressTableTableAnnotationComposer,
      $$LevelProgressTableTableCreateCompanionBuilder,
      $$LevelProgressTableTableUpdateCompanionBuilder,
      (
        LevelProgressRow,
        BaseReferences<
          _$AppDatabase,
          $LevelProgressTableTable,
          LevelProgressRow
        >,
      ),
      LevelProgressRow,
      PrefetchHooks Function()
    >;
typedef $$MetaTableTableCreateCompanionBuilder = MetaTableCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$MetaTableTableUpdateCompanionBuilder = MetaTableCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$MetaTableTableFilterComposer
    extends Composer<_$AppDatabase, $MetaTableTable> {
  $$MetaTableTableFilterComposer({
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
}

class $$MetaTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MetaTableTable> {
  $$MetaTableTableOrderingComposer({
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
}

class $$MetaTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetaTableTable> {
  $$MetaTableTableAnnotationComposer({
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
}

class $$MetaTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetaTableTable,
          MetaRow,
          $$MetaTableTableFilterComposer,
          $$MetaTableTableOrderingComposer,
          $$MetaTableTableAnnotationComposer,
          $$MetaTableTableCreateCompanionBuilder,
          $$MetaTableTableUpdateCompanionBuilder,
          (MetaRow, BaseReferences<_$AppDatabase, $MetaTableTable, MetaRow>),
          MetaRow,
          PrefetchHooks Function()
        > {
  $$MetaTableTableTableManager(_$AppDatabase db, $MetaTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => MetaTableCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaTableTable, MetaRow>(table),
                  BaseReferences<_$AppDatabase, $MetaTableTable, MetaRow>(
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

typedef $$MetaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetaTableTable,
      MetaRow,
      $$MetaTableTableFilterComposer,
      $$MetaTableTableOrderingComposer,
      $$MetaTableTableAnnotationComposer,
      $$MetaTableTableCreateCompanionBuilder,
      $$MetaTableTableUpdateCompanionBuilder,
      (MetaRow, BaseReferences<_$AppDatabase, $MetaTableTable, MetaRow>),
      MetaRow,
      PrefetchHooks Function()
    >;
typedef $$LevelDraftTableTableCreateCompanionBuilder =
    LevelDraftTableCompanion Function({
      required String levelId,
      required String wires,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LevelDraftTableTableUpdateCompanionBuilder =
    LevelDraftTableCompanion Function({
      Value<String> levelId,
      Value<String> wires,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LevelDraftTableTableFilterComposer
    extends Composer<_$AppDatabase, $LevelDraftTableTable> {
  $$LevelDraftTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wires => $composableBuilder(
    column: $table.wires,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelDraftTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelDraftTableTable> {
  $$LevelDraftTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wires => $composableBuilder(
    column: $table.wires,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelDraftTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelDraftTableTable> {
  $$LevelDraftTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<String> get wires =>
      $composableBuilder(column: $table.wires, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LevelDraftTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelDraftTableTable,
          LevelDraftRow,
          $$LevelDraftTableTableFilterComposer,
          $$LevelDraftTableTableOrderingComposer,
          $$LevelDraftTableTableAnnotationComposer,
          $$LevelDraftTableTableCreateCompanionBuilder,
          $$LevelDraftTableTableUpdateCompanionBuilder,
          (
            LevelDraftRow,
            BaseReferences<_$AppDatabase, $LevelDraftTableTable, LevelDraftRow>,
          ),
          LevelDraftRow,
          PrefetchHooks Function()
        > {
  $$LevelDraftTableTableTableManager(
    _$AppDatabase db,
    $LevelDraftTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelDraftTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelDraftTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelDraftTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> levelId = const Value.absent(),
                Value<String> wires = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelDraftTableCompanion(
                levelId: levelId,
                wires: wires,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String levelId,
                required String wires,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LevelDraftTableCompanion.insert(
                levelId: levelId,
                wires: wires,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LevelDraftTableTable, LevelDraftRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LevelDraftTableTable,
                    LevelDraftRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelDraftTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelDraftTableTable,
      LevelDraftRow,
      $$LevelDraftTableTableFilterComposer,
      $$LevelDraftTableTableOrderingComposer,
      $$LevelDraftTableTableAnnotationComposer,
      $$LevelDraftTableTableCreateCompanionBuilder,
      $$LevelDraftTableTableUpdateCompanionBuilder,
      (
        LevelDraftRow,
        BaseReferences<_$AppDatabase, $LevelDraftTableTable, LevelDraftRow>,
      ),
      LevelDraftRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LevelProgressTableTableTableManager get levelProgressTable =>
      $$LevelProgressTableTableTableManager(_db, _db.levelProgressTable);
  $$MetaTableTableTableManager get metaTable =>
      $$MetaTableTableTableManager(_db, _db.metaTable);
  $$LevelDraftTableTableTableManager get levelDraftTable =>
      $$LevelDraftTableTableTableManager(_db, _db.levelDraftTable);
}
