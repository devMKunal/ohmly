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
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<String> locked = GeneratedColumn<String>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
  List<GeneratedColumn> get $columns => [levelId, wires, locked, updatedAt];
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
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locked'],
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

  /// Placed wires in order, same JSON as `bestWiring`. Hint wires are in
  /// here too.
  final String wires;

  /// The hint wires among [wires] (locked: Undo leaves them), same JSON.
  /// Added in schema 3.
  final String locked;
  final DateTime updatedAt;
  const LevelDraftRow({
    required this.levelId,
    required this.wires,
    required this.locked,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level_id'] = Variable<String>(levelId);
    map['wires'] = Variable<String>(wires);
    map['locked'] = Variable<String>(locked);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LevelDraftTableCompanion toCompanion(bool nullToAbsent) {
    return LevelDraftTableCompanion(
      levelId: Value(levelId),
      wires: Value(wires),
      locked: Value(locked),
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
      locked: serializer.fromJson<String>(json['locked']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'levelId': serializer.toJson<String>(levelId),
      'wires': serializer.toJson<String>(wires),
      'locked': serializer.toJson<String>(locked),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LevelDraftRow copyWith({
    String? levelId,
    String? wires,
    String? locked,
    DateTime? updatedAt,
  }) => LevelDraftRow(
    levelId: levelId ?? this.levelId,
    wires: wires ?? this.wires,
    locked: locked ?? this.locked,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LevelDraftRow copyWithCompanion(LevelDraftTableCompanion data) {
    return LevelDraftRow(
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      wires: data.wires.present ? data.wires.value : this.wires,
      locked: data.locked.present ? data.locked.value : this.locked,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelDraftRow(')
          ..write('levelId: $levelId, ')
          ..write('wires: $wires, ')
          ..write('locked: $locked, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(levelId, wires, locked, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelDraftRow &&
          other.levelId == this.levelId &&
          other.wires == this.wires &&
          other.locked == this.locked &&
          other.updatedAt == this.updatedAt);
}

class LevelDraftTableCompanion extends UpdateCompanion<LevelDraftRow> {
  final Value<String> levelId;
  final Value<String> wires;
  final Value<String> locked;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LevelDraftTableCompanion({
    this.levelId = const Value.absent(),
    this.wires = const Value.absent(),
    this.locked = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelDraftTableCompanion.insert({
    required String levelId,
    required String wires,
    this.locked = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : levelId = Value(levelId),
       wires = Value(wires),
       updatedAt = Value(updatedAt);
  static Insertable<LevelDraftRow> custom({
    Expression<String>? levelId,
    Expression<String>? wires,
    Expression<String>? locked,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (levelId != null) 'level_id': levelId,
      if (wires != null) 'wires': wires,
      if (locked != null) 'locked': locked,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelDraftTableCompanion copyWith({
    Value<String>? levelId,
    Value<String>? wires,
    Value<String>? locked,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LevelDraftTableCompanion(
      levelId: levelId ?? this.levelId,
      wires: wires ?? this.wires,
      locked: locked ?? this.locked,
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
    if (locked.present) {
      map['locked'] = Variable<String>(locked.value);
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
          ..write('locked: $locked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HintWalletTableTable extends HintWalletTable
    with TableInfo<$HintWalletTableTable, HintWalletRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HintWalletTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeTokensMeta = const VerificationMeta(
    'freeTokens',
  );
  @override
  late final GeneratedColumn<int> freeTokens = GeneratedColumn<int>(
    'free_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bonusTokensMeta = const VerificationMeta(
    'bonusTokens',
  );
  @override
  late final GeneratedColumn<int> bonusTokens = GeneratedColumn<int>(
    'bonus_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refillDayMeta = const VerificationMeta(
    'refillDay',
  );
  @override
  late final GeneratedColumn<int> refillDay = GeneratedColumn<int>(
    'refill_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPlayedDayMeta = const VerificationMeta(
    'lastPlayedDay',
  );
  @override
  late final GeneratedColumn<int> lastPlayedDay = GeneratedColumn<int>(
    'last_played_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    freeTokens,
    bonusTokens,
    refillDay,
    streakDays,
    lastPlayedDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hint_wallet';
  @override
  VerificationContext validateIntegrity(
    Insertable<HintWalletRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('free_tokens')) {
      context.handle(
        _freeTokensMeta,
        freeTokens.isAcceptableOrUnknown(data['free_tokens']!, _freeTokensMeta),
      );
    } else if (isInserting) {
      context.missing(_freeTokensMeta);
    }
    if (data.containsKey('bonus_tokens')) {
      context.handle(
        _bonusTokensMeta,
        bonusTokens.isAcceptableOrUnknown(
          data['bonus_tokens']!,
          _bonusTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bonusTokensMeta);
    }
    if (data.containsKey('refill_day')) {
      context.handle(
        _refillDayMeta,
        refillDay.isAcceptableOrUnknown(data['refill_day']!, _refillDayMeta),
      );
    } else if (isInserting) {
      context.missing(_refillDayMeta);
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_streakDaysMeta);
    }
    if (data.containsKey('last_played_day')) {
      context.handle(
        _lastPlayedDayMeta,
        lastPlayedDay.isAcceptableOrUnknown(
          data['last_played_day']!,
          _lastPlayedDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HintWalletRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HintWalletRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      freeTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_tokens'],
      )!,
      bonusTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus_tokens'],
      )!,
      refillDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refill_day'],
      )!,
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      )!,
      lastPlayedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_played_day'],
      ),
    );
  }

  @override
  $HintWalletTableTable createAlias(String alias) {
    return $HintWalletTableTable(attachedDatabase, alias);
  }
}

class HintWalletRow extends DataClass implements Insertable<HintWalletRow> {
  final int id;

  /// Today's free tokens left.
  final int freeTokens;

  /// Streak tokens, kept across days.
  final int bonusTokens;

  /// The day the free tokens were last topped up.
  final int refillDay;

  /// Days in a row ending on [lastPlayedDay] with a passed Walk · Test.
  final int streakDays;
  final int? lastPlayedDay;
  const HintWalletRow({
    required this.id,
    required this.freeTokens,
    required this.bonusTokens,
    required this.refillDay,
    required this.streakDays,
    this.lastPlayedDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['free_tokens'] = Variable<int>(freeTokens);
    map['bonus_tokens'] = Variable<int>(bonusTokens);
    map['refill_day'] = Variable<int>(refillDay);
    map['streak_days'] = Variable<int>(streakDays);
    if (!nullToAbsent || lastPlayedDay != null) {
      map['last_played_day'] = Variable<int>(lastPlayedDay);
    }
    return map;
  }

  HintWalletTableCompanion toCompanion(bool nullToAbsent) {
    return HintWalletTableCompanion(
      id: Value(id),
      freeTokens: Value(freeTokens),
      bonusTokens: Value(bonusTokens),
      refillDay: Value(refillDay),
      streakDays: Value(streakDays),
      lastPlayedDay: lastPlayedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedDay),
    );
  }

  factory HintWalletRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HintWalletRow(
      id: serializer.fromJson<int>(json['id']),
      freeTokens: serializer.fromJson<int>(json['freeTokens']),
      bonusTokens: serializer.fromJson<int>(json['bonusTokens']),
      refillDay: serializer.fromJson<int>(json['refillDay']),
      streakDays: serializer.fromJson<int>(json['streakDays']),
      lastPlayedDay: serializer.fromJson<int?>(json['lastPlayedDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'freeTokens': serializer.toJson<int>(freeTokens),
      'bonusTokens': serializer.toJson<int>(bonusTokens),
      'refillDay': serializer.toJson<int>(refillDay),
      'streakDays': serializer.toJson<int>(streakDays),
      'lastPlayedDay': serializer.toJson<int?>(lastPlayedDay),
    };
  }

  HintWalletRow copyWith({
    int? id,
    int? freeTokens,
    int? bonusTokens,
    int? refillDay,
    int? streakDays,
    Value<int?> lastPlayedDay = const Value.absent(),
  }) => HintWalletRow(
    id: id ?? this.id,
    freeTokens: freeTokens ?? this.freeTokens,
    bonusTokens: bonusTokens ?? this.bonusTokens,
    refillDay: refillDay ?? this.refillDay,
    streakDays: streakDays ?? this.streakDays,
    lastPlayedDay: lastPlayedDay.present
        ? lastPlayedDay.value
        : this.lastPlayedDay,
  );
  HintWalletRow copyWithCompanion(HintWalletTableCompanion data) {
    return HintWalletRow(
      id: data.id.present ? data.id.value : this.id,
      freeTokens: data.freeTokens.present
          ? data.freeTokens.value
          : this.freeTokens,
      bonusTokens: data.bonusTokens.present
          ? data.bonusTokens.value
          : this.bonusTokens,
      refillDay: data.refillDay.present ? data.refillDay.value : this.refillDay,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      lastPlayedDay: data.lastPlayedDay.present
          ? data.lastPlayedDay.value
          : this.lastPlayedDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HintWalletRow(')
          ..write('id: $id, ')
          ..write('freeTokens: $freeTokens, ')
          ..write('bonusTokens: $bonusTokens, ')
          ..write('refillDay: $refillDay, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastPlayedDay: $lastPlayedDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    freeTokens,
    bonusTokens,
    refillDay,
    streakDays,
    lastPlayedDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HintWalletRow &&
          other.id == this.id &&
          other.freeTokens == this.freeTokens &&
          other.bonusTokens == this.bonusTokens &&
          other.refillDay == this.refillDay &&
          other.streakDays == this.streakDays &&
          other.lastPlayedDay == this.lastPlayedDay);
}

class HintWalletTableCompanion extends UpdateCompanion<HintWalletRow> {
  final Value<int> id;
  final Value<int> freeTokens;
  final Value<int> bonusTokens;
  final Value<int> refillDay;
  final Value<int> streakDays;
  final Value<int?> lastPlayedDay;
  const HintWalletTableCompanion({
    this.id = const Value.absent(),
    this.freeTokens = const Value.absent(),
    this.bonusTokens = const Value.absent(),
    this.refillDay = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastPlayedDay = const Value.absent(),
  });
  HintWalletTableCompanion.insert({
    this.id = const Value.absent(),
    required int freeTokens,
    required int bonusTokens,
    required int refillDay,
    required int streakDays,
    this.lastPlayedDay = const Value.absent(),
  }) : freeTokens = Value(freeTokens),
       bonusTokens = Value(bonusTokens),
       refillDay = Value(refillDay),
       streakDays = Value(streakDays);
  static Insertable<HintWalletRow> custom({
    Expression<int>? id,
    Expression<int>? freeTokens,
    Expression<int>? bonusTokens,
    Expression<int>? refillDay,
    Expression<int>? streakDays,
    Expression<int>? lastPlayedDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (freeTokens != null) 'free_tokens': freeTokens,
      if (bonusTokens != null) 'bonus_tokens': bonusTokens,
      if (refillDay != null) 'refill_day': refillDay,
      if (streakDays != null) 'streak_days': streakDays,
      if (lastPlayedDay != null) 'last_played_day': lastPlayedDay,
    });
  }

  HintWalletTableCompanion copyWith({
    Value<int>? id,
    Value<int>? freeTokens,
    Value<int>? bonusTokens,
    Value<int>? refillDay,
    Value<int>? streakDays,
    Value<int?>? lastPlayedDay,
  }) {
    return HintWalletTableCompanion(
      id: id ?? this.id,
      freeTokens: freeTokens ?? this.freeTokens,
      bonusTokens: bonusTokens ?? this.bonusTokens,
      refillDay: refillDay ?? this.refillDay,
      streakDays: streakDays ?? this.streakDays,
      lastPlayedDay: lastPlayedDay ?? this.lastPlayedDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (freeTokens.present) {
      map['free_tokens'] = Variable<int>(freeTokens.value);
    }
    if (bonusTokens.present) {
      map['bonus_tokens'] = Variable<int>(bonusTokens.value);
    }
    if (refillDay.present) {
      map['refill_day'] = Variable<int>(refillDay.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (lastPlayedDay.present) {
      map['last_played_day'] = Variable<int>(lastPlayedDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HintWalletTableCompanion(')
          ..write('id: $id, ')
          ..write('freeTokens: $freeTokens, ')
          ..write('bonusTokens: $bonusTokens, ')
          ..write('refillDay: $refillDay, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastPlayedDay: $lastPlayedDay')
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
  late final $HintWalletTableTable hintWalletTable = $HintWalletTableTable(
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
    hintWalletTable,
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
      Value<String> locked,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LevelDraftTableTableUpdateCompanionBuilder =
    LevelDraftTableCompanion Function({
      Value<String> levelId,
      Value<String> wires,
      Value<String> locked,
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

  ColumnFilters<String> get locked => $composableBuilder(
    column: $table.locked,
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

  ColumnOrderings<String> get locked => $composableBuilder(
    column: $table.locked,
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

  GeneratedColumn<String> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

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
                Value<String> locked = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LevelDraftTableCompanion(
                levelId: levelId,
                wires: wires,
                locked: locked,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String levelId,
                required String wires,
                Value<String> locked = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LevelDraftTableCompanion.insert(
                levelId: levelId,
                wires: wires,
                locked: locked,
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
typedef $$HintWalletTableTableCreateCompanionBuilder =
    HintWalletTableCompanion Function({
      Value<int> id,
      required int freeTokens,
      required int bonusTokens,
      required int refillDay,
      required int streakDays,
      Value<int?> lastPlayedDay,
    });
typedef $$HintWalletTableTableUpdateCompanionBuilder =
    HintWalletTableCompanion Function({
      Value<int> id,
      Value<int> freeTokens,
      Value<int> bonusTokens,
      Value<int> refillDay,
      Value<int> streakDays,
      Value<int?> lastPlayedDay,
    });

class $$HintWalletTableTableFilterComposer
    extends Composer<_$AppDatabase, $HintWalletTableTable> {
  $$HintWalletTableTableFilterComposer({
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

  ColumnFilters<int> get freeTokens => $composableBuilder(
    column: $table.freeTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonusTokens => $composableBuilder(
    column: $table.bonusTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refillDay => $composableBuilder(
    column: $table.refillDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPlayedDay => $composableBuilder(
    column: $table.lastPlayedDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HintWalletTableTableOrderingComposer
    extends Composer<_$AppDatabase, $HintWalletTableTable> {
  $$HintWalletTableTableOrderingComposer({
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

  ColumnOrderings<int> get freeTokens => $composableBuilder(
    column: $table.freeTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonusTokens => $composableBuilder(
    column: $table.bonusTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refillDay => $composableBuilder(
    column: $table.refillDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPlayedDay => $composableBuilder(
    column: $table.lastPlayedDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HintWalletTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $HintWalletTableTable> {
  $$HintWalletTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get freeTokens => $composableBuilder(
    column: $table.freeTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bonusTokens => $composableBuilder(
    column: $table.bonusTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refillDay =>
      $composableBuilder(column: $table.refillDay, builder: (column) => column);

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPlayedDay => $composableBuilder(
    column: $table.lastPlayedDay,
    builder: (column) => column,
  );
}

class $$HintWalletTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HintWalletTableTable,
          HintWalletRow,
          $$HintWalletTableTableFilterComposer,
          $$HintWalletTableTableOrderingComposer,
          $$HintWalletTableTableAnnotationComposer,
          $$HintWalletTableTableCreateCompanionBuilder,
          $$HintWalletTableTableUpdateCompanionBuilder,
          (
            HintWalletRow,
            BaseReferences<_$AppDatabase, $HintWalletTableTable, HintWalletRow>,
          ),
          HintWalletRow,
          PrefetchHooks Function()
        > {
  $$HintWalletTableTableTableManager(
    _$AppDatabase db,
    $HintWalletTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HintWalletTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HintWalletTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HintWalletTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> freeTokens = const Value.absent(),
                Value<int> bonusTokens = const Value.absent(),
                Value<int> refillDay = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<int?> lastPlayedDay = const Value.absent(),
              }) => HintWalletTableCompanion(
                id: id,
                freeTokens: freeTokens,
                bonusTokens: bonusTokens,
                refillDay: refillDay,
                streakDays: streakDays,
                lastPlayedDay: lastPlayedDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int freeTokens,
                required int bonusTokens,
                required int refillDay,
                required int streakDays,
                Value<int?> lastPlayedDay = const Value.absent(),
              }) => HintWalletTableCompanion.insert(
                id: id,
                freeTokens: freeTokens,
                bonusTokens: bonusTokens,
                refillDay: refillDay,
                streakDays: streakDays,
                lastPlayedDay: lastPlayedDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HintWalletTableTable, HintWalletRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HintWalletTableTable,
                    HintWalletRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HintWalletTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HintWalletTableTable,
      HintWalletRow,
      $$HintWalletTableTableFilterComposer,
      $$HintWalletTableTableOrderingComposer,
      $$HintWalletTableTableAnnotationComposer,
      $$HintWalletTableTableCreateCompanionBuilder,
      $$HintWalletTableTableUpdateCompanionBuilder,
      (
        HintWalletRow,
        BaseReferences<_$AppDatabase, $HintWalletTableTable, HintWalletRow>,
      ),
      HintWalletRow,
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
  $$HintWalletTableTableTableManager get hintWalletTable =>
      $$HintWalletTableTableTableManager(_db, _db.hintWalletTable);
}
