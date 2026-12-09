// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DailyLogTable extends DailyLog
    with TableInfo<$DailyLogTable, DailyLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wakingHrMeta = const VerificationMeta(
    'wakingHr',
  );
  @override
  late final GeneratedColumn<int> wakingHr = GeneratedColumn<int>(
    'waking_hr',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepHMeta = const VerificationMeta('sleepH');
  @override
  late final GeneratedColumn<double> sleepH = GeneratedColumn<double>(
    'sleep_h',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterLMeta = const VerificationMeta('waterL');
  @override
  late final GeneratedColumn<double> waterL = GeneratedColumn<double>(
    'water_l',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cigarettesMeta = const VerificationMeta(
    'cigarettes',
  );
  @override
  late final GeneratedColumn<int> cigarettes = GeneratedColumn<int>(
    'cigarettes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinHitMeta = const VerificationMeta(
    'proteinHit',
  );
  @override
  late final GeneratedColumn<bool> proteinHit = GeneratedColumn<bool>(
    'protein_hit',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("protein_hit" IN (0, 1))',
    ),
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energy_1_10Meta = const VerificationMeta(
    'energy_1_10',
  );
  @override
  late final GeneratedColumn<int> energy_1_10 = GeneratedColumn<int>(
    'energy_1_10',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedtimeMeta = const VerificationMeta(
    'bedtime',
  );
  @override
  late final GeneratedColumn<String> bedtime = GeneratedColumn<String>(
    'bedtime',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wakeTimeMeta = const VerificationMeta(
    'wakeTime',
  );
  @override
  late final GeneratedColumn<String> wakeTime = GeneratedColumn<String>(
    'wake_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    weightKg,
    wakingHr,
    sleepH,
    steps,
    waterL,
    cigarettes,
    proteinHit,
    kcal,
    energy_1_10,
    notes,
    bedtime,
    wakeTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('waking_hr')) {
      context.handle(
        _wakingHrMeta,
        wakingHr.isAcceptableOrUnknown(data['waking_hr']!, _wakingHrMeta),
      );
    }
    if (data.containsKey('sleep_h')) {
      context.handle(
        _sleepHMeta,
        sleepH.isAcceptableOrUnknown(data['sleep_h']!, _sleepHMeta),
      );
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('water_l')) {
      context.handle(
        _waterLMeta,
        waterL.isAcceptableOrUnknown(data['water_l']!, _waterLMeta),
      );
    }
    if (data.containsKey('cigarettes')) {
      context.handle(
        _cigarettesMeta,
        cigarettes.isAcceptableOrUnknown(data['cigarettes']!, _cigarettesMeta),
      );
    }
    if (data.containsKey('protein_hit')) {
      context.handle(
        _proteinHitMeta,
        proteinHit.isAcceptableOrUnknown(data['protein_hit']!, _proteinHitMeta),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('energy_1_10')) {
      context.handle(
        _energy_1_10Meta,
        energy_1_10.isAcceptableOrUnknown(
          data['energy_1_10']!,
          _energy_1_10Meta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('bedtime')) {
      context.handle(
        _bedtimeMeta,
        bedtime.isAcceptableOrUnknown(data['bedtime']!, _bedtimeMeta),
      );
    }
    if (data.containsKey('wake_time')) {
      context.handle(
        _wakeTimeMeta,
        wakeTime.isAcceptableOrUnknown(data['wake_time']!, _wakeTimeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DailyLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyLogData(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      wakingHr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waking_hr'],
      ),
      sleepH: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_h'],
      ),
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      ),
      waterL: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_l'],
      ),
      cigarettes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cigarettes'],
      ),
      proteinHit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}protein_hit'],
      ),
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
      energy_1_10: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy_1_10'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      bedtime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bedtime'],
      ),
      wakeTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wake_time'],
      ),
    );
  }

  @override
  $DailyLogTable createAlias(String alias) {
    return $DailyLogTable(attachedDatabase, alias);
  }
}

class DailyLogData extends DataClass implements Insertable<DailyLogData> {
  final String date;
  final double? weightKg;
  final int? wakingHr;
  final double? sleepH;
  final int? steps;
  final double? waterL;
  final int? cigarettes;
  final bool? proteinHit;
  final int? kcal;
  final int? energy_1_10;
  final String? notes;
  final String? bedtime;
  final String? wakeTime;
  const DailyLogData({
    required this.date,
    this.weightKg,
    this.wakingHr,
    this.sleepH,
    this.steps,
    this.waterL,
    this.cigarettes,
    this.proteinHit,
    this.kcal,
    this.energy_1_10,
    this.notes,
    this.bedtime,
    this.wakeTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || wakingHr != null) {
      map['waking_hr'] = Variable<int>(wakingHr);
    }
    if (!nullToAbsent || sleepH != null) {
      map['sleep_h'] = Variable<double>(sleepH);
    }
    if (!nullToAbsent || steps != null) {
      map['steps'] = Variable<int>(steps);
    }
    if (!nullToAbsent || waterL != null) {
      map['water_l'] = Variable<double>(waterL);
    }
    if (!nullToAbsent || cigarettes != null) {
      map['cigarettes'] = Variable<int>(cigarettes);
    }
    if (!nullToAbsent || proteinHit != null) {
      map['protein_hit'] = Variable<bool>(proteinHit);
    }
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    if (!nullToAbsent || energy_1_10 != null) {
      map['energy_1_10'] = Variable<int>(energy_1_10);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || bedtime != null) {
      map['bedtime'] = Variable<String>(bedtime);
    }
    if (!nullToAbsent || wakeTime != null) {
      map['wake_time'] = Variable<String>(wakeTime);
    }
    return map;
  }

  DailyLogCompanion toCompanion(bool nullToAbsent) {
    return DailyLogCompanion(
      date: Value(date),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      wakingHr: wakingHr == null && nullToAbsent
          ? const Value.absent()
          : Value(wakingHr),
      sleepH: sleepH == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepH),
      steps: steps == null && nullToAbsent
          ? const Value.absent()
          : Value(steps),
      waterL: waterL == null && nullToAbsent
          ? const Value.absent()
          : Value(waterL),
      cigarettes: cigarettes == null && nullToAbsent
          ? const Value.absent()
          : Value(cigarettes),
      proteinHit: proteinHit == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinHit),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      energy_1_10: energy_1_10 == null && nullToAbsent
          ? const Value.absent()
          : Value(energy_1_10),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      bedtime: bedtime == null && nullToAbsent
          ? const Value.absent()
          : Value(bedtime),
      wakeTime: wakeTime == null && nullToAbsent
          ? const Value.absent()
          : Value(wakeTime),
    );
  }

  factory DailyLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyLogData(
      date: serializer.fromJson<String>(json['date']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      wakingHr: serializer.fromJson<int?>(json['wakingHr']),
      sleepH: serializer.fromJson<double?>(json['sleepH']),
      steps: serializer.fromJson<int?>(json['steps']),
      waterL: serializer.fromJson<double?>(json['waterL']),
      cigarettes: serializer.fromJson<int?>(json['cigarettes']),
      proteinHit: serializer.fromJson<bool?>(json['proteinHit']),
      kcal: serializer.fromJson<int?>(json['kcal']),
      energy_1_10: serializer.fromJson<int?>(json['energy_1_10']),
      notes: serializer.fromJson<String?>(json['notes']),
      bedtime: serializer.fromJson<String?>(json['bedtime']),
      wakeTime: serializer.fromJson<String?>(json['wakeTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'weightKg': serializer.toJson<double?>(weightKg),
      'wakingHr': serializer.toJson<int?>(wakingHr),
      'sleepH': serializer.toJson<double?>(sleepH),
      'steps': serializer.toJson<int?>(steps),
      'waterL': serializer.toJson<double?>(waterL),
      'cigarettes': serializer.toJson<int?>(cigarettes),
      'proteinHit': serializer.toJson<bool?>(proteinHit),
      'kcal': serializer.toJson<int?>(kcal),
      'energy_1_10': serializer.toJson<int?>(energy_1_10),
      'notes': serializer.toJson<String?>(notes),
      'bedtime': serializer.toJson<String?>(bedtime),
      'wakeTime': serializer.toJson<String?>(wakeTime),
    };
  }

  DailyLogData copyWith({
    String? date,
    Value<double?> weightKg = const Value.absent(),
    Value<int?> wakingHr = const Value.absent(),
    Value<double?> sleepH = const Value.absent(),
    Value<int?> steps = const Value.absent(),
    Value<double?> waterL = const Value.absent(),
    Value<int?> cigarettes = const Value.absent(),
    Value<bool?> proteinHit = const Value.absent(),
    Value<int?> kcal = const Value.absent(),
    Value<int?> energy_1_10 = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> bedtime = const Value.absent(),
    Value<String?> wakeTime = const Value.absent(),
  }) => DailyLogData(
    date: date ?? this.date,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    wakingHr: wakingHr.present ? wakingHr.value : this.wakingHr,
    sleepH: sleepH.present ? sleepH.value : this.sleepH,
    steps: steps.present ? steps.value : this.steps,
    waterL: waterL.present ? waterL.value : this.waterL,
    cigarettes: cigarettes.present ? cigarettes.value : this.cigarettes,
    proteinHit: proteinHit.present ? proteinHit.value : this.proteinHit,
    kcal: kcal.present ? kcal.value : this.kcal,
    energy_1_10: energy_1_10.present ? energy_1_10.value : this.energy_1_10,
    notes: notes.present ? notes.value : this.notes,
    bedtime: bedtime.present ? bedtime.value : this.bedtime,
    wakeTime: wakeTime.present ? wakeTime.value : this.wakeTime,
  );
  DailyLogData copyWithCompanion(DailyLogCompanion data) {
    return DailyLogData(
      date: data.date.present ? data.date.value : this.date,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      wakingHr: data.wakingHr.present ? data.wakingHr.value : this.wakingHr,
      sleepH: data.sleepH.present ? data.sleepH.value : this.sleepH,
      steps: data.steps.present ? data.steps.value : this.steps,
      waterL: data.waterL.present ? data.waterL.value : this.waterL,
      cigarettes: data.cigarettes.present
          ? data.cigarettes.value
          : this.cigarettes,
      proteinHit: data.proteinHit.present
          ? data.proteinHit.value
          : this.proteinHit,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      energy_1_10: data.energy_1_10.present
          ? data.energy_1_10.value
          : this.energy_1_10,
      notes: data.notes.present ? data.notes.value : this.notes,
      bedtime: data.bedtime.present ? data.bedtime.value : this.bedtime,
      wakeTime: data.wakeTime.present ? data.wakeTime.value : this.wakeTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyLogData(')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('wakingHr: $wakingHr, ')
          ..write('sleepH: $sleepH, ')
          ..write('steps: $steps, ')
          ..write('waterL: $waterL, ')
          ..write('cigarettes: $cigarettes, ')
          ..write('proteinHit: $proteinHit, ')
          ..write('kcal: $kcal, ')
          ..write('energy_1_10: $energy_1_10, ')
          ..write('notes: $notes, ')
          ..write('bedtime: $bedtime, ')
          ..write('wakeTime: $wakeTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    weightKg,
    wakingHr,
    sleepH,
    steps,
    waterL,
    cigarettes,
    proteinHit,
    kcal,
    energy_1_10,
    notes,
    bedtime,
    wakeTime,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyLogData &&
          other.date == this.date &&
          other.weightKg == this.weightKg &&
          other.wakingHr == this.wakingHr &&
          other.sleepH == this.sleepH &&
          other.steps == this.steps &&
          other.waterL == this.waterL &&
          other.cigarettes == this.cigarettes &&
          other.proteinHit == this.proteinHit &&
          other.kcal == this.kcal &&
          other.energy_1_10 == this.energy_1_10 &&
          other.notes == this.notes &&
          other.bedtime == this.bedtime &&
          other.wakeTime == this.wakeTime);
}

class DailyLogCompanion extends UpdateCompanion<DailyLogData> {
  final Value<String> date;
  final Value<double?> weightKg;
  final Value<int?> wakingHr;
  final Value<double?> sleepH;
  final Value<int?> steps;
  final Value<double?> waterL;
  final Value<int?> cigarettes;
  final Value<bool?> proteinHit;
  final Value<int?> kcal;
  final Value<int?> energy_1_10;
  final Value<String?> notes;
  final Value<String?> bedtime;
  final Value<String?> wakeTime;
  final Value<int> rowid;
  const DailyLogCompanion({
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.wakingHr = const Value.absent(),
    this.sleepH = const Value.absent(),
    this.steps = const Value.absent(),
    this.waterL = const Value.absent(),
    this.cigarettes = const Value.absent(),
    this.proteinHit = const Value.absent(),
    this.kcal = const Value.absent(),
    this.energy_1_10 = const Value.absent(),
    this.notes = const Value.absent(),
    this.bedtime = const Value.absent(),
    this.wakeTime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyLogCompanion.insert({
    required String date,
    this.weightKg = const Value.absent(),
    this.wakingHr = const Value.absent(),
    this.sleepH = const Value.absent(),
    this.steps = const Value.absent(),
    this.waterL = const Value.absent(),
    this.cigarettes = const Value.absent(),
    this.proteinHit = const Value.absent(),
    this.kcal = const Value.absent(),
    this.energy_1_10 = const Value.absent(),
    this.notes = const Value.absent(),
    this.bedtime = const Value.absent(),
    this.wakeTime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DailyLogData> custom({
    Expression<String>? date,
    Expression<double>? weightKg,
    Expression<int>? wakingHr,
    Expression<double>? sleepH,
    Expression<int>? steps,
    Expression<double>? waterL,
    Expression<int>? cigarettes,
    Expression<bool>? proteinHit,
    Expression<int>? kcal,
    Expression<int>? energy_1_10,
    Expression<String>? notes,
    Expression<String>? bedtime,
    Expression<String>? wakeTime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
      if (wakingHr != null) 'waking_hr': wakingHr,
      if (sleepH != null) 'sleep_h': sleepH,
      if (steps != null) 'steps': steps,
      if (waterL != null) 'water_l': waterL,
      if (cigarettes != null) 'cigarettes': cigarettes,
      if (proteinHit != null) 'protein_hit': proteinHit,
      if (kcal != null) 'kcal': kcal,
      if (energy_1_10 != null) 'energy_1_10': energy_1_10,
      if (notes != null) 'notes': notes,
      if (bedtime != null) 'bedtime': bedtime,
      if (wakeTime != null) 'wake_time': wakeTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyLogCompanion copyWith({
    Value<String>? date,
    Value<double?>? weightKg,
    Value<int?>? wakingHr,
    Value<double?>? sleepH,
    Value<int?>? steps,
    Value<double?>? waterL,
    Value<int?>? cigarettes,
    Value<bool?>? proteinHit,
    Value<int?>? kcal,
    Value<int?>? energy_1_10,
    Value<String?>? notes,
    Value<String?>? bedtime,
    Value<String?>? wakeTime,
    Value<int>? rowid,
  }) {
    return DailyLogCompanion(
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      wakingHr: wakingHr ?? this.wakingHr,
      sleepH: sleepH ?? this.sleepH,
      steps: steps ?? this.steps,
      waterL: waterL ?? this.waterL,
      cigarettes: cigarettes ?? this.cigarettes,
      proteinHit: proteinHit ?? this.proteinHit,
      kcal: kcal ?? this.kcal,
      energy_1_10: energy_1_10 ?? this.energy_1_10,
      notes: notes ?? this.notes,
      bedtime: bedtime ?? this.bedtime,
      wakeTime: wakeTime ?? this.wakeTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (wakingHr.present) {
      map['waking_hr'] = Variable<int>(wakingHr.value);
    }
    if (sleepH.present) {
      map['sleep_h'] = Variable<double>(sleepH.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (waterL.present) {
      map['water_l'] = Variable<double>(waterL.value);
    }
    if (cigarettes.present) {
      map['cigarettes'] = Variable<int>(cigarettes.value);
    }
    if (proteinHit.present) {
      map['protein_hit'] = Variable<bool>(proteinHit.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (energy_1_10.present) {
      map['energy_1_10'] = Variable<int>(energy_1_10.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (bedtime.present) {
      map['bedtime'] = Variable<String>(bedtime.value);
    }
    if (wakeTime.present) {
      map['wake_time'] = Variable<String>(wakeTime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyLogCompanion(')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('wakingHr: $wakingHr, ')
          ..write('sleepH: $sleepH, ')
          ..write('steps: $steps, ')
          ..write('waterL: $waterL, ')
          ..write('cigarettes: $cigarettes, ')
          ..write('proteinHit: $proteinHit, ')
          ..write('kcal: $kcal, ')
          ..write('energy_1_10: $energy_1_10, ')
          ..write('notes: $notes, ')
          ..write('bedtime: $bedtime, ')
          ..write('wakeTime: $wakeTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionTable extends WorkoutSession
    with TableInfo<$WorkoutSessionTable, WorkoutSessionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<int> phase = GeneratedColumn<int>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekMeta = const VerificationMeta('week');
  @override
  late final GeneratedColumn<int> week = GeneratedColumn<int>(
    'week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeloadMeta = const VerificationMeta(
    'isDeload',
  );
  @override
  late final GeneratedColumn<bool> isDeload = GeneratedColumn<bool>(
    'is_deload',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deload" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLightDayMeta = const VerificationMeta(
    'isLightDay',
  );
  @override
  late final GeneratedColumn<bool> isLightDay = GeneratedColumn<bool>(
    'is_light_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_light_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endReasonMeta = const VerificationMeta(
    'endReason',
  );
  @override
  late final GeneratedColumn<String> endReason = GeneratedColumn<String>(
    'end_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    workoutId,
    phase,
    week,
    isDeload,
    isLightDay,
    startedAt,
    finishedAt,
    notes,
    energy,
    endReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSessionData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('week')) {
      context.handle(
        _weekMeta,
        week.isAcceptableOrUnknown(data['week']!, _weekMeta),
      );
    } else if (isInserting) {
      context.missing(_weekMeta);
    }
    if (data.containsKey('is_deload')) {
      context.handle(
        _isDeloadMeta,
        isDeload.isAcceptableOrUnknown(data['is_deload']!, _isDeloadMeta),
      );
    }
    if (data.containsKey('is_light_day')) {
      context.handle(
        _isLightDayMeta,
        isLightDay.isAcceptableOrUnknown(
          data['is_light_day']!,
          _isLightDayMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    }
    if (data.containsKey('end_reason')) {
      context.handle(
        _endReasonMeta,
        endReason.isAcceptableOrUnknown(data['end_reason']!, _endReasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSessionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSessionData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}phase'],
      )!,
      week: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week'],
      )!,
      isDeload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deload'],
      )!,
      isLightDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_light_day'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy'],
      ),
      endReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_reason'],
      ),
    );
  }

  @override
  $WorkoutSessionTable createAlias(String alias) {
    return $WorkoutSessionTable(attachedDatabase, alias);
  }
}

class WorkoutSessionData extends DataClass
    implements Insertable<WorkoutSessionData> {
  final int id;
  final String date;
  final String workoutId;
  final int phase;
  final int week;
  final bool isDeload;
  final bool isLightDay;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final String? notes;
  final int? energy;
  final String? endReason;
  const WorkoutSessionData({
    required this.id,
    required this.date,
    required this.workoutId,
    required this.phase,
    required this.week,
    required this.isDeload,
    required this.isLightDay,
    required this.startedAt,
    this.finishedAt,
    this.notes,
    this.energy,
    this.endReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['workout_id'] = Variable<String>(workoutId);
    map['phase'] = Variable<int>(phase);
    map['week'] = Variable<int>(week);
    map['is_deload'] = Variable<bool>(isDeload);
    map['is_light_day'] = Variable<bool>(isLightDay);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<int>(energy);
    }
    if (!nullToAbsent || endReason != null) {
      map['end_reason'] = Variable<String>(endReason);
    }
    return map;
  }

  WorkoutSessionCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionCompanion(
      id: Value(id),
      date: Value(date),
      workoutId: Value(workoutId),
      phase: Value(phase),
      week: Value(week),
      isDeload: Value(isDeload),
      isLightDay: Value(isLightDay),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
      endReason: endReason == null && nullToAbsent
          ? const Value.absent()
          : Value(endReason),
    );
  }

  factory WorkoutSessionData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSessionData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      phase: serializer.fromJson<int>(json['phase']),
      week: serializer.fromJson<int>(json['week']),
      isDeload: serializer.fromJson<bool>(json['isDeload']),
      isLightDay: serializer.fromJson<bool>(json['isLightDay']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      energy: serializer.fromJson<int?>(json['energy']),
      endReason: serializer.fromJson<String?>(json['endReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'workoutId': serializer.toJson<String>(workoutId),
      'phase': serializer.toJson<int>(phase),
      'week': serializer.toJson<int>(week),
      'isDeload': serializer.toJson<bool>(isDeload),
      'isLightDay': serializer.toJson<bool>(isLightDay),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'notes': serializer.toJson<String?>(notes),
      'energy': serializer.toJson<int?>(energy),
      'endReason': serializer.toJson<String?>(endReason),
    };
  }

  WorkoutSessionData copyWith({
    int? id,
    String? date,
    String? workoutId,
    int? phase,
    int? week,
    bool? isDeload,
    bool? isLightDay,
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<int?> energy = const Value.absent(),
    Value<String?> endReason = const Value.absent(),
  }) => WorkoutSessionData(
    id: id ?? this.id,
    date: date ?? this.date,
    workoutId: workoutId ?? this.workoutId,
    phase: phase ?? this.phase,
    week: week ?? this.week,
    isDeload: isDeload ?? this.isDeload,
    isLightDay: isLightDay ?? this.isLightDay,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    notes: notes.present ? notes.value : this.notes,
    energy: energy.present ? energy.value : this.energy,
    endReason: endReason.present ? endReason.value : this.endReason,
  );
  WorkoutSessionData copyWithCompanion(WorkoutSessionCompanion data) {
    return WorkoutSessionData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      phase: data.phase.present ? data.phase.value : this.phase,
      week: data.week.present ? data.week.value : this.week,
      isDeload: data.isDeload.present ? data.isDeload.value : this.isDeload,
      isLightDay: data.isLightDay.present
          ? data.isLightDay.value
          : this.isLightDay,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      energy: data.energy.present ? data.energy.value : this.energy,
      endReason: data.endReason.present ? data.endReason.value : this.endReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('workoutId: $workoutId, ')
          ..write('phase: $phase, ')
          ..write('week: $week, ')
          ..write('isDeload: $isDeload, ')
          ..write('isLightDay: $isLightDay, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('notes: $notes, ')
          ..write('energy: $energy, ')
          ..write('endReason: $endReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    workoutId,
    phase,
    week,
    isDeload,
    isLightDay,
    startedAt,
    finishedAt,
    notes,
    energy,
    endReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSessionData &&
          other.id == this.id &&
          other.date == this.date &&
          other.workoutId == this.workoutId &&
          other.phase == this.phase &&
          other.week == this.week &&
          other.isDeload == this.isDeload &&
          other.isLightDay == this.isLightDay &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.notes == this.notes &&
          other.energy == this.energy &&
          other.endReason == this.endReason);
}

class WorkoutSessionCompanion extends UpdateCompanion<WorkoutSessionData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> workoutId;
  final Value<int> phase;
  final Value<int> week;
  final Value<bool> isDeload;
  final Value<bool> isLightDay;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<String?> notes;
  final Value<int?> energy;
  final Value<String?> endReason;
  const WorkoutSessionCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.phase = const Value.absent(),
    this.week = const Value.absent(),
    this.isDeload = const Value.absent(),
    this.isLightDay = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.energy = const Value.absent(),
    this.endReason = const Value.absent(),
  });
  WorkoutSessionCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String workoutId,
    required int phase,
    required int week,
    this.isDeload = const Value.absent(),
    this.isLightDay = const Value.absent(),
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.energy = const Value.absent(),
    this.endReason = const Value.absent(),
  }) : date = Value(date),
       workoutId = Value(workoutId),
       phase = Value(phase),
       week = Value(week),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSessionData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? workoutId,
    Expression<int>? phase,
    Expression<int>? week,
    Expression<bool>? isDeload,
    Expression<bool>? isLightDay,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<String>? notes,
    Expression<int>? energy,
    Expression<String>? endReason,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (workoutId != null) 'workout_id': workoutId,
      if (phase != null) 'phase': phase,
      if (week != null) 'week': week,
      if (isDeload != null) 'is_deload': isDeload,
      if (isLightDay != null) 'is_light_day': isLightDay,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (notes != null) 'notes': notes,
      if (energy != null) 'energy': energy,
      if (endReason != null) 'end_reason': endReason,
    });
  }

  WorkoutSessionCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? workoutId,
    Value<int>? phase,
    Value<int>? week,
    Value<bool>? isDeload,
    Value<bool>? isLightDay,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<String?>? notes,
    Value<int?>? energy,
    Value<String?>? endReason,
  }) {
    return WorkoutSessionCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      workoutId: workoutId ?? this.workoutId,
      phase: phase ?? this.phase,
      week: week ?? this.week,
      isDeload: isDeload ?? this.isDeload,
      isLightDay: isLightDay ?? this.isLightDay,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      notes: notes ?? this.notes,
      energy: energy ?? this.energy,
      endReason: endReason ?? this.endReason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (phase.present) {
      map['phase'] = Variable<int>(phase.value);
    }
    if (week.present) {
      map['week'] = Variable<int>(week.value);
    }
    if (isDeload.present) {
      map['is_deload'] = Variable<bool>(isDeload.value);
    }
    if (isLightDay.present) {
      map['is_light_day'] = Variable<bool>(isLightDay.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    if (endReason.present) {
      map['end_reason'] = Variable<String>(endReason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('workoutId: $workoutId, ')
          ..write('phase: $phase, ')
          ..write('week: $week, ')
          ..write('isDeload: $isDeload, ')
          ..write('isLightDay: $isLightDay, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('notes: $notes, ')
          ..write('energy: $energy, ')
          ..write('endReason: $endReason')
          ..write(')'))
        .toString();
  }
}

class $SetLogTable extends SetLog with TableInfo<$SetLogTable, SetLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_session (id)',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setNoMeta = const VerificationMeta('setNo');
  @override
  late final GeneratedColumn<int> setNo = GeneratedColumn<int>(
    'set_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSubstituteMeta = const VerificationMeta(
    'isSubstitute',
  );
  @override
  late final GeneratedColumn<bool> isSubstitute = GeneratedColumn<bool>(
    'is_substitute',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_substitute" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    setNo,
    weightKg,
    reps,
    seconds,
    rpe,
    isSubstitute,
    loggedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'set_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('set_no')) {
      context.handle(
        _setNoMeta,
        setNo.isAcceptableOrUnknown(data['set_no']!, _setNoMeta),
      );
    } else if (isInserting) {
      context.missing(_setNoMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('is_substitute')) {
      context.handle(
        _isSubstituteMeta,
        isSubstitute.isAcceptableOrUnknown(
          data['is_substitute']!,
          _isSubstituteMeta,
        ),
      );
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SetLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      setNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_no'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      isSubstitute: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_substitute'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      ),
    );
  }

  @override
  $SetLogTable createAlias(String alias) {
    return $SetLogTable(attachedDatabase, alias);
  }
}

class SetLogData extends DataClass implements Insertable<SetLogData> {
  final int id;
  final int sessionId;
  final String exerciseId;
  final int setNo;
  final double? weightKg;
  final int? reps;
  final int? seconds;
  final double? rpe;
  final bool isSubstitute;
  final DateTime? loggedAt;
  const SetLogData({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.setNo,
    this.weightKg,
    this.reps,
    this.seconds,
    this.rpe,
    required this.isSubstitute,
    this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['set_no'] = Variable<int>(setNo);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    map['is_substitute'] = Variable<bool>(isSubstitute);
    if (!nullToAbsent || loggedAt != null) {
      map['logged_at'] = Variable<DateTime>(loggedAt);
    }
    return map;
  }

  SetLogCompanion toCompanion(bool nullToAbsent) {
    return SetLogCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      setNo: Value(setNo),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      isSubstitute: Value(isSubstitute),
      loggedAt: loggedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(loggedAt),
    );
  }

  factory SetLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetLogData(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      setNo: serializer.fromJson<int>(json['setNo']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      reps: serializer.fromJson<int?>(json['reps']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      isSubstitute: serializer.fromJson<bool>(json['isSubstitute']),
      loggedAt: serializer.fromJson<DateTime?>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'setNo': serializer.toJson<int>(setNo),
      'weightKg': serializer.toJson<double?>(weightKg),
      'reps': serializer.toJson<int?>(reps),
      'seconds': serializer.toJson<int?>(seconds),
      'rpe': serializer.toJson<double?>(rpe),
      'isSubstitute': serializer.toJson<bool>(isSubstitute),
      'loggedAt': serializer.toJson<DateTime?>(loggedAt),
    };
  }

  SetLogData copyWith({
    int? id,
    int? sessionId,
    String? exerciseId,
    int? setNo,
    Value<double?> weightKg = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    Value<double?> rpe = const Value.absent(),
    bool? isSubstitute,
    Value<DateTime?> loggedAt = const Value.absent(),
  }) => SetLogData(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    setNo: setNo ?? this.setNo,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    reps: reps.present ? reps.value : this.reps,
    seconds: seconds.present ? seconds.value : this.seconds,
    rpe: rpe.present ? rpe.value : this.rpe,
    isSubstitute: isSubstitute ?? this.isSubstitute,
    loggedAt: loggedAt.present ? loggedAt.value : this.loggedAt,
  );
  SetLogData copyWithCompanion(SetLogCompanion data) {
    return SetLogData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      setNo: data.setNo.present ? data.setNo.value : this.setNo,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      isSubstitute: data.isSubstitute.present
          ? data.isSubstitute.value
          : this.isSubstitute,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetLogData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNo: $setNo, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('rpe: $rpe, ')
          ..write('isSubstitute: $isSubstitute, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    exerciseId,
    setNo,
    weightKg,
    reps,
    seconds,
    rpe,
    isSubstitute,
    loggedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetLogData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.setNo == this.setNo &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.seconds == this.seconds &&
          other.rpe == this.rpe &&
          other.isSubstitute == this.isSubstitute &&
          other.loggedAt == this.loggedAt);
}

class SetLogCompanion extends UpdateCompanion<SetLogData> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<String> exerciseId;
  final Value<int> setNo;
  final Value<double?> weightKg;
  final Value<int?> reps;
  final Value<int?> seconds;
  final Value<double?> rpe;
  final Value<bool> isSubstitute;
  final Value<DateTime?> loggedAt;
  const SetLogCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.setNo = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rpe = const Value.absent(),
    this.isSubstitute = const Value.absent(),
    this.loggedAt = const Value.absent(),
  });
  SetLogCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required String exerciseId,
    required int setNo,
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rpe = const Value.absent(),
    this.isSubstitute = const Value.absent(),
    this.loggedAt = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       setNo = Value(setNo);
  static Insertable<SetLogData> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? exerciseId,
    Expression<int>? setNo,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? seconds,
    Expression<double>? rpe,
    Expression<bool>? isSubstitute,
    Expression<DateTime>? loggedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (setNo != null) 'set_no': setNo,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (seconds != null) 'seconds': seconds,
      if (rpe != null) 'rpe': rpe,
      if (isSubstitute != null) 'is_substitute': isSubstitute,
      if (loggedAt != null) 'logged_at': loggedAt,
    });
  }

  SetLogCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<String>? exerciseId,
    Value<int>? setNo,
    Value<double?>? weightKg,
    Value<int?>? reps,
    Value<int?>? seconds,
    Value<double?>? rpe,
    Value<bool>? isSubstitute,
    Value<DateTime?>? loggedAt,
  }) {
    return SetLogCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      setNo: setNo ?? this.setNo,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      rpe: rpe ?? this.rpe,
      isSubstitute: isSubstitute ?? this.isSubstitute,
      loggedAt: loggedAt ?? this.loggedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (setNo.present) {
      map['set_no'] = Variable<int>(setNo.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (isSubstitute.present) {
      map['is_substitute'] = Variable<bool>(isSubstitute.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetLogCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNo: $setNo, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('rpe: $rpe, ')
          ..write('isSubstitute: $isSubstitute, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }
}

class $RunLogTable extends RunLog with TableInfo<$RunLogTable, RunLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<double> durationMin = GeneratedColumn<double>(
    'duration_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    type,
    distanceKm,
    durationMin,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'run_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      ),
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration_min'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $RunLogTable createAlias(String alias) {
    return $RunLogTable(attachedDatabase, alias);
  }
}

class RunLogData extends DataClass implements Insertable<RunLogData> {
  final int id;
  final String date;
  final String type;
  final double? distanceKm;
  final double? durationMin;
  final String? notes;
  const RunLogData({
    required this.id,
    required this.date,
    required this.type,
    this.distanceKm,
    this.durationMin,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || distanceKm != null) {
      map['distance_km'] = Variable<double>(distanceKm);
    }
    if (!nullToAbsent || durationMin != null) {
      map['duration_min'] = Variable<double>(durationMin);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  RunLogCompanion toCompanion(bool nullToAbsent) {
    return RunLogCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      distanceKm: distanceKm == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceKm),
      durationMin: durationMin == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMin),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory RunLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunLogData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      distanceKm: serializer.fromJson<double?>(json['distanceKm']),
      durationMin: serializer.fromJson<double?>(json['durationMin']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'type': serializer.toJson<String>(type),
      'distanceKm': serializer.toJson<double?>(distanceKm),
      'durationMin': serializer.toJson<double?>(durationMin),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  RunLogData copyWith({
    int? id,
    String? date,
    String? type,
    Value<double?> distanceKm = const Value.absent(),
    Value<double?> durationMin = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => RunLogData(
    id: id ?? this.id,
    date: date ?? this.date,
    type: type ?? this.type,
    distanceKm: distanceKm.present ? distanceKm.value : this.distanceKm,
    durationMin: durationMin.present ? durationMin.value : this.durationMin,
    notes: notes.present ? notes.value : this.notes,
  );
  RunLogData copyWithCompanion(RunLogCompanion data) {
    return RunLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('durationMin: $durationMin, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, type, distanceKm, durationMin, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.type == this.type &&
          other.distanceKm == this.distanceKm &&
          other.durationMin == this.durationMin &&
          other.notes == this.notes);
}

class RunLogCompanion extends UpdateCompanion<RunLogData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> type;
  final Value<double?> distanceKm;
  final Value<double?> durationMin;
  final Value<String?> notes;
  const RunLogCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.notes = const Value.absent(),
  });
  RunLogCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String type,
    this.distanceKm = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.notes = const Value.absent(),
  }) : date = Value(date),
       type = Value(type);
  static Insertable<RunLogData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? type,
    Expression<double>? distanceKm,
    Expression<double>? durationMin,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (durationMin != null) 'duration_min': durationMin,
      if (notes != null) 'notes': notes,
    });
  }

  RunLogCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? type,
    Value<double?>? distanceKm,
    Value<double?>? durationMin,
    Value<String?>? notes,
  }) {
    return RunLogCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      distanceKm: distanceKm ?? this.distanceKm,
      durationMin: durationMin ?? this.durationMin,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<double>(durationMin.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunLogCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('durationMin: $durationMin, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogTable extends ActivityLog
    with TableInfo<$ActivityLogTable, ActivityLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, type, minutes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      ),
    );
  }

  @override
  $ActivityLogTable createAlias(String alias) {
    return $ActivityLogTable(attachedDatabase, alias);
  }
}

class ActivityLogData extends DataClass implements Insertable<ActivityLogData> {
  final int id;
  final String date;
  final String type;
  final int? minutes;
  const ActivityLogData({
    required this.id,
    required this.date,
    required this.type,
    this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<int>(minutes);
    }
    return map;
  }

  ActivityLogCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
    );
  }

  factory ActivityLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityLogData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      minutes: serializer.fromJson<int?>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'type': serializer.toJson<String>(type),
      'minutes': serializer.toJson<int?>(minutes),
    };
  }

  ActivityLogData copyWith({
    int? id,
    String? date,
    String? type,
    Value<int?> minutes = const Value.absent(),
  }) => ActivityLogData(
    id: id ?? this.id,
    date: date ?? this.date,
    type: type ?? this.type,
    minutes: minutes.present ? minutes.value : this.minutes,
  );
  ActivityLogData copyWithCompanion(ActivityLogCompanion data) {
    return ActivityLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, type, minutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.type == this.type &&
          other.minutes == this.minutes);
}

class ActivityLogCompanion extends UpdateCompanion<ActivityLogData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> type;
  final Value<int?> minutes;
  const ActivityLogCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.minutes = const Value.absent(),
  });
  ActivityLogCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String type,
    this.minutes = const Value.absent(),
  }) : date = Value(date),
       type = Value(type);
  static Insertable<ActivityLogData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? type,
    Expression<int>? minutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (minutes != null) 'minutes': minutes,
    });
  }

  ActivityLogCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? type,
    Value<int?>? minutes,
  }) {
    return ActivityLogCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      minutes: minutes ?? this.minutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }
}

class $MealLogTable extends MealLog with TableInfo<$MealLogTable, MealLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eatenMeta = const VerificationMeta('eaten');
  @override
  late final GeneratedColumn<bool> eaten = GeneratedColumn<bool>(
    'eaten',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("eaten" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _swappedFoodIdsMeta = const VerificationMeta(
    'swappedFoodIds',
  );
  @override
  late final GeneratedColumn<String> swappedFoodIds = GeneratedColumn<String>(
    'swapped_food_ids',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    slot,
    eaten,
    swappedFoodIds,
    kcal,
    proteinG,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('eaten')) {
      context.handle(
        _eatenMeta,
        eaten.isAcceptableOrUnknown(data['eaten']!, _eatenMeta),
      );
    }
    if (data.containsKey('swapped_food_ids')) {
      context.handle(
        _swappedFoodIdsMeta,
        swappedFoodIds.isAcceptableOrUnknown(
          data['swapped_food_ids']!,
          _swappedFoodIdsMeta,
        ),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      eaten: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}eaten'],
      )!,
      swappedFoodIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}swapped_food_ids'],
      ),
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      ),
    );
  }

  @override
  $MealLogTable createAlias(String alias) {
    return $MealLogTable(attachedDatabase, alias);
  }
}

class MealLogData extends DataClass implements Insertable<MealLogData> {
  final int id;
  final String date;
  final String slot;
  final bool eaten;
  final String? swappedFoodIds;
  final int? kcal;
  final double? proteinG;
  const MealLogData({
    required this.id,
    required this.date,
    required this.slot,
    required this.eaten,
    this.swappedFoodIds,
    this.kcal,
    this.proteinG,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['slot'] = Variable<String>(slot);
    map['eaten'] = Variable<bool>(eaten);
    if (!nullToAbsent || swappedFoodIds != null) {
      map['swapped_food_ids'] = Variable<String>(swappedFoodIds);
    }
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<double>(proteinG);
    }
    return map;
  }

  MealLogCompanion toCompanion(bool nullToAbsent) {
    return MealLogCompanion(
      id: Value(id),
      date: Value(date),
      slot: Value(slot),
      eaten: Value(eaten),
      swappedFoodIds: swappedFoodIds == null && nullToAbsent
          ? const Value.absent()
          : Value(swappedFoodIds),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
    );
  }

  factory MealLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLogData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      slot: serializer.fromJson<String>(json['slot']),
      eaten: serializer.fromJson<bool>(json['eaten']),
      swappedFoodIds: serializer.fromJson<String?>(json['swappedFoodIds']),
      kcal: serializer.fromJson<int?>(json['kcal']),
      proteinG: serializer.fromJson<double?>(json['proteinG']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'slot': serializer.toJson<String>(slot),
      'eaten': serializer.toJson<bool>(eaten),
      'swappedFoodIds': serializer.toJson<String?>(swappedFoodIds),
      'kcal': serializer.toJson<int?>(kcal),
      'proteinG': serializer.toJson<double?>(proteinG),
    };
  }

  MealLogData copyWith({
    int? id,
    String? date,
    String? slot,
    bool? eaten,
    Value<String?> swappedFoodIds = const Value.absent(),
    Value<int?> kcal = const Value.absent(),
    Value<double?> proteinG = const Value.absent(),
  }) => MealLogData(
    id: id ?? this.id,
    date: date ?? this.date,
    slot: slot ?? this.slot,
    eaten: eaten ?? this.eaten,
    swappedFoodIds: swappedFoodIds.present
        ? swappedFoodIds.value
        : this.swappedFoodIds,
    kcal: kcal.present ? kcal.value : this.kcal,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
  );
  MealLogData copyWithCompanion(MealLogCompanion data) {
    return MealLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      slot: data.slot.present ? data.slot.value : this.slot,
      eaten: data.eaten.present ? data.eaten.value : this.eaten,
      swappedFoodIds: data.swappedFoodIds.present
          ? data.swappedFoodIds.value
          : this.swappedFoodIds,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('eaten: $eaten, ')
          ..write('swappedFoodIds: $swappedFoodIds, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, slot, eaten, swappedFoodIds, kcal, proteinG);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.slot == this.slot &&
          other.eaten == this.eaten &&
          other.swappedFoodIds == this.swappedFoodIds &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG);
}

class MealLogCompanion extends UpdateCompanion<MealLogData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> slot;
  final Value<bool> eaten;
  final Value<String?> swappedFoodIds;
  final Value<int?> kcal;
  final Value<double?> proteinG;
  const MealLogCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.slot = const Value.absent(),
    this.eaten = const Value.absent(),
    this.swappedFoodIds = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
  });
  MealLogCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String slot,
    this.eaten = const Value.absent(),
    this.swappedFoodIds = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
  }) : date = Value(date),
       slot = Value(slot);
  static Insertable<MealLogData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? slot,
    Expression<bool>? eaten,
    Expression<String>? swappedFoodIds,
    Expression<int>? kcal,
    Expression<double>? proteinG,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (slot != null) 'slot': slot,
      if (eaten != null) 'eaten': eaten,
      if (swappedFoodIds != null) 'swapped_food_ids': swappedFoodIds,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
    });
  }

  MealLogCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? slot,
    Value<bool>? eaten,
    Value<String?>? swappedFoodIds,
    Value<int?>? kcal,
    Value<double?>? proteinG,
  }) {
    return MealLogCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      eaten: eaten ?? this.eaten,
      swappedFoodIds: swappedFoodIds ?? this.swappedFoodIds,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (eaten.present) {
      map['eaten'] = Variable<bool>(eaten.value);
    }
    if (swappedFoodIds.present) {
      map['swapped_food_ids'] = Variable<String>(swappedFoodIds.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('eaten: $eaten, ')
          ..write('swappedFoodIds: $swappedFoodIds, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG')
          ..write(')'))
        .toString();
  }
}

class $SupplementLogTable extends SupplementLog
    with TableInfo<$SupplementLogTable, SupplementLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplementIdMeta = const VerificationMeta(
    'supplementId',
  );
  @override
  late final GeneratedColumn<String> supplementId = GeneratedColumn<String>(
    'supplement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenMeta = const VerificationMeta('taken');
  @override
  late final GeneratedColumn<bool> taken = GeneratedColumn<bool>(
    'taken',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("taken" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, supplementId, taken, time];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplement_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplementLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('supplement_id')) {
      context.handle(
        _supplementIdMeta,
        supplementId.isAcceptableOrUnknown(
          data['supplement_id']!,
          _supplementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supplementIdMeta);
    }
    if (data.containsKey('taken')) {
      context.handle(
        _takenMeta,
        taken.isAcceptableOrUnknown(data['taken']!, _takenMeta),
      );
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplementLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplementLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      supplementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplement_id'],
      )!,
      taken: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}taken'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      ),
    );
  }

  @override
  $SupplementLogTable createAlias(String alias) {
    return $SupplementLogTable(attachedDatabase, alias);
  }
}

class SupplementLogData extends DataClass
    implements Insertable<SupplementLogData> {
  final int id;
  final String date;
  final String supplementId;
  final bool taken;
  final String? time;
  const SupplementLogData({
    required this.id,
    required this.date,
    required this.supplementId,
    required this.taken,
    this.time,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['supplement_id'] = Variable<String>(supplementId);
    map['taken'] = Variable<bool>(taken);
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(time);
    }
    return map;
  }

  SupplementLogCompanion toCompanion(bool nullToAbsent) {
    return SupplementLogCompanion(
      id: Value(id),
      date: Value(date),
      supplementId: Value(supplementId),
      taken: Value(taken),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
    );
  }

  factory SupplementLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplementLogData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      supplementId: serializer.fromJson<String>(json['supplementId']),
      taken: serializer.fromJson<bool>(json['taken']),
      time: serializer.fromJson<String?>(json['time']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'supplementId': serializer.toJson<String>(supplementId),
      'taken': serializer.toJson<bool>(taken),
      'time': serializer.toJson<String?>(time),
    };
  }

  SupplementLogData copyWith({
    int? id,
    String? date,
    String? supplementId,
    bool? taken,
    Value<String?> time = const Value.absent(),
  }) => SupplementLogData(
    id: id ?? this.id,
    date: date ?? this.date,
    supplementId: supplementId ?? this.supplementId,
    taken: taken ?? this.taken,
    time: time.present ? time.value : this.time,
  );
  SupplementLogData copyWithCompanion(SupplementLogCompanion data) {
    return SupplementLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      supplementId: data.supplementId.present
          ? data.supplementId.value
          : this.supplementId,
      taken: data.taken.present ? data.taken.value : this.taken,
      time: data.time.present ? data.time.value : this.time,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplementLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('supplementId: $supplementId, ')
          ..write('taken: $taken, ')
          ..write('time: $time')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, supplementId, taken, time);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplementLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.supplementId == this.supplementId &&
          other.taken == this.taken &&
          other.time == this.time);
}

class SupplementLogCompanion extends UpdateCompanion<SupplementLogData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> supplementId;
  final Value<bool> taken;
  final Value<String?> time;
  const SupplementLogCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.supplementId = const Value.absent(),
    this.taken = const Value.absent(),
    this.time = const Value.absent(),
  });
  SupplementLogCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String supplementId,
    this.taken = const Value.absent(),
    this.time = const Value.absent(),
  }) : date = Value(date),
       supplementId = Value(supplementId);
  static Insertable<SupplementLogData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? supplementId,
    Expression<bool>? taken,
    Expression<String>? time,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (supplementId != null) 'supplement_id': supplementId,
      if (taken != null) 'taken': taken,
      if (time != null) 'time': time,
    });
  }

  SupplementLogCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? supplementId,
    Value<bool>? taken,
    Value<String?>? time,
  }) {
    return SupplementLogCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      supplementId: supplementId ?? this.supplementId,
      taken: taken ?? this.taken,
      time: time ?? this.time,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (supplementId.present) {
      map['supplement_id'] = Variable<String>(supplementId.value);
    }
    if (taken.present) {
      map['taken'] = Variable<bool>(taken.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementLogCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('supplementId: $supplementId, ')
          ..write('taken: $taken, ')
          ..write('time: $time')
          ..write(')'))
        .toString();
  }
}

class $MeasurementTable extends Measurement
    with TableInfo<$MeasurementTable, MeasurementData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipCmMeta = const VerificationMeta('hipCm');
  @override
  late final GeneratedColumn<double> hipCm = GeneratedColumn<double>(
    'hip_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armCmMeta = const VerificationMeta('armCm');
  @override
  late final GeneratedColumn<double> armCm = GeneratedColumn<double>(
    'arm_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shoulderCmMeta = const VerificationMeta(
    'shoulderCm',
  );
  @override
  late final GeneratedColumn<double> shoulderCm = GeneratedColumn<double>(
    'shoulder_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyfatScalePctMeta = const VerificationMeta(
    'bodyfatScalePct',
  );
  @override
  late final GeneratedColumn<double> bodyfatScalePct = GeneratedColumn<double>(
    'bodyfat_scale_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    waistCm,
    hipCm,
    chestCm,
    armCm,
    thighCm,
    shoulderCm,
    bodyfatScalePct,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurement';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeasurementData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hip_cm')) {
      context.handle(
        _hipCmMeta,
        hipCm.isAcceptableOrUnknown(data['hip_cm']!, _hipCmMeta),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('arm_cm')) {
      context.handle(
        _armCmMeta,
        armCm.isAcceptableOrUnknown(data['arm_cm']!, _armCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    if (data.containsKey('shoulder_cm')) {
      context.handle(
        _shoulderCmMeta,
        shoulderCm.isAcceptableOrUnknown(data['shoulder_cm']!, _shoulderCmMeta),
      );
    }
    if (data.containsKey('bodyfat_scale_pct')) {
      context.handle(
        _bodyfatScalePctMeta,
        bodyfatScalePct.isAcceptableOrUnknown(
          data['bodyfat_scale_pct']!,
          _bodyfatScalePctMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MeasurementData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hip_cm'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      armCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}arm_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
      shoulderCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shoulder_cm'],
      ),
      bodyfatScalePct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bodyfat_scale_pct'],
      ),
    );
  }

  @override
  $MeasurementTable createAlias(String alias) {
    return $MeasurementTable(attachedDatabase, alias);
  }
}

class MeasurementData extends DataClass implements Insertable<MeasurementData> {
  final int id;
  final String date;
  final double? waistCm;
  final double? hipCm;
  final double? chestCm;
  final double? armCm;
  final double? thighCm;
  final double? shoulderCm;
  final double? bodyfatScalePct;
  const MeasurementData({
    required this.id,
    required this.date,
    this.waistCm,
    this.hipCm,
    this.chestCm,
    this.armCm,
    this.thighCm,
    this.shoulderCm,
    this.bodyfatScalePct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipCm != null) {
      map['hip_cm'] = Variable<double>(hipCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || armCm != null) {
      map['arm_cm'] = Variable<double>(armCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    if (!nullToAbsent || shoulderCm != null) {
      map['shoulder_cm'] = Variable<double>(shoulderCm);
    }
    if (!nullToAbsent || bodyfatScalePct != null) {
      map['bodyfat_scale_pct'] = Variable<double>(bodyfatScalePct);
    }
    return map;
  }

  MeasurementCompanion toCompanion(bool nullToAbsent) {
    return MeasurementCompanion(
      id: Value(id),
      date: Value(date),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipCm: hipCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      armCm: armCm == null && nullToAbsent
          ? const Value.absent()
          : Value(armCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
      shoulderCm: shoulderCm == null && nullToAbsent
          ? const Value.absent()
          : Value(shoulderCm),
      bodyfatScalePct: bodyfatScalePct == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyfatScalePct),
    );
  }

  factory MeasurementData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipCm: serializer.fromJson<double?>(json['hipCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      armCm: serializer.fromJson<double?>(json['armCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
      shoulderCm: serializer.fromJson<double?>(json['shoulderCm']),
      bodyfatScalePct: serializer.fromJson<double?>(json['bodyfatScalePct']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipCm': serializer.toJson<double?>(hipCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'armCm': serializer.toJson<double?>(armCm),
      'thighCm': serializer.toJson<double?>(thighCm),
      'shoulderCm': serializer.toJson<double?>(shoulderCm),
      'bodyfatScalePct': serializer.toJson<double?>(bodyfatScalePct),
    };
  }

  MeasurementData copyWith({
    int? id,
    String? date,
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipCm = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> armCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
    Value<double?> shoulderCm = const Value.absent(),
    Value<double?> bodyfatScalePct = const Value.absent(),
  }) => MeasurementData(
    id: id ?? this.id,
    date: date ?? this.date,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipCm: hipCm.present ? hipCm.value : this.hipCm,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    armCm: armCm.present ? armCm.value : this.armCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
    shoulderCm: shoulderCm.present ? shoulderCm.value : this.shoulderCm,
    bodyfatScalePct: bodyfatScalePct.present
        ? bodyfatScalePct.value
        : this.bodyfatScalePct,
  );
  MeasurementData copyWithCompanion(MeasurementCompanion data) {
    return MeasurementData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipCm: data.hipCm.present ? data.hipCm.value : this.hipCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      armCm: data.armCm.present ? data.armCm.value : this.armCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
      shoulderCm: data.shoulderCm.present
          ? data.shoulderCm.value
          : this.shoulderCm,
      bodyfatScalePct: data.bodyfatScalePct.present
          ? data.bodyfatScalePct.value
          : this.bodyfatScalePct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipCm: $hipCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('shoulderCm: $shoulderCm, ')
          ..write('bodyfatScalePct: $bodyfatScalePct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    waistCm,
    hipCm,
    chestCm,
    armCm,
    thighCm,
    shoulderCm,
    bodyfatScalePct,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementData &&
          other.id == this.id &&
          other.date == this.date &&
          other.waistCm == this.waistCm &&
          other.hipCm == this.hipCm &&
          other.chestCm == this.chestCm &&
          other.armCm == this.armCm &&
          other.thighCm == this.thighCm &&
          other.shoulderCm == this.shoulderCm &&
          other.bodyfatScalePct == this.bodyfatScalePct);
}

class MeasurementCompanion extends UpdateCompanion<MeasurementData> {
  final Value<int> id;
  final Value<String> date;
  final Value<double?> waistCm;
  final Value<double?> hipCm;
  final Value<double?> chestCm;
  final Value<double?> armCm;
  final Value<double?> thighCm;
  final Value<double?> shoulderCm;
  final Value<double?> bodyfatScalePct;
  const MeasurementCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.shoulderCm = const Value.absent(),
    this.bodyfatScalePct = const Value.absent(),
  });
  MeasurementCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    this.waistCm = const Value.absent(),
    this.hipCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.shoulderCm = const Value.absent(),
    this.bodyfatScalePct = const Value.absent(),
  }) : date = Value(date);
  static Insertable<MeasurementData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<double>? waistCm,
    Expression<double>? hipCm,
    Expression<double>? chestCm,
    Expression<double>? armCm,
    Expression<double>? thighCm,
    Expression<double>? shoulderCm,
    Expression<double>? bodyfatScalePct,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipCm != null) 'hip_cm': hipCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (armCm != null) 'arm_cm': armCm,
      if (thighCm != null) 'thigh_cm': thighCm,
      if (shoulderCm != null) 'shoulder_cm': shoulderCm,
      if (bodyfatScalePct != null) 'bodyfat_scale_pct': bodyfatScalePct,
    });
  }

  MeasurementCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<double?>? waistCm,
    Value<double?>? hipCm,
    Value<double?>? chestCm,
    Value<double?>? armCm,
    Value<double?>? thighCm,
    Value<double?>? shoulderCm,
    Value<double?>? bodyfatScalePct,
  }) {
    return MeasurementCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      waistCm: waistCm ?? this.waistCm,
      hipCm: hipCm ?? this.hipCm,
      chestCm: chestCm ?? this.chestCm,
      armCm: armCm ?? this.armCm,
      thighCm: thighCm ?? this.thighCm,
      shoulderCm: shoulderCm ?? this.shoulderCm,
      bodyfatScalePct: bodyfatScalePct ?? this.bodyfatScalePct,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipCm.present) {
      map['hip_cm'] = Variable<double>(hipCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (armCm.present) {
      map['arm_cm'] = Variable<double>(armCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    if (shoulderCm.present) {
      map['shoulder_cm'] = Variable<double>(shoulderCm.value);
    }
    if (bodyfatScalePct.present) {
      map['bodyfat_scale_pct'] = Variable<double>(bodyfatScalePct.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipCm: $hipCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('shoulderCm: $shoulderCm, ')
          ..write('bodyfatScalePct: $bodyfatScalePct')
          ..write(')'))
        .toString();
  }
}

class $PerformanceTestTable extends PerformanceTest
    with TableInfo<$PerformanceTestTable, PerformanceTestData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerformanceTestTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxPushupsMeta = const VerificationMeta(
    'maxPushups',
  );
  @override
  late final GeneratedColumn<int> maxPushups = GeneratedColumn<int>(
    'max_pushups',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxPullupsMeta = const VerificationMeta(
    'maxPullups',
  );
  @override
  late final GeneratedColumn<int> maxPullups = GeneratedColumn<int>(
    'max_pullups',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plankSMeta = const VerificationMeta('plankS');
  @override
  late final GeneratedColumn<int> plankS = GeneratedColumn<int>(
    'plank_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sitReachCmMeta = const VerificationMeta(
    'sitReachCm',
  );
  @override
  late final GeneratedColumn<double> sitReachCm = GeneratedColumn<double>(
    'sit_reach_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiveKMinMeta = const VerificationMeta(
    'fiveKMin',
  );
  @override
  late final GeneratedColumn<double> fiveKMin = GeneratedColumn<double>(
    'five_k_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    maxPushups,
    maxPullups,
    plankS,
    sitReachCm,
    fiveKMin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'performance_test';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerformanceTestData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('max_pushups')) {
      context.handle(
        _maxPushupsMeta,
        maxPushups.isAcceptableOrUnknown(data['max_pushups']!, _maxPushupsMeta),
      );
    }
    if (data.containsKey('max_pullups')) {
      context.handle(
        _maxPullupsMeta,
        maxPullups.isAcceptableOrUnknown(data['max_pullups']!, _maxPullupsMeta),
      );
    }
    if (data.containsKey('plank_s')) {
      context.handle(
        _plankSMeta,
        plankS.isAcceptableOrUnknown(data['plank_s']!, _plankSMeta),
      );
    }
    if (data.containsKey('sit_reach_cm')) {
      context.handle(
        _sitReachCmMeta,
        sitReachCm.isAcceptableOrUnknown(
          data['sit_reach_cm']!,
          _sitReachCmMeta,
        ),
      );
    }
    if (data.containsKey('five_k_min')) {
      context.handle(
        _fiveKMinMeta,
        fiveKMin.isAcceptableOrUnknown(data['five_k_min']!, _fiveKMinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerformanceTestData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerformanceTestData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      maxPushups: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_pushups'],
      ),
      maxPullups: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_pullups'],
      ),
      plankS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plank_s'],
      ),
      sitReachCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sit_reach_cm'],
      ),
      fiveKMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}five_k_min'],
      ),
    );
  }

  @override
  $PerformanceTestTable createAlias(String alias) {
    return $PerformanceTestTable(attachedDatabase, alias);
  }
}

class PerformanceTestData extends DataClass
    implements Insertable<PerformanceTestData> {
  final int id;
  final String date;
  final int? maxPushups;
  final int? maxPullups;
  final int? plankS;
  final double? sitReachCm;
  final double? fiveKMin;
  const PerformanceTestData({
    required this.id,
    required this.date,
    this.maxPushups,
    this.maxPullups,
    this.plankS,
    this.sitReachCm,
    this.fiveKMin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || maxPushups != null) {
      map['max_pushups'] = Variable<int>(maxPushups);
    }
    if (!nullToAbsent || maxPullups != null) {
      map['max_pullups'] = Variable<int>(maxPullups);
    }
    if (!nullToAbsent || plankS != null) {
      map['plank_s'] = Variable<int>(plankS);
    }
    if (!nullToAbsent || sitReachCm != null) {
      map['sit_reach_cm'] = Variable<double>(sitReachCm);
    }
    if (!nullToAbsent || fiveKMin != null) {
      map['five_k_min'] = Variable<double>(fiveKMin);
    }
    return map;
  }

  PerformanceTestCompanion toCompanion(bool nullToAbsent) {
    return PerformanceTestCompanion(
      id: Value(id),
      date: Value(date),
      maxPushups: maxPushups == null && nullToAbsent
          ? const Value.absent()
          : Value(maxPushups),
      maxPullups: maxPullups == null && nullToAbsent
          ? const Value.absent()
          : Value(maxPullups),
      plankS: plankS == null && nullToAbsent
          ? const Value.absent()
          : Value(plankS),
      sitReachCm: sitReachCm == null && nullToAbsent
          ? const Value.absent()
          : Value(sitReachCm),
      fiveKMin: fiveKMin == null && nullToAbsent
          ? const Value.absent()
          : Value(fiveKMin),
    );
  }

  factory PerformanceTestData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerformanceTestData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      maxPushups: serializer.fromJson<int?>(json['maxPushups']),
      maxPullups: serializer.fromJson<int?>(json['maxPullups']),
      plankS: serializer.fromJson<int?>(json['plankS']),
      sitReachCm: serializer.fromJson<double?>(json['sitReachCm']),
      fiveKMin: serializer.fromJson<double?>(json['fiveKMin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'maxPushups': serializer.toJson<int?>(maxPushups),
      'maxPullups': serializer.toJson<int?>(maxPullups),
      'plankS': serializer.toJson<int?>(plankS),
      'sitReachCm': serializer.toJson<double?>(sitReachCm),
      'fiveKMin': serializer.toJson<double?>(fiveKMin),
    };
  }

  PerformanceTestData copyWith({
    int? id,
    String? date,
    Value<int?> maxPushups = const Value.absent(),
    Value<int?> maxPullups = const Value.absent(),
    Value<int?> plankS = const Value.absent(),
    Value<double?> sitReachCm = const Value.absent(),
    Value<double?> fiveKMin = const Value.absent(),
  }) => PerformanceTestData(
    id: id ?? this.id,
    date: date ?? this.date,
    maxPushups: maxPushups.present ? maxPushups.value : this.maxPushups,
    maxPullups: maxPullups.present ? maxPullups.value : this.maxPullups,
    plankS: plankS.present ? plankS.value : this.plankS,
    sitReachCm: sitReachCm.present ? sitReachCm.value : this.sitReachCm,
    fiveKMin: fiveKMin.present ? fiveKMin.value : this.fiveKMin,
  );
  PerformanceTestData copyWithCompanion(PerformanceTestCompanion data) {
    return PerformanceTestData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      maxPushups: data.maxPushups.present
          ? data.maxPushups.value
          : this.maxPushups,
      maxPullups: data.maxPullups.present
          ? data.maxPullups.value
          : this.maxPullups,
      plankS: data.plankS.present ? data.plankS.value : this.plankS,
      sitReachCm: data.sitReachCm.present
          ? data.sitReachCm.value
          : this.sitReachCm,
      fiveKMin: data.fiveKMin.present ? data.fiveKMin.value : this.fiveKMin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerformanceTestData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('maxPushups: $maxPushups, ')
          ..write('maxPullups: $maxPullups, ')
          ..write('plankS: $plankS, ')
          ..write('sitReachCm: $sitReachCm, ')
          ..write('fiveKMin: $fiveKMin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    maxPushups,
    maxPullups,
    plankS,
    sitReachCm,
    fiveKMin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerformanceTestData &&
          other.id == this.id &&
          other.date == this.date &&
          other.maxPushups == this.maxPushups &&
          other.maxPullups == this.maxPullups &&
          other.plankS == this.plankS &&
          other.sitReachCm == this.sitReachCm &&
          other.fiveKMin == this.fiveKMin);
}

class PerformanceTestCompanion extends UpdateCompanion<PerformanceTestData> {
  final Value<int> id;
  final Value<String> date;
  final Value<int?> maxPushups;
  final Value<int?> maxPullups;
  final Value<int?> plankS;
  final Value<double?> sitReachCm;
  final Value<double?> fiveKMin;
  const PerformanceTestCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.maxPushups = const Value.absent(),
    this.maxPullups = const Value.absent(),
    this.plankS = const Value.absent(),
    this.sitReachCm = const Value.absent(),
    this.fiveKMin = const Value.absent(),
  });
  PerformanceTestCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    this.maxPushups = const Value.absent(),
    this.maxPullups = const Value.absent(),
    this.plankS = const Value.absent(),
    this.sitReachCm = const Value.absent(),
    this.fiveKMin = const Value.absent(),
  }) : date = Value(date);
  static Insertable<PerformanceTestData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<int>? maxPushups,
    Expression<int>? maxPullups,
    Expression<int>? plankS,
    Expression<double>? sitReachCm,
    Expression<double>? fiveKMin,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (maxPushups != null) 'max_pushups': maxPushups,
      if (maxPullups != null) 'max_pullups': maxPullups,
      if (plankS != null) 'plank_s': plankS,
      if (sitReachCm != null) 'sit_reach_cm': sitReachCm,
      if (fiveKMin != null) 'five_k_min': fiveKMin,
    });
  }

  PerformanceTestCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<int?>? maxPushups,
    Value<int?>? maxPullups,
    Value<int?>? plankS,
    Value<double?>? sitReachCm,
    Value<double?>? fiveKMin,
  }) {
    return PerformanceTestCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      maxPushups: maxPushups ?? this.maxPushups,
      maxPullups: maxPullups ?? this.maxPullups,
      plankS: plankS ?? this.plankS,
      sitReachCm: sitReachCm ?? this.sitReachCm,
      fiveKMin: fiveKMin ?? this.fiveKMin,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (maxPushups.present) {
      map['max_pushups'] = Variable<int>(maxPushups.value);
    }
    if (maxPullups.present) {
      map['max_pullups'] = Variable<int>(maxPullups.value);
    }
    if (plankS.present) {
      map['plank_s'] = Variable<int>(plankS.value);
    }
    if (sitReachCm.present) {
      map['sit_reach_cm'] = Variable<double>(sitReachCm.value);
    }
    if (fiveKMin.present) {
      map['five_k_min'] = Variable<double>(fiveKMin.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerformanceTestCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('maxPushups: $maxPushups, ')
          ..write('maxPullups: $maxPullups, ')
          ..write('plankS: $plankS, ')
          ..write('sitReachCm: $sitReachCm, ')
          ..write('fiveKMin: $fiveKMin')
          ..write(')'))
        .toString();
  }
}

class $CheckinTable extends Checkin with TableInfo<$CheckinTable, CheckinData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckinTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekMeta = const VerificationMeta('week');
  @override
  late final GeneratedColumn<int> week = GeneratedColumn<int>(
    'week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dWeightMeta = const VerificationMeta(
    'dWeight',
  );
  @override
  late final GeneratedColumn<double> dWeight = GeneratedColumn<double>(
    'd_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dWaistMeta = const VerificationMeta('dWaist');
  @override
  late final GeneratedColumn<double> dWaist = GeneratedColumn<double>(
    'd_waist',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleFiredMeta = const VerificationMeta(
    'ruleFired',
  );
  @override
  late final GeneratedColumn<String> ruleFired = GeneratedColumn<String>(
    'rule_fired',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suggestionMeta = const VerificationMeta(
    'suggestion',
  );
  @override
  late final GeneratedColumn<String> suggestion = GeneratedColumn<String>(
    'suggestion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acceptedMeta = const VerificationMeta(
    'accepted',
  );
  @override
  late final GeneratedColumn<bool> accepted = GeneratedColumn<bool>(
    'accepted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("accepted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reportTextMeta = const VerificationMeta(
    'reportText',
  );
  @override
  late final GeneratedColumn<String> reportText = GeneratedColumn<String>(
    'report_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    week,
    dWeight,
    dWaist,
    ruleFired,
    suggestion,
    accepted,
    reportText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checkin';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckinData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('week')) {
      context.handle(
        _weekMeta,
        week.isAcceptableOrUnknown(data['week']!, _weekMeta),
      );
    } else if (isInserting) {
      context.missing(_weekMeta);
    }
    if (data.containsKey('d_weight')) {
      context.handle(
        _dWeightMeta,
        dWeight.isAcceptableOrUnknown(data['d_weight']!, _dWeightMeta),
      );
    }
    if (data.containsKey('d_waist')) {
      context.handle(
        _dWaistMeta,
        dWaist.isAcceptableOrUnknown(data['d_waist']!, _dWaistMeta),
      );
    }
    if (data.containsKey('rule_fired')) {
      context.handle(
        _ruleFiredMeta,
        ruleFired.isAcceptableOrUnknown(data['rule_fired']!, _ruleFiredMeta),
      );
    }
    if (data.containsKey('suggestion')) {
      context.handle(
        _suggestionMeta,
        suggestion.isAcceptableOrUnknown(data['suggestion']!, _suggestionMeta),
      );
    }
    if (data.containsKey('accepted')) {
      context.handle(
        _acceptedMeta,
        accepted.isAcceptableOrUnknown(data['accepted']!, _acceptedMeta),
      );
    }
    if (data.containsKey('report_text')) {
      context.handle(
        _reportTextMeta,
        reportText.isAcceptableOrUnknown(data['report_text']!, _reportTextMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CheckinData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckinData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      week: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week'],
      )!,
      dWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}d_weight'],
      ),
      dWaist: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}d_waist'],
      ),
      ruleFired: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_fired'],
      ),
      suggestion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggestion'],
      ),
      accepted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}accepted'],
      )!,
      reportText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_text'],
      ),
    );
  }

  @override
  $CheckinTable createAlias(String alias) {
    return $CheckinTable(attachedDatabase, alias);
  }
}

class CheckinData extends DataClass implements Insertable<CheckinData> {
  final int id;
  final String date;
  final int week;
  final double? dWeight;
  final double? dWaist;
  final String? ruleFired;
  final String? suggestion;
  final bool accepted;
  final String? reportText;
  const CheckinData({
    required this.id,
    required this.date,
    required this.week,
    this.dWeight,
    this.dWaist,
    this.ruleFired,
    this.suggestion,
    required this.accepted,
    this.reportText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['week'] = Variable<int>(week);
    if (!nullToAbsent || dWeight != null) {
      map['d_weight'] = Variable<double>(dWeight);
    }
    if (!nullToAbsent || dWaist != null) {
      map['d_waist'] = Variable<double>(dWaist);
    }
    if (!nullToAbsent || ruleFired != null) {
      map['rule_fired'] = Variable<String>(ruleFired);
    }
    if (!nullToAbsent || suggestion != null) {
      map['suggestion'] = Variable<String>(suggestion);
    }
    map['accepted'] = Variable<bool>(accepted);
    if (!nullToAbsent || reportText != null) {
      map['report_text'] = Variable<String>(reportText);
    }
    return map;
  }

  CheckinCompanion toCompanion(bool nullToAbsent) {
    return CheckinCompanion(
      id: Value(id),
      date: Value(date),
      week: Value(week),
      dWeight: dWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(dWeight),
      dWaist: dWaist == null && nullToAbsent
          ? const Value.absent()
          : Value(dWaist),
      ruleFired: ruleFired == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleFired),
      suggestion: suggestion == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestion),
      accepted: Value(accepted),
      reportText: reportText == null && nullToAbsent
          ? const Value.absent()
          : Value(reportText),
    );
  }

  factory CheckinData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckinData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      week: serializer.fromJson<int>(json['week']),
      dWeight: serializer.fromJson<double?>(json['dWeight']),
      dWaist: serializer.fromJson<double?>(json['dWaist']),
      ruleFired: serializer.fromJson<String?>(json['ruleFired']),
      suggestion: serializer.fromJson<String?>(json['suggestion']),
      accepted: serializer.fromJson<bool>(json['accepted']),
      reportText: serializer.fromJson<String?>(json['reportText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'week': serializer.toJson<int>(week),
      'dWeight': serializer.toJson<double?>(dWeight),
      'dWaist': serializer.toJson<double?>(dWaist),
      'ruleFired': serializer.toJson<String?>(ruleFired),
      'suggestion': serializer.toJson<String?>(suggestion),
      'accepted': serializer.toJson<bool>(accepted),
      'reportText': serializer.toJson<String?>(reportText),
    };
  }

  CheckinData copyWith({
    int? id,
    String? date,
    int? week,
    Value<double?> dWeight = const Value.absent(),
    Value<double?> dWaist = const Value.absent(),
    Value<String?> ruleFired = const Value.absent(),
    Value<String?> suggestion = const Value.absent(),
    bool? accepted,
    Value<String?> reportText = const Value.absent(),
  }) => CheckinData(
    id: id ?? this.id,
    date: date ?? this.date,
    week: week ?? this.week,
    dWeight: dWeight.present ? dWeight.value : this.dWeight,
    dWaist: dWaist.present ? dWaist.value : this.dWaist,
    ruleFired: ruleFired.present ? ruleFired.value : this.ruleFired,
    suggestion: suggestion.present ? suggestion.value : this.suggestion,
    accepted: accepted ?? this.accepted,
    reportText: reportText.present ? reportText.value : this.reportText,
  );
  CheckinData copyWithCompanion(CheckinCompanion data) {
    return CheckinData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      week: data.week.present ? data.week.value : this.week,
      dWeight: data.dWeight.present ? data.dWeight.value : this.dWeight,
      dWaist: data.dWaist.present ? data.dWaist.value : this.dWaist,
      ruleFired: data.ruleFired.present ? data.ruleFired.value : this.ruleFired,
      suggestion: data.suggestion.present
          ? data.suggestion.value
          : this.suggestion,
      accepted: data.accepted.present ? data.accepted.value : this.accepted,
      reportText: data.reportText.present
          ? data.reportText.value
          : this.reportText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckinData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('week: $week, ')
          ..write('dWeight: $dWeight, ')
          ..write('dWaist: $dWaist, ')
          ..write('ruleFired: $ruleFired, ')
          ..write('suggestion: $suggestion, ')
          ..write('accepted: $accepted, ')
          ..write('reportText: $reportText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    week,
    dWeight,
    dWaist,
    ruleFired,
    suggestion,
    accepted,
    reportText,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckinData &&
          other.id == this.id &&
          other.date == this.date &&
          other.week == this.week &&
          other.dWeight == this.dWeight &&
          other.dWaist == this.dWaist &&
          other.ruleFired == this.ruleFired &&
          other.suggestion == this.suggestion &&
          other.accepted == this.accepted &&
          other.reportText == this.reportText);
}

class CheckinCompanion extends UpdateCompanion<CheckinData> {
  final Value<int> id;
  final Value<String> date;
  final Value<int> week;
  final Value<double?> dWeight;
  final Value<double?> dWaist;
  final Value<String?> ruleFired;
  final Value<String?> suggestion;
  final Value<bool> accepted;
  final Value<String?> reportText;
  const CheckinCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.week = const Value.absent(),
    this.dWeight = const Value.absent(),
    this.dWaist = const Value.absent(),
    this.ruleFired = const Value.absent(),
    this.suggestion = const Value.absent(),
    this.accepted = const Value.absent(),
    this.reportText = const Value.absent(),
  });
  CheckinCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required int week,
    this.dWeight = const Value.absent(),
    this.dWaist = const Value.absent(),
    this.ruleFired = const Value.absent(),
    this.suggestion = const Value.absent(),
    this.accepted = const Value.absent(),
    this.reportText = const Value.absent(),
  }) : date = Value(date),
       week = Value(week);
  static Insertable<CheckinData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<int>? week,
    Expression<double>? dWeight,
    Expression<double>? dWaist,
    Expression<String>? ruleFired,
    Expression<String>? suggestion,
    Expression<bool>? accepted,
    Expression<String>? reportText,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (week != null) 'week': week,
      if (dWeight != null) 'd_weight': dWeight,
      if (dWaist != null) 'd_waist': dWaist,
      if (ruleFired != null) 'rule_fired': ruleFired,
      if (suggestion != null) 'suggestion': suggestion,
      if (accepted != null) 'accepted': accepted,
      if (reportText != null) 'report_text': reportText,
    });
  }

  CheckinCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<int>? week,
    Value<double?>? dWeight,
    Value<double?>? dWaist,
    Value<String?>? ruleFired,
    Value<String?>? suggestion,
    Value<bool>? accepted,
    Value<String?>? reportText,
  }) {
    return CheckinCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      week: week ?? this.week,
      dWeight: dWeight ?? this.dWeight,
      dWaist: dWaist ?? this.dWaist,
      ruleFired: ruleFired ?? this.ruleFired,
      suggestion: suggestion ?? this.suggestion,
      accepted: accepted ?? this.accepted,
      reportText: reportText ?? this.reportText,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (week.present) {
      map['week'] = Variable<int>(week.value);
    }
    if (dWeight.present) {
      map['d_weight'] = Variable<double>(dWeight.value);
    }
    if (dWaist.present) {
      map['d_waist'] = Variable<double>(dWaist.value);
    }
    if (ruleFired.present) {
      map['rule_fired'] = Variable<String>(ruleFired.value);
    }
    if (suggestion.present) {
      map['suggestion'] = Variable<String>(suggestion.value);
    }
    if (accepted.present) {
      map['accepted'] = Variable<bool>(accepted.value);
    }
    if (reportText.present) {
      map['report_text'] = Variable<String>(reportText.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckinCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('week: $week, ')
          ..write('dWeight: $dWeight, ')
          ..write('dWaist: $dWaist, ')
          ..write('ruleFired: $ruleFired, ')
          ..write('suggestion: $suggestion, ')
          ..write('accepted: $accepted, ')
          ..write('reportText: $reportText')
          ..write(')'))
        .toString();
  }
}

class $PhotoSummaryTable extends PhotoSummary
    with TableInfo<$PhotoSummaryTable, PhotoSummaryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoSummaryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bfLowMeta = const VerificationMeta('bfLow');
  @override
  late final GeneratedColumn<double> bfLow = GeneratedColumn<double>(
    'bf_low',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bfHighMeta = const VerificationMeta('bfHigh');
  @override
  late final GeneratedColumn<double> bfHigh = GeneratedColumn<double>(
    'bf_high',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aptMeta = const VerificationMeta('apt');
  @override
  late final GeneratedColumn<String> apt = GeneratedColumn<String>(
    'apt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roundedShouldersMeta = const VerificationMeta(
    'roundedShoulders',
  );
  @override
  late final GeneratedColumn<String> roundedShoulders = GeneratedColumn<String>(
    'rounded_shoulders',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topPriorityMeta = const VerificationMeta(
    'topPriority',
  );
  @override
  late final GeneratedColumn<String> topPriority = GeneratedColumn<String>(
    'top_priority',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawLineMeta = const VerificationMeta(
    'rawLine',
  );
  @override
  late final GeneratedColumn<String> rawLine = GeneratedColumn<String>(
    'raw_line',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    bfLow,
    bfHigh,
    apt,
    roundedShoulders,
    topPriority,
    rawLine,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_summary';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoSummaryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('bf_low')) {
      context.handle(
        _bfLowMeta,
        bfLow.isAcceptableOrUnknown(data['bf_low']!, _bfLowMeta),
      );
    }
    if (data.containsKey('bf_high')) {
      context.handle(
        _bfHighMeta,
        bfHigh.isAcceptableOrUnknown(data['bf_high']!, _bfHighMeta),
      );
    }
    if (data.containsKey('apt')) {
      context.handle(
        _aptMeta,
        apt.isAcceptableOrUnknown(data['apt']!, _aptMeta),
      );
    }
    if (data.containsKey('rounded_shoulders')) {
      context.handle(
        _roundedShouldersMeta,
        roundedShoulders.isAcceptableOrUnknown(
          data['rounded_shoulders']!,
          _roundedShouldersMeta,
        ),
      );
    }
    if (data.containsKey('top_priority')) {
      context.handle(
        _topPriorityMeta,
        topPriority.isAcceptableOrUnknown(
          data['top_priority']!,
          _topPriorityMeta,
        ),
      );
    }
    if (data.containsKey('raw_line')) {
      context.handle(
        _rawLineMeta,
        rawLine.isAcceptableOrUnknown(data['raw_line']!, _rawLineMeta),
      );
    } else if (isInserting) {
      context.missing(_rawLineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoSummaryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoSummaryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      bfLow: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bf_low'],
      ),
      bfHigh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bf_high'],
      ),
      apt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apt'],
      ),
      roundedShoulders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rounded_shoulders'],
      ),
      topPriority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top_priority'],
      ),
      rawLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_line'],
      )!,
    );
  }

  @override
  $PhotoSummaryTable createAlias(String alias) {
    return $PhotoSummaryTable(attachedDatabase, alias);
  }
}

class PhotoSummaryData extends DataClass
    implements Insertable<PhotoSummaryData> {
  final int id;
  final String date;
  final double? bfLow;
  final double? bfHigh;
  final String? apt;
  final String? roundedShoulders;
  final String? topPriority;
  final String rawLine;
  const PhotoSummaryData({
    required this.id,
    required this.date,
    this.bfLow,
    this.bfHigh,
    this.apt,
    this.roundedShoulders,
    this.topPriority,
    required this.rawLine,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || bfLow != null) {
      map['bf_low'] = Variable<double>(bfLow);
    }
    if (!nullToAbsent || bfHigh != null) {
      map['bf_high'] = Variable<double>(bfHigh);
    }
    if (!nullToAbsent || apt != null) {
      map['apt'] = Variable<String>(apt);
    }
    if (!nullToAbsent || roundedShoulders != null) {
      map['rounded_shoulders'] = Variable<String>(roundedShoulders);
    }
    if (!nullToAbsent || topPriority != null) {
      map['top_priority'] = Variable<String>(topPriority);
    }
    map['raw_line'] = Variable<String>(rawLine);
    return map;
  }

  PhotoSummaryCompanion toCompanion(bool nullToAbsent) {
    return PhotoSummaryCompanion(
      id: Value(id),
      date: Value(date),
      bfLow: bfLow == null && nullToAbsent
          ? const Value.absent()
          : Value(bfLow),
      bfHigh: bfHigh == null && nullToAbsent
          ? const Value.absent()
          : Value(bfHigh),
      apt: apt == null && nullToAbsent ? const Value.absent() : Value(apt),
      roundedShoulders: roundedShoulders == null && nullToAbsent
          ? const Value.absent()
          : Value(roundedShoulders),
      topPriority: topPriority == null && nullToAbsent
          ? const Value.absent()
          : Value(topPriority),
      rawLine: Value(rawLine),
    );
  }

  factory PhotoSummaryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoSummaryData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      bfLow: serializer.fromJson<double?>(json['bfLow']),
      bfHigh: serializer.fromJson<double?>(json['bfHigh']),
      apt: serializer.fromJson<String?>(json['apt']),
      roundedShoulders: serializer.fromJson<String?>(json['roundedShoulders']),
      topPriority: serializer.fromJson<String?>(json['topPriority']),
      rawLine: serializer.fromJson<String>(json['rawLine']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'bfLow': serializer.toJson<double?>(bfLow),
      'bfHigh': serializer.toJson<double?>(bfHigh),
      'apt': serializer.toJson<String?>(apt),
      'roundedShoulders': serializer.toJson<String?>(roundedShoulders),
      'topPriority': serializer.toJson<String?>(topPriority),
      'rawLine': serializer.toJson<String>(rawLine),
    };
  }

  PhotoSummaryData copyWith({
    int? id,
    String? date,
    Value<double?> bfLow = const Value.absent(),
    Value<double?> bfHigh = const Value.absent(),
    Value<String?> apt = const Value.absent(),
    Value<String?> roundedShoulders = const Value.absent(),
    Value<String?> topPriority = const Value.absent(),
    String? rawLine,
  }) => PhotoSummaryData(
    id: id ?? this.id,
    date: date ?? this.date,
    bfLow: bfLow.present ? bfLow.value : this.bfLow,
    bfHigh: bfHigh.present ? bfHigh.value : this.bfHigh,
    apt: apt.present ? apt.value : this.apt,
    roundedShoulders: roundedShoulders.present
        ? roundedShoulders.value
        : this.roundedShoulders,
    topPriority: topPriority.present ? topPriority.value : this.topPriority,
    rawLine: rawLine ?? this.rawLine,
  );
  PhotoSummaryData copyWithCompanion(PhotoSummaryCompanion data) {
    return PhotoSummaryData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      bfLow: data.bfLow.present ? data.bfLow.value : this.bfLow,
      bfHigh: data.bfHigh.present ? data.bfHigh.value : this.bfHigh,
      apt: data.apt.present ? data.apt.value : this.apt,
      roundedShoulders: data.roundedShoulders.present
          ? data.roundedShoulders.value
          : this.roundedShoulders,
      topPriority: data.topPriority.present
          ? data.topPriority.value
          : this.topPriority,
      rawLine: data.rawLine.present ? data.rawLine.value : this.rawLine,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoSummaryData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('bfLow: $bfLow, ')
          ..write('bfHigh: $bfHigh, ')
          ..write('apt: $apt, ')
          ..write('roundedShoulders: $roundedShoulders, ')
          ..write('topPriority: $topPriority, ')
          ..write('rawLine: $rawLine')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    bfLow,
    bfHigh,
    apt,
    roundedShoulders,
    topPriority,
    rawLine,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoSummaryData &&
          other.id == this.id &&
          other.date == this.date &&
          other.bfLow == this.bfLow &&
          other.bfHigh == this.bfHigh &&
          other.apt == this.apt &&
          other.roundedShoulders == this.roundedShoulders &&
          other.topPriority == this.topPriority &&
          other.rawLine == this.rawLine);
}

class PhotoSummaryCompanion extends UpdateCompanion<PhotoSummaryData> {
  final Value<int> id;
  final Value<String> date;
  final Value<double?> bfLow;
  final Value<double?> bfHigh;
  final Value<String?> apt;
  final Value<String?> roundedShoulders;
  final Value<String?> topPriority;
  final Value<String> rawLine;
  const PhotoSummaryCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.bfLow = const Value.absent(),
    this.bfHigh = const Value.absent(),
    this.apt = const Value.absent(),
    this.roundedShoulders = const Value.absent(),
    this.topPriority = const Value.absent(),
    this.rawLine = const Value.absent(),
  });
  PhotoSummaryCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    this.bfLow = const Value.absent(),
    this.bfHigh = const Value.absent(),
    this.apt = const Value.absent(),
    this.roundedShoulders = const Value.absent(),
    this.topPriority = const Value.absent(),
    required String rawLine,
  }) : date = Value(date),
       rawLine = Value(rawLine);
  static Insertable<PhotoSummaryData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<double>? bfLow,
    Expression<double>? bfHigh,
    Expression<String>? apt,
    Expression<String>? roundedShoulders,
    Expression<String>? topPriority,
    Expression<String>? rawLine,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (bfLow != null) 'bf_low': bfLow,
      if (bfHigh != null) 'bf_high': bfHigh,
      if (apt != null) 'apt': apt,
      if (roundedShoulders != null) 'rounded_shoulders': roundedShoulders,
      if (topPriority != null) 'top_priority': topPriority,
      if (rawLine != null) 'raw_line': rawLine,
    });
  }

  PhotoSummaryCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<double?>? bfLow,
    Value<double?>? bfHigh,
    Value<String?>? apt,
    Value<String?>? roundedShoulders,
    Value<String?>? topPriority,
    Value<String>? rawLine,
  }) {
    return PhotoSummaryCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      bfLow: bfLow ?? this.bfLow,
      bfHigh: bfHigh ?? this.bfHigh,
      apt: apt ?? this.apt,
      roundedShoulders: roundedShoulders ?? this.roundedShoulders,
      topPriority: topPriority ?? this.topPriority,
      rawLine: rawLine ?? this.rawLine,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (bfLow.present) {
      map['bf_low'] = Variable<double>(bfLow.value);
    }
    if (bfHigh.present) {
      map['bf_high'] = Variable<double>(bfHigh.value);
    }
    if (apt.present) {
      map['apt'] = Variable<String>(apt.value);
    }
    if (roundedShoulders.present) {
      map['rounded_shoulders'] = Variable<String>(roundedShoulders.value);
    }
    if (topPriority.present) {
      map['top_priority'] = Variable<String>(topPriority.value);
    }
    if (rawLine.present) {
      map['raw_line'] = Variable<String>(rawLine.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotoSummaryCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('bfLow: $bfLow, ')
          ..write('bfHigh: $bfHigh, ')
          ..write('apt: $apt, ')
          ..write('roundedShoulders: $roundedShoulders, ')
          ..write('topPriority: $topPriority, ')
          ..write('rawLine: $rawLine')
          ..write(')'))
        .toString();
  }
}

class $LabResultTable extends LabResult
    with TableInfo<$LabResultTable, LabResultData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LabResultTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _markerMeta = const VerificationMeta('marker');
  @override
  late final GeneratedColumn<String> marker = GeneratedColumn<String>(
    'marker',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, marker, value, unit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lab_result';
  @override
  VerificationContext validateIntegrity(
    Insertable<LabResultData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('marker')) {
      context.handle(
        _markerMeta,
        marker.isAcceptableOrUnknown(data['marker']!, _markerMeta),
      );
    } else if (isInserting) {
      context.missing(_markerMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LabResultData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LabResultData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      marker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marker'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
    );
  }

  @override
  $LabResultTable createAlias(String alias) {
    return $LabResultTable(attachedDatabase, alias);
  }
}

class LabResultData extends DataClass implements Insertable<LabResultData> {
  final int id;
  final String date;
  final String marker;
  final double value;
  final String? unit;
  const LabResultData({
    required this.id,
    required this.date,
    required this.marker,
    required this.value,
    this.unit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['marker'] = Variable<String>(marker);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    return map;
  }

  LabResultCompanion toCompanion(bool nullToAbsent) {
    return LabResultCompanion(
      id: Value(id),
      date: Value(date),
      marker: Value(marker),
      value: Value(value),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
    );
  }

  factory LabResultData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LabResultData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      marker: serializer.fromJson<String>(json['marker']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String?>(json['unit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'marker': serializer.toJson<String>(marker),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String?>(unit),
    };
  }

  LabResultData copyWith({
    int? id,
    String? date,
    String? marker,
    double? value,
    Value<String?> unit = const Value.absent(),
  }) => LabResultData(
    id: id ?? this.id,
    date: date ?? this.date,
    marker: marker ?? this.marker,
    value: value ?? this.value,
    unit: unit.present ? unit.value : this.unit,
  );
  LabResultData copyWithCompanion(LabResultCompanion data) {
    return LabResultData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      marker: data.marker.present ? data.marker.value : this.marker,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LabResultData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('marker: $marker, ')
          ..write('value: $value, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, marker, value, unit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LabResultData &&
          other.id == this.id &&
          other.date == this.date &&
          other.marker == this.marker &&
          other.value == this.value &&
          other.unit == this.unit);
}

class LabResultCompanion extends UpdateCompanion<LabResultData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> marker;
  final Value<double> value;
  final Value<String?> unit;
  const LabResultCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.marker = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
  });
  LabResultCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String marker,
    required double value,
    this.unit = const Value.absent(),
  }) : date = Value(date),
       marker = Value(marker),
       value = Value(value);
  static Insertable<LabResultData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? marker,
    Expression<double>? value,
    Expression<String>? unit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (marker != null) 'marker': marker,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
    });
  }

  LabResultCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? marker,
    Value<double>? value,
    Value<String?>? unit,
  }) {
    return LabResultCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      marker: marker ?? this.marker,
      value: value ?? this.value,
      unit: unit ?? this.unit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (marker.present) {
      map['marker'] = Variable<String>(marker.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabResultCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('marker: $marker, ')
          ..write('value: $value, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }
}

class $PlanOverrideTable extends PlanOverride
    with TableInfo<$PlanOverrideTable, PlanOverrideData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanOverrideTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, kind, delta, reason, active];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_override';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanOverrideData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanOverrideData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanOverrideData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $PlanOverrideTable createAlias(String alias) {
    return $PlanOverrideTable(attachedDatabase, alias);
  }
}

class PlanOverrideData extends DataClass
    implements Insertable<PlanOverrideData> {
  final int id;
  final String date;
  final String kind;
  final int delta;
  final String? reason;
  final bool active;
  const PlanOverrideData({
    required this.id,
    required this.date,
    required this.kind,
    required this.delta,
    this.reason,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['kind'] = Variable<String>(kind);
    map['delta'] = Variable<int>(delta);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  PlanOverrideCompanion toCompanion(bool nullToAbsent) {
    return PlanOverrideCompanion(
      id: Value(id),
      date: Value(date),
      kind: Value(kind),
      delta: Value(delta),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      active: Value(active),
    );
  }

  factory PlanOverrideData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanOverrideData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
      delta: serializer.fromJson<int>(json['delta']),
      reason: serializer.fromJson<String?>(json['reason']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'kind': serializer.toJson<String>(kind),
      'delta': serializer.toJson<int>(delta),
      'reason': serializer.toJson<String?>(reason),
      'active': serializer.toJson<bool>(active),
    };
  }

  PlanOverrideData copyWith({
    int? id,
    String? date,
    String? kind,
    int? delta,
    Value<String?> reason = const Value.absent(),
    bool? active,
  }) => PlanOverrideData(
    id: id ?? this.id,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    delta: delta ?? this.delta,
    reason: reason.present ? reason.value : this.reason,
    active: active ?? this.active,
  );
  PlanOverrideData copyWithCompanion(PlanOverrideCompanion data) {
    return PlanOverrideData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      delta: data.delta.present ? data.delta.value : this.delta,
      reason: data.reason.present ? data.reason.value : this.reason,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanOverrideData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('delta: $delta, ')
          ..write('reason: $reason, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, kind, delta, reason, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanOverrideData &&
          other.id == this.id &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.delta == this.delta &&
          other.reason == this.reason &&
          other.active == this.active);
}

class PlanOverrideCompanion extends UpdateCompanion<PlanOverrideData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> kind;
  final Value<int> delta;
  final Value<String?> reason;
  final Value<bool> active;
  const PlanOverrideCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.delta = const Value.absent(),
    this.reason = const Value.absent(),
    this.active = const Value.absent(),
  });
  PlanOverrideCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String kind,
    required int delta,
    this.reason = const Value.absent(),
    this.active = const Value.absent(),
  }) : date = Value(date),
       kind = Value(kind),
       delta = Value(delta);
  static Insertable<PlanOverrideData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? kind,
    Expression<int>? delta,
    Expression<String>? reason,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (delta != null) 'delta': delta,
      if (reason != null) 'reason': reason,
      if (active != null) 'active': active,
    });
  }

  PlanOverrideCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? kind,
    Value<int>? delta,
    Value<String?>? reason,
    Value<bool>? active,
  }) {
    return PlanOverrideCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanOverrideCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('delta: $delta, ')
          ..write('reason: $reason, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $PersonalBestTable extends PersonalBest
    with TableInfo<$PersonalBestTable, PersonalBestData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalBestTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setIdMeta = const VerificationMeta('setId');
  @override
  late final GeneratedColumn<int> setId = GeneratedColumn<int>(
    'set_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseId,
    date,
    kind,
    value,
    setId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_best';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalBestData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('set_id')) {
      context.handle(
        _setIdMeta,
        setId.isAcceptableOrUnknown(data['set_id']!, _setIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalBestData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalBestData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      setId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_id'],
      ),
    );
  }

  @override
  $PersonalBestTable createAlias(String alias) {
    return $PersonalBestTable(attachedDatabase, alias);
  }
}

class PersonalBestData extends DataClass
    implements Insertable<PersonalBestData> {
  final int id;
  final String exerciseId;
  final String date;
  final String kind;
  final double value;
  final int? setId;
  const PersonalBestData({
    required this.id,
    required this.exerciseId,
    required this.date,
    required this.kind,
    required this.value,
    this.setId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['date'] = Variable<String>(date);
    map['kind'] = Variable<String>(kind);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || setId != null) {
      map['set_id'] = Variable<int>(setId);
    }
    return map;
  }

  PersonalBestCompanion toCompanion(bool nullToAbsent) {
    return PersonalBestCompanion(
      id: Value(id),
      exerciseId: Value(exerciseId),
      date: Value(date),
      kind: Value(kind),
      value: Value(value),
      setId: setId == null && nullToAbsent
          ? const Value.absent()
          : Value(setId),
    );
  }

  factory PersonalBestData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalBestData(
      id: serializer.fromJson<int>(json['id']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      date: serializer.fromJson<String>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<double>(json['value']),
      setId: serializer.fromJson<int?>(json['setId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'date': serializer.toJson<String>(date),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<double>(value),
      'setId': serializer.toJson<int?>(setId),
    };
  }

  PersonalBestData copyWith({
    int? id,
    String? exerciseId,
    String? date,
    String? kind,
    double? value,
    Value<int?> setId = const Value.absent(),
  }) => PersonalBestData(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    value: value ?? this.value,
    setId: setId.present ? setId.value : this.setId,
  );
  PersonalBestData copyWithCompanion(PersonalBestCompanion data) {
    return PersonalBestData(
      id: data.id.present ? data.id.value : this.id,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      setId: data.setId.present ? data.setId.value : this.setId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalBestData(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('setId: $setId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, exerciseId, date, kind, value, setId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalBestData &&
          other.id == this.id &&
          other.exerciseId == this.exerciseId &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.setId == this.setId);
}

class PersonalBestCompanion extends UpdateCompanion<PersonalBestData> {
  final Value<int> id;
  final Value<String> exerciseId;
  final Value<String> date;
  final Value<String> kind;
  final Value<double> value;
  final Value<int?> setId;
  const PersonalBestCompanion({
    this.id = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.setId = const Value.absent(),
  });
  PersonalBestCompanion.insert({
    this.id = const Value.absent(),
    required String exerciseId,
    required String date,
    required String kind,
    required double value,
    this.setId = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       date = Value(date),
       kind = Value(kind),
       value = Value(value);
  static Insertable<PersonalBestData> custom({
    Expression<int>? id,
    Expression<String>? exerciseId,
    Expression<String>? date,
    Expression<String>? kind,
    Expression<double>? value,
    Expression<int>? setId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (setId != null) 'set_id': setId,
    });
  }

  PersonalBestCompanion copyWith({
    Value<int>? id,
    Value<String>? exerciseId,
    Value<String>? date,
    Value<String>? kind,
    Value<double>? value,
    Value<int?>? setId,
  }) {
    return PersonalBestCompanion(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      setId: setId ?? this.setId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (setId.present) {
      map['set_id'] = Variable<int>(setId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalBestCompanion(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('setId: $setId')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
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
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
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

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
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
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CigaretteLogTable extends CigaretteLog
    with TableInfo<$CigaretteLogTable, CigaretteLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CigaretteLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, at, trigger];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cigarette_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<CigaretteLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CigaretteLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CigaretteLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      ),
    );
  }

  @override
  $CigaretteLogTable createAlias(String alias) {
    return $CigaretteLogTable(attachedDatabase, alias);
  }
}

class CigaretteLogData extends DataClass
    implements Insertable<CigaretteLogData> {
  final int id;
  final String date;
  final DateTime at;
  final String? trigger;
  const CigaretteLogData({
    required this.id,
    required this.date,
    required this.at,
    this.trigger,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || trigger != null) {
      map['trigger'] = Variable<String>(trigger);
    }
    return map;
  }

  CigaretteLogCompanion toCompanion(bool nullToAbsent) {
    return CigaretteLogCompanion(
      id: Value(id),
      date: Value(date),
      at: Value(at),
      trigger: trigger == null && nullToAbsent
          ? const Value.absent()
          : Value(trigger),
    );
  }

  factory CigaretteLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CigaretteLogData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      at: serializer.fromJson<DateTime>(json['at']),
      trigger: serializer.fromJson<String?>(json['trigger']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'at': serializer.toJson<DateTime>(at),
      'trigger': serializer.toJson<String?>(trigger),
    };
  }

  CigaretteLogData copyWith({
    int? id,
    String? date,
    DateTime? at,
    Value<String?> trigger = const Value.absent(),
  }) => CigaretteLogData(
    id: id ?? this.id,
    date: date ?? this.date,
    at: at ?? this.at,
    trigger: trigger.present ? trigger.value : this.trigger,
  );
  CigaretteLogData copyWithCompanion(CigaretteLogCompanion data) {
    return CigaretteLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      at: data.at.present ? data.at.value : this.at,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CigaretteLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('at: $at, ')
          ..write('trigger: $trigger')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, at, trigger);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CigaretteLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.at == this.at &&
          other.trigger == this.trigger);
}

class CigaretteLogCompanion extends UpdateCompanion<CigaretteLogData> {
  final Value<int> id;
  final Value<String> date;
  final Value<DateTime> at;
  final Value<String?> trigger;
  const CigaretteLogCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.at = const Value.absent(),
    this.trigger = const Value.absent(),
  });
  CigaretteLogCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required DateTime at,
    this.trigger = const Value.absent(),
  }) : date = Value(date),
       at = Value(at);
  static Insertable<CigaretteLogData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<DateTime>? at,
    Expression<String>? trigger,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (at != null) 'at': at,
      if (trigger != null) 'trigger': trigger,
    });
  }

  CigaretteLogCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<DateTime>? at,
    Value<String?>? trigger,
  }) {
    return CigaretteLogCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      at: at ?? this.at,
      trigger: trigger ?? this.trigger,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CigaretteLogCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('at: $at, ')
          ..write('trigger: $trigger')
          ..write(')'))
        .toString();
  }
}

class $CravingLogTable extends CravingLog
    with TableInfo<$CravingLogTable, CravingLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CravingLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resistedMeta = const VerificationMeta(
    'resisted',
  );
  @override
  late final GeneratedColumn<bool> resisted = GeneratedColumn<bool>(
    'resisted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resisted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, at, resisted, action];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'craving_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<CravingLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('resisted')) {
      context.handle(
        _resistedMeta,
        resisted.isAcceptableOrUnknown(data['resisted']!, _resistedMeta),
      );
    } else if (isInserting) {
      context.missing(_resistedMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CravingLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CravingLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      resisted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resisted'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      ),
    );
  }

  @override
  $CravingLogTable createAlias(String alias) {
    return $CravingLogTable(attachedDatabase, alias);
  }
}

class CravingLogData extends DataClass implements Insertable<CravingLogData> {
  final int id;
  final String date;
  final DateTime at;
  final bool resisted;
  final String? action;
  const CravingLogData({
    required this.id,
    required this.date,
    required this.at,
    required this.resisted,
    this.action,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['at'] = Variable<DateTime>(at);
    map['resisted'] = Variable<bool>(resisted);
    if (!nullToAbsent || action != null) {
      map['action'] = Variable<String>(action);
    }
    return map;
  }

  CravingLogCompanion toCompanion(bool nullToAbsent) {
    return CravingLogCompanion(
      id: Value(id),
      date: Value(date),
      at: Value(at),
      resisted: Value(resisted),
      action: action == null && nullToAbsent
          ? const Value.absent()
          : Value(action),
    );
  }

  factory CravingLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CravingLogData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      at: serializer.fromJson<DateTime>(json['at']),
      resisted: serializer.fromJson<bool>(json['resisted']),
      action: serializer.fromJson<String?>(json['action']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'at': serializer.toJson<DateTime>(at),
      'resisted': serializer.toJson<bool>(resisted),
      'action': serializer.toJson<String?>(action),
    };
  }

  CravingLogData copyWith({
    int? id,
    String? date,
    DateTime? at,
    bool? resisted,
    Value<String?> action = const Value.absent(),
  }) => CravingLogData(
    id: id ?? this.id,
    date: date ?? this.date,
    at: at ?? this.at,
    resisted: resisted ?? this.resisted,
    action: action.present ? action.value : this.action,
  );
  CravingLogData copyWithCompanion(CravingLogCompanion data) {
    return CravingLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      at: data.at.present ? data.at.value : this.at,
      resisted: data.resisted.present ? data.resisted.value : this.resisted,
      action: data.action.present ? data.action.value : this.action,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CravingLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('at: $at, ')
          ..write('resisted: $resisted, ')
          ..write('action: $action')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, at, resisted, action);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CravingLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.at == this.at &&
          other.resisted == this.resisted &&
          other.action == this.action);
}

class CravingLogCompanion extends UpdateCompanion<CravingLogData> {
  final Value<int> id;
  final Value<String> date;
  final Value<DateTime> at;
  final Value<bool> resisted;
  final Value<String?> action;
  const CravingLogCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.at = const Value.absent(),
    this.resisted = const Value.absent(),
    this.action = const Value.absent(),
  });
  CravingLogCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required DateTime at,
    required bool resisted,
    this.action = const Value.absent(),
  }) : date = Value(date),
       at = Value(at),
       resisted = Value(resisted);
  static Insertable<CravingLogData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<DateTime>? at,
    Expression<bool>? resisted,
    Expression<String>? action,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (at != null) 'at': at,
      if (resisted != null) 'resisted': resisted,
      if (action != null) 'action': action,
    });
  }

  CravingLogCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<DateTime>? at,
    Value<bool>? resisted,
    Value<String?>? action,
  }) {
    return CravingLogCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      at: at ?? this.at,
      resisted: resisted ?? this.resisted,
      action: action ?? this.action,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (resisted.present) {
      map['resisted'] = Variable<bool>(resisted.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CravingLogCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('at: $at, ')
          ..write('resisted: $resisted, ')
          ..write('action: $action')
          ..write(')'))
        .toString();
  }
}

class $WeeklySummaryTable extends WeeklySummary
    with TableInfo<$WeeklySummaryTable, WeeklySummaryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklySummaryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _weekMeta = const VerificationMeta('week');
  @override
  late final GeneratedColumn<int> week = GeneratedColumn<int>(
    'week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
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
  static const VerificationMeta _dismissedMeta = const VerificationMeta(
    'dismissed',
  );
  @override
  late final GeneratedColumn<bool> dismissed = GeneratedColumn<bool>(
    'dismissed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dismissed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, week, json, createdAt, dismissed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_summary';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklySummaryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('week')) {
      context.handle(
        _weekMeta,
        week.isAcceptableOrUnknown(data['week']!, _weekMeta),
      );
    } else if (isInserting) {
      context.missing(_weekMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('dismissed')) {
      context.handle(
        _dismissedMeta,
        dismissed.isAcceptableOrUnknown(data['dismissed']!, _dismissedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklySummaryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklySummaryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      week: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      dismissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dismissed'],
      )!,
    );
  }

  @override
  $WeeklySummaryTable createAlias(String alias) {
    return $WeeklySummaryTable(attachedDatabase, alias);
  }
}

class WeeklySummaryData extends DataClass
    implements Insertable<WeeklySummaryData> {
  final int id;
  final int week;
  final String json;
  final DateTime createdAt;
  final bool dismissed;
  const WeeklySummaryData({
    required this.id,
    required this.week,
    required this.json,
    required this.createdAt,
    required this.dismissed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['week'] = Variable<int>(week);
    map['json'] = Variable<String>(json);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['dismissed'] = Variable<bool>(dismissed);
    return map;
  }

  WeeklySummaryCompanion toCompanion(bool nullToAbsent) {
    return WeeklySummaryCompanion(
      id: Value(id),
      week: Value(week),
      json: Value(json),
      createdAt: Value(createdAt),
      dismissed: Value(dismissed),
    );
  }

  factory WeeklySummaryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklySummaryData(
      id: serializer.fromJson<int>(json['id']),
      week: serializer.fromJson<int>(json['week']),
      json: serializer.fromJson<String>(json['json']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      dismissed: serializer.fromJson<bool>(json['dismissed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'week': serializer.toJson<int>(week),
      'json': serializer.toJson<String>(json),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'dismissed': serializer.toJson<bool>(dismissed),
    };
  }

  WeeklySummaryData copyWith({
    int? id,
    int? week,
    String? json,
    DateTime? createdAt,
    bool? dismissed,
  }) => WeeklySummaryData(
    id: id ?? this.id,
    week: week ?? this.week,
    json: json ?? this.json,
    createdAt: createdAt ?? this.createdAt,
    dismissed: dismissed ?? this.dismissed,
  );
  WeeklySummaryData copyWithCompanion(WeeklySummaryCompanion data) {
    return WeeklySummaryData(
      id: data.id.present ? data.id.value : this.id,
      week: data.week.present ? data.week.value : this.week,
      json: data.json.present ? data.json.value : this.json,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      dismissed: data.dismissed.present ? data.dismissed.value : this.dismissed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummaryData(')
          ..write('id: $id, ')
          ..write('week: $week, ')
          ..write('json: $json, ')
          ..write('createdAt: $createdAt, ')
          ..write('dismissed: $dismissed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, week, json, createdAt, dismissed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklySummaryData &&
          other.id == this.id &&
          other.week == this.week &&
          other.json == this.json &&
          other.createdAt == this.createdAt &&
          other.dismissed == this.dismissed);
}

class WeeklySummaryCompanion extends UpdateCompanion<WeeklySummaryData> {
  final Value<int> id;
  final Value<int> week;
  final Value<String> json;
  final Value<DateTime> createdAt;
  final Value<bool> dismissed;
  const WeeklySummaryCompanion({
    this.id = const Value.absent(),
    this.week = const Value.absent(),
    this.json = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.dismissed = const Value.absent(),
  });
  WeeklySummaryCompanion.insert({
    this.id = const Value.absent(),
    required int week,
    required String json,
    required DateTime createdAt,
    this.dismissed = const Value.absent(),
  }) : week = Value(week),
       json = Value(json),
       createdAt = Value(createdAt);
  static Insertable<WeeklySummaryData> custom({
    Expression<int>? id,
    Expression<int>? week,
    Expression<String>? json,
    Expression<DateTime>? createdAt,
    Expression<bool>? dismissed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (week != null) 'week': week,
      if (json != null) 'json': json,
      if (createdAt != null) 'created_at': createdAt,
      if (dismissed != null) 'dismissed': dismissed,
    });
  }

  WeeklySummaryCompanion copyWith({
    Value<int>? id,
    Value<int>? week,
    Value<String>? json,
    Value<DateTime>? createdAt,
    Value<bool>? dismissed,
  }) {
    return WeeklySummaryCompanion(
      id: id ?? this.id,
      week: week ?? this.week,
      json: json ?? this.json,
      createdAt: createdAt ?? this.createdAt,
      dismissed: dismissed ?? this.dismissed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (week.present) {
      map['week'] = Variable<int>(week.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (dismissed.present) {
      map['dismissed'] = Variable<bool>(dismissed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummaryCompanion(')
          ..write('id: $id, ')
          ..write('week: $week, ')
          ..write('json: $json, ')
          ..write('createdAt: $createdAt, ')
          ..write('dismissed: $dismissed')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListTable extends ShoppingList
    with TableInfo<$ShoppingListTable, ShoppingListData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _periodTypeMeta = const VerificationMeta(
    'periodType',
  );
  @override
  late final GeneratedColumn<String> periodType = GeneratedColumn<String>(
    'period_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsSnapshotMeta = const VerificationMeta(
    'settingsSnapshot',
  );
  @override
  late final GeneratedColumn<String> settingsSnapshot = GeneratedColumn<String>(
    'settings_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    periodType,
    startDate,
    endDate,
    settingsSnapshot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_list';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingListData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('period_type')) {
      context.handle(
        _periodTypeMeta,
        periodType.isAcceptableOrUnknown(data['period_type']!, _periodTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_periodTypeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('settings_snapshot')) {
      context.handle(
        _settingsSnapshotMeta,
        settingsSnapshot.isAcceptableOrUnknown(
          data['settings_snapshot']!,
          _settingsSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsSnapshotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingListData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingListData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      periodType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_type'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      settingsSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_snapshot'],
      )!,
    );
  }

  @override
  $ShoppingListTable createAlias(String alias) {
    return $ShoppingListTable(attachedDatabase, alias);
  }
}

class ShoppingListData extends DataClass
    implements Insertable<ShoppingListData> {
  final int id;
  final DateTime createdAt;
  final String periodType;
  final String startDate;
  final String endDate;
  final String settingsSnapshot;
  const ShoppingListData({
    required this.id,
    required this.createdAt,
    required this.periodType,
    required this.startDate,
    required this.endDate,
    required this.settingsSnapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['period_type'] = Variable<String>(periodType);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['settings_snapshot'] = Variable<String>(settingsSnapshot);
    return map;
  }

  ShoppingListCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      periodType: Value(periodType),
      startDate: Value(startDate),
      endDate: Value(endDate),
      settingsSnapshot: Value(settingsSnapshot),
    );
  }

  factory ShoppingListData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingListData(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      periodType: serializer.fromJson<String>(json['periodType']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      settingsSnapshot: serializer.fromJson<String>(json['settingsSnapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'periodType': serializer.toJson<String>(periodType),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'settingsSnapshot': serializer.toJson<String>(settingsSnapshot),
    };
  }

  ShoppingListData copyWith({
    int? id,
    DateTime? createdAt,
    String? periodType,
    String? startDate,
    String? endDate,
    String? settingsSnapshot,
  }) => ShoppingListData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    periodType: periodType ?? this.periodType,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    settingsSnapshot: settingsSnapshot ?? this.settingsSnapshot,
  );
  ShoppingListData copyWithCompanion(ShoppingListCompanion data) {
    return ShoppingListData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      periodType: data.periodType.present
          ? data.periodType.value
          : this.periodType,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      settingsSnapshot: data.settingsSnapshot.present
          ? data.settingsSnapshot.value
          : this.settingsSnapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('periodType: $periodType, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('settingsSnapshot: $settingsSnapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    periodType,
    startDate,
    endDate,
    settingsSnapshot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingListData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.periodType == this.periodType &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.settingsSnapshot == this.settingsSnapshot);
}

class ShoppingListCompanion extends UpdateCompanion<ShoppingListData> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<String> periodType;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<String> settingsSnapshot;
  const ShoppingListCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.periodType = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.settingsSnapshot = const Value.absent(),
  });
  ShoppingListCompanion.insert({
    this.id = const Value.absent(),
    required DateTime createdAt,
    required String periodType,
    required String startDate,
    required String endDate,
    required String settingsSnapshot,
  }) : createdAt = Value(createdAt),
       periodType = Value(periodType),
       startDate = Value(startDate),
       endDate = Value(endDate),
       settingsSnapshot = Value(settingsSnapshot);
  static Insertable<ShoppingListData> custom({
    Expression<int>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? periodType,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? settingsSnapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (periodType != null) 'period_type': periodType,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (settingsSnapshot != null) 'settings_snapshot': settingsSnapshot,
    });
  }

  ShoppingListCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? createdAt,
    Value<String>? periodType,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<String>? settingsSnapshot,
  }) {
    return ShoppingListCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      periodType: periodType ?? this.periodType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      settingsSnapshot: settingsSnapshot ?? this.settingsSnapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (periodType.present) {
      map['period_type'] = Variable<String>(periodType.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (settingsSnapshot.present) {
      map['settings_snapshot'] = Variable<String>(settingsSnapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('periodType: $periodType, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('settingsSnapshot: $settingsSnapshot')
          ..write(')'))
        .toString();
  }
}

class $ShoppingItemTable extends ShoppingItem
    with TableInfo<$ShoppingItemTable, ShoppingItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingItemTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<int> listId = GeneratedColumn<int>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shopping_list (id)',
    ),
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyNeededMeta = const VerificationMeta(
    'qtyNeeded',
  );
  @override
  late final GeneratedColumn<double> qtyNeeded = GeneratedColumn<double>(
    'qty_needed',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyToBuyMeta = const VerificationMeta(
    'qtyToBuy',
  );
  @override
  late final GeneratedColumn<double> qtyToBuy = GeneratedColumn<double>(
    'qty_to_buy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayTextMeta = const VerificationMeta(
    'displayText',
  );
  @override
  late final GeneratedColumn<String> displayText = GeneratedColumn<String>(
    'display_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lowUseMeta = const VerificationMeta('lowUse');
  @override
  late final GeneratedColumn<bool> lowUse = GeneratedColumn<bool>(
    'low_use',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("low_use" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tickedMeta = const VerificationMeta('ticked');
  @override
  late final GeneratedColumn<bool> ticked = GeneratedColumn<bool>(
    'ticked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ticked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listId,
    ingredientId,
    section,
    qtyNeeded,
    qtyToBuy,
    displayText,
    lowUse,
    ticked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingItemData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('qty_needed')) {
      context.handle(
        _qtyNeededMeta,
        qtyNeeded.isAcceptableOrUnknown(data['qty_needed']!, _qtyNeededMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyNeededMeta);
    }
    if (data.containsKey('qty_to_buy')) {
      context.handle(
        _qtyToBuyMeta,
        qtyToBuy.isAcceptableOrUnknown(data['qty_to_buy']!, _qtyToBuyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyToBuyMeta);
    }
    if (data.containsKey('display_text')) {
      context.handle(
        _displayTextMeta,
        displayText.isAcceptableOrUnknown(
          data['display_text']!,
          _displayTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayTextMeta);
    }
    if (data.containsKey('low_use')) {
      context.handle(
        _lowUseMeta,
        lowUse.isAcceptableOrUnknown(data['low_use']!, _lowUseMeta),
      );
    }
    if (data.containsKey('ticked')) {
      context.handle(
        _tickedMeta,
        ticked.isAcceptableOrUnknown(data['ticked']!, _tickedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingItemData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_id'],
      )!,
      ingredientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredient_id'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      qtyNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty_needed'],
      )!,
      qtyToBuy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty_to_buy'],
      )!,
      displayText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_text'],
      )!,
      lowUse: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}low_use'],
      )!,
      ticked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ticked'],
      )!,
    );
  }

  @override
  $ShoppingItemTable createAlias(String alias) {
    return $ShoppingItemTable(attachedDatabase, alias);
  }
}

class ShoppingItemData extends DataClass
    implements Insertable<ShoppingItemData> {
  final int id;
  final int listId;
  final String ingredientId;
  final String section;
  final double qtyNeeded;
  final double qtyToBuy;
  final String displayText;
  final bool lowUse;
  final bool ticked;
  const ShoppingItemData({
    required this.id,
    required this.listId,
    required this.ingredientId,
    required this.section,
    required this.qtyNeeded,
    required this.qtyToBuy,
    required this.displayText,
    required this.lowUse,
    required this.ticked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['list_id'] = Variable<int>(listId);
    map['ingredient_id'] = Variable<String>(ingredientId);
    map['section'] = Variable<String>(section);
    map['qty_needed'] = Variable<double>(qtyNeeded);
    map['qty_to_buy'] = Variable<double>(qtyToBuy);
    map['display_text'] = Variable<String>(displayText);
    map['low_use'] = Variable<bool>(lowUse);
    map['ticked'] = Variable<bool>(ticked);
    return map;
  }

  ShoppingItemCompanion toCompanion(bool nullToAbsent) {
    return ShoppingItemCompanion(
      id: Value(id),
      listId: Value(listId),
      ingredientId: Value(ingredientId),
      section: Value(section),
      qtyNeeded: Value(qtyNeeded),
      qtyToBuy: Value(qtyToBuy),
      displayText: Value(displayText),
      lowUse: Value(lowUse),
      ticked: Value(ticked),
    );
  }

  factory ShoppingItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingItemData(
      id: serializer.fromJson<int>(json['id']),
      listId: serializer.fromJson<int>(json['listId']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      section: serializer.fromJson<String>(json['section']),
      qtyNeeded: serializer.fromJson<double>(json['qtyNeeded']),
      qtyToBuy: serializer.fromJson<double>(json['qtyToBuy']),
      displayText: serializer.fromJson<String>(json['displayText']),
      lowUse: serializer.fromJson<bool>(json['lowUse']),
      ticked: serializer.fromJson<bool>(json['ticked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'listId': serializer.toJson<int>(listId),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'section': serializer.toJson<String>(section),
      'qtyNeeded': serializer.toJson<double>(qtyNeeded),
      'qtyToBuy': serializer.toJson<double>(qtyToBuy),
      'displayText': serializer.toJson<String>(displayText),
      'lowUse': serializer.toJson<bool>(lowUse),
      'ticked': serializer.toJson<bool>(ticked),
    };
  }

  ShoppingItemData copyWith({
    int? id,
    int? listId,
    String? ingredientId,
    String? section,
    double? qtyNeeded,
    double? qtyToBuy,
    String? displayText,
    bool? lowUse,
    bool? ticked,
  }) => ShoppingItemData(
    id: id ?? this.id,
    listId: listId ?? this.listId,
    ingredientId: ingredientId ?? this.ingredientId,
    section: section ?? this.section,
    qtyNeeded: qtyNeeded ?? this.qtyNeeded,
    qtyToBuy: qtyToBuy ?? this.qtyToBuy,
    displayText: displayText ?? this.displayText,
    lowUse: lowUse ?? this.lowUse,
    ticked: ticked ?? this.ticked,
  );
  ShoppingItemData copyWithCompanion(ShoppingItemCompanion data) {
    return ShoppingItemData(
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      section: data.section.present ? data.section.value : this.section,
      qtyNeeded: data.qtyNeeded.present ? data.qtyNeeded.value : this.qtyNeeded,
      qtyToBuy: data.qtyToBuy.present ? data.qtyToBuy.value : this.qtyToBuy,
      displayText: data.displayText.present
          ? data.displayText.value
          : this.displayText,
      lowUse: data.lowUse.present ? data.lowUse.value : this.lowUse,
      ticked: data.ticked.present ? data.ticked.value : this.ticked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemData(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('section: $section, ')
          ..write('qtyNeeded: $qtyNeeded, ')
          ..write('qtyToBuy: $qtyToBuy, ')
          ..write('displayText: $displayText, ')
          ..write('lowUse: $lowUse, ')
          ..write('ticked: $ticked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listId,
    ingredientId,
    section,
    qtyNeeded,
    qtyToBuy,
    displayText,
    lowUse,
    ticked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingItemData &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.ingredientId == this.ingredientId &&
          other.section == this.section &&
          other.qtyNeeded == this.qtyNeeded &&
          other.qtyToBuy == this.qtyToBuy &&
          other.displayText == this.displayText &&
          other.lowUse == this.lowUse &&
          other.ticked == this.ticked);
}

class ShoppingItemCompanion extends UpdateCompanion<ShoppingItemData> {
  final Value<int> id;
  final Value<int> listId;
  final Value<String> ingredientId;
  final Value<String> section;
  final Value<double> qtyNeeded;
  final Value<double> qtyToBuy;
  final Value<String> displayText;
  final Value<bool> lowUse;
  final Value<bool> ticked;
  const ShoppingItemCompanion({
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.section = const Value.absent(),
    this.qtyNeeded = const Value.absent(),
    this.qtyToBuy = const Value.absent(),
    this.displayText = const Value.absent(),
    this.lowUse = const Value.absent(),
    this.ticked = const Value.absent(),
  });
  ShoppingItemCompanion.insert({
    this.id = const Value.absent(),
    required int listId,
    required String ingredientId,
    required String section,
    required double qtyNeeded,
    required double qtyToBuy,
    required String displayText,
    this.lowUse = const Value.absent(),
    this.ticked = const Value.absent(),
  }) : listId = Value(listId),
       ingredientId = Value(ingredientId),
       section = Value(section),
       qtyNeeded = Value(qtyNeeded),
       qtyToBuy = Value(qtyToBuy),
       displayText = Value(displayText);
  static Insertable<ShoppingItemData> custom({
    Expression<int>? id,
    Expression<int>? listId,
    Expression<String>? ingredientId,
    Expression<String>? section,
    Expression<double>? qtyNeeded,
    Expression<double>? qtyToBuy,
    Expression<String>? displayText,
    Expression<bool>? lowUse,
    Expression<bool>? ticked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (section != null) 'section': section,
      if (qtyNeeded != null) 'qty_needed': qtyNeeded,
      if (qtyToBuy != null) 'qty_to_buy': qtyToBuy,
      if (displayText != null) 'display_text': displayText,
      if (lowUse != null) 'low_use': lowUse,
      if (ticked != null) 'ticked': ticked,
    });
  }

  ShoppingItemCompanion copyWith({
    Value<int>? id,
    Value<int>? listId,
    Value<String>? ingredientId,
    Value<String>? section,
    Value<double>? qtyNeeded,
    Value<double>? qtyToBuy,
    Value<String>? displayText,
    Value<bool>? lowUse,
    Value<bool>? ticked,
  }) {
    return ShoppingItemCompanion(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      ingredientId: ingredientId ?? this.ingredientId,
      section: section ?? this.section,
      qtyNeeded: qtyNeeded ?? this.qtyNeeded,
      qtyToBuy: qtyToBuy ?? this.qtyToBuy,
      displayText: displayText ?? this.displayText,
      lowUse: lowUse ?? this.lowUse,
      ticked: ticked ?? this.ticked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<int>(listId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (qtyNeeded.present) {
      map['qty_needed'] = Variable<double>(qtyNeeded.value);
    }
    if (qtyToBuy.present) {
      map['qty_to_buy'] = Variable<double>(qtyToBuy.value);
    }
    if (displayText.present) {
      map['display_text'] = Variable<String>(displayText.value);
    }
    if (lowUse.present) {
      map['low_use'] = Variable<bool>(lowUse.value);
    }
    if (ticked.present) {
      map['ticked'] = Variable<bool>(ticked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemCompanion(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('section: $section, ')
          ..write('qtyNeeded: $qtyNeeded, ')
          ..write('qtyToBuy: $qtyToBuy, ')
          ..write('displayText: $displayText, ')
          ..write('lowUse: $lowUse, ')
          ..write('ticked: $ticked')
          ..write(')'))
        .toString();
  }
}

class $ShoppingHaveTable extends ShoppingHave
    with TableInfo<$ShoppingHaveTable, ShoppingHaveData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingHaveTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _haveEnoughMeta = const VerificationMeta(
    'haveEnough',
  );
  @override
  late final GeneratedColumn<bool> haveEnough = GeneratedColumn<bool>(
    'have_enough',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("have_enough" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validUntilMeta = const VerificationMeta(
    'validUntil',
  );
  @override
  late final GeneratedColumn<String> validUntil = GeneratedColumn<String>(
    'valid_until',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ingredientId,
    haveEnough,
    qty,
    validUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_have';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingHaveData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('have_enough')) {
      context.handle(
        _haveEnoughMeta,
        haveEnough.isAcceptableOrUnknown(data['have_enough']!, _haveEnoughMeta),
      );
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    }
    if (data.containsKey('valid_until')) {
      context.handle(
        _validUntilMeta,
        validUntil.isAcceptableOrUnknown(data['valid_until']!, _validUntilMeta),
      );
    } else if (isInserting) {
      context.missing(_validUntilMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ingredientId};
  @override
  ShoppingHaveData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingHaveData(
      ingredientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredient_id'],
      )!,
      haveEnough: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}have_enough'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      ),
      validUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valid_until'],
      )!,
    );
  }

  @override
  $ShoppingHaveTable createAlias(String alias) {
    return $ShoppingHaveTable(attachedDatabase, alias);
  }
}

class ShoppingHaveData extends DataClass
    implements Insertable<ShoppingHaveData> {
  final String ingredientId;
  final bool haveEnough;
  final double? qty;
  final String validUntil;
  const ShoppingHaveData({
    required this.ingredientId,
    required this.haveEnough,
    this.qty,
    required this.validUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ingredient_id'] = Variable<String>(ingredientId);
    map['have_enough'] = Variable<bool>(haveEnough);
    if (!nullToAbsent || qty != null) {
      map['qty'] = Variable<double>(qty);
    }
    map['valid_until'] = Variable<String>(validUntil);
    return map;
  }

  ShoppingHaveCompanion toCompanion(bool nullToAbsent) {
    return ShoppingHaveCompanion(
      ingredientId: Value(ingredientId),
      haveEnough: Value(haveEnough),
      qty: qty == null && nullToAbsent ? const Value.absent() : Value(qty),
      validUntil: Value(validUntil),
    );
  }

  factory ShoppingHaveData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingHaveData(
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      haveEnough: serializer.fromJson<bool>(json['haveEnough']),
      qty: serializer.fromJson<double?>(json['qty']),
      validUntil: serializer.fromJson<String>(json['validUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ingredientId': serializer.toJson<String>(ingredientId),
      'haveEnough': serializer.toJson<bool>(haveEnough),
      'qty': serializer.toJson<double?>(qty),
      'validUntil': serializer.toJson<String>(validUntil),
    };
  }

  ShoppingHaveData copyWith({
    String? ingredientId,
    bool? haveEnough,
    Value<double?> qty = const Value.absent(),
    String? validUntil,
  }) => ShoppingHaveData(
    ingredientId: ingredientId ?? this.ingredientId,
    haveEnough: haveEnough ?? this.haveEnough,
    qty: qty.present ? qty.value : this.qty,
    validUntil: validUntil ?? this.validUntil,
  );
  ShoppingHaveData copyWithCompanion(ShoppingHaveCompanion data) {
    return ShoppingHaveData(
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      haveEnough: data.haveEnough.present
          ? data.haveEnough.value
          : this.haveEnough,
      qty: data.qty.present ? data.qty.value : this.qty,
      validUntil: data.validUntil.present
          ? data.validUntil.value
          : this.validUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingHaveData(')
          ..write('ingredientId: $ingredientId, ')
          ..write('haveEnough: $haveEnough, ')
          ..write('qty: $qty, ')
          ..write('validUntil: $validUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ingredientId, haveEnough, qty, validUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingHaveData &&
          other.ingredientId == this.ingredientId &&
          other.haveEnough == this.haveEnough &&
          other.qty == this.qty &&
          other.validUntil == this.validUntil);
}

class ShoppingHaveCompanion extends UpdateCompanion<ShoppingHaveData> {
  final Value<String> ingredientId;
  final Value<bool> haveEnough;
  final Value<double?> qty;
  final Value<String> validUntil;
  final Value<int> rowid;
  const ShoppingHaveCompanion({
    this.ingredientId = const Value.absent(),
    this.haveEnough = const Value.absent(),
    this.qty = const Value.absent(),
    this.validUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingHaveCompanion.insert({
    required String ingredientId,
    this.haveEnough = const Value.absent(),
    this.qty = const Value.absent(),
    required String validUntil,
    this.rowid = const Value.absent(),
  }) : ingredientId = Value(ingredientId),
       validUntil = Value(validUntil);
  static Insertable<ShoppingHaveData> custom({
    Expression<String>? ingredientId,
    Expression<bool>? haveEnough,
    Expression<double>? qty,
    Expression<String>? validUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (haveEnough != null) 'have_enough': haveEnough,
      if (qty != null) 'qty': qty,
      if (validUntil != null) 'valid_until': validUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingHaveCompanion copyWith({
    Value<String>? ingredientId,
    Value<bool>? haveEnough,
    Value<double?>? qty,
    Value<String>? validUntil,
    Value<int>? rowid,
  }) {
    return ShoppingHaveCompanion(
      ingredientId: ingredientId ?? this.ingredientId,
      haveEnough: haveEnough ?? this.haveEnough,
      qty: qty ?? this.qty,
      validUntil: validUntil ?? this.validUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (haveEnough.present) {
      map['have_enough'] = Variable<bool>(haveEnough.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (validUntil.present) {
      map['valid_until'] = Variable<String>(validUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingHaveCompanion(')
          ..write('ingredientId: $ingredientId, ')
          ..write('haveEnough: $haveEnough, ')
          ..write('qty: $qty, ')
          ..write('validUntil: $validUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimelineLogTable extends TimelineLog
    with TableInfo<$TimelineLogTable, TimelineLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimelineLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemKeyMeta = const VerificationMeta(
    'itemKey',
  );
  @override
  late final GeneratedColumn<String> itemKey = GeneratedColumn<String>(
    'item_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snoozeUntilMeta = const VerificationMeta(
    'snoozeUntil',
  );
  @override
  late final GeneratedColumn<DateTime> snoozeUntil = GeneratedColumn<DateTime>(
    'snooze_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    itemKey,
    state,
    reason,
    snoozeUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeline_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimelineLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('item_key')) {
      context.handle(
        _itemKeyMeta,
        itemKey.isAcceptableOrUnknown(data['item_key']!, _itemKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_itemKeyMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('snooze_until')) {
      context.handle(
        _snoozeUntilMeta,
        snoozeUntil.isAcceptableOrUnknown(
          data['snooze_until']!,
          _snoozeUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date, itemKey};
  @override
  TimelineLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimelineLogData(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      itemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_key'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      snoozeUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snooze_until'],
      ),
    );
  }

  @override
  $TimelineLogTable createAlias(String alias) {
    return $TimelineLogTable(attachedDatabase, alias);
  }
}

class TimelineLogData extends DataClass implements Insertable<TimelineLogData> {
  final String date;
  final String itemKey;
  final String state;
  final String? reason;
  final DateTime? snoozeUntil;
  const TimelineLogData({
    required this.date,
    required this.itemKey,
    required this.state,
    this.reason,
    this.snoozeUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['item_key'] = Variable<String>(itemKey);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || snoozeUntil != null) {
      map['snooze_until'] = Variable<DateTime>(snoozeUntil);
    }
    return map;
  }

  TimelineLogCompanion toCompanion(bool nullToAbsent) {
    return TimelineLogCompanion(
      date: Value(date),
      itemKey: Value(itemKey),
      state: Value(state),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      snoozeUntil: snoozeUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeUntil),
    );
  }

  factory TimelineLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimelineLogData(
      date: serializer.fromJson<String>(json['date']),
      itemKey: serializer.fromJson<String>(json['itemKey']),
      state: serializer.fromJson<String>(json['state']),
      reason: serializer.fromJson<String?>(json['reason']),
      snoozeUntil: serializer.fromJson<DateTime?>(json['snoozeUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'itemKey': serializer.toJson<String>(itemKey),
      'state': serializer.toJson<String>(state),
      'reason': serializer.toJson<String?>(reason),
      'snoozeUntil': serializer.toJson<DateTime?>(snoozeUntil),
    };
  }

  TimelineLogData copyWith({
    String? date,
    String? itemKey,
    String? state,
    Value<String?> reason = const Value.absent(),
    Value<DateTime?> snoozeUntil = const Value.absent(),
  }) => TimelineLogData(
    date: date ?? this.date,
    itemKey: itemKey ?? this.itemKey,
    state: state ?? this.state,
    reason: reason.present ? reason.value : this.reason,
    snoozeUntil: snoozeUntil.present ? snoozeUntil.value : this.snoozeUntil,
  );
  TimelineLogData copyWithCompanion(TimelineLogCompanion data) {
    return TimelineLogData(
      date: data.date.present ? data.date.value : this.date,
      itemKey: data.itemKey.present ? data.itemKey.value : this.itemKey,
      state: data.state.present ? data.state.value : this.state,
      reason: data.reason.present ? data.reason.value : this.reason,
      snoozeUntil: data.snoozeUntil.present
          ? data.snoozeUntil.value
          : this.snoozeUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimelineLogData(')
          ..write('date: $date, ')
          ..write('itemKey: $itemKey, ')
          ..write('state: $state, ')
          ..write('reason: $reason, ')
          ..write('snoozeUntil: $snoozeUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, itemKey, state, reason, snoozeUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimelineLogData &&
          other.date == this.date &&
          other.itemKey == this.itemKey &&
          other.state == this.state &&
          other.reason == this.reason &&
          other.snoozeUntil == this.snoozeUntil);
}

class TimelineLogCompanion extends UpdateCompanion<TimelineLogData> {
  final Value<String> date;
  final Value<String> itemKey;
  final Value<String> state;
  final Value<String?> reason;
  final Value<DateTime?> snoozeUntil;
  final Value<int> rowid;
  const TimelineLogCompanion({
    this.date = const Value.absent(),
    this.itemKey = const Value.absent(),
    this.state = const Value.absent(),
    this.reason = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimelineLogCompanion.insert({
    required String date,
    required String itemKey,
    required String state,
    this.reason = const Value.absent(),
    this.snoozeUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       itemKey = Value(itemKey),
       state = Value(state);
  static Insertable<TimelineLogData> custom({
    Expression<String>? date,
    Expression<String>? itemKey,
    Expression<String>? state,
    Expression<String>? reason,
    Expression<DateTime>? snoozeUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (itemKey != null) 'item_key': itemKey,
      if (state != null) 'state': state,
      if (reason != null) 'reason': reason,
      if (snoozeUntil != null) 'snooze_until': snoozeUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimelineLogCompanion copyWith({
    Value<String>? date,
    Value<String>? itemKey,
    Value<String>? state,
    Value<String?>? reason,
    Value<DateTime?>? snoozeUntil,
    Value<int>? rowid,
  }) {
    return TimelineLogCompanion(
      date: date ?? this.date,
      itemKey: itemKey ?? this.itemKey,
      state: state ?? this.state,
      reason: reason ?? this.reason,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (itemKey.present) {
      map['item_key'] = Variable<String>(itemKey.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (snoozeUntil.present) {
      map['snooze_until'] = Variable<DateTime>(snoozeUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimelineLogCompanion(')
          ..write('date: $date, ')
          ..write('itemKey: $itemKey, ')
          ..write('state: $state, ')
          ..write('reason: $reason, ')
          ..write('snoozeUntil: $snoozeUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StopCardDismissalTable extends StopCardDismissal
    with TableInfo<$StopCardDismissalTable, StopCardDismissalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopCardDismissalTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, trigger, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stop_card_dismissal';
  @override
  VerificationContext validateIntegrity(
    Insertable<StopCardDismissalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StopCardDismissalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StopCardDismissalData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $StopCardDismissalTable createAlias(String alias) {
    return $StopCardDismissalTable(attachedDatabase, alias);
  }
}

class StopCardDismissalData extends DataClass
    implements Insertable<StopCardDismissalData> {
  final int id;
  final String date;
  final String trigger;
  final DateTime at;
  const StopCardDismissalData({
    required this.id,
    required this.date,
    required this.trigger,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['trigger'] = Variable<String>(trigger);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  StopCardDismissalCompanion toCompanion(bool nullToAbsent) {
    return StopCardDismissalCompanion(
      id: Value(id),
      date: Value(date),
      trigger: Value(trigger),
      at: Value(at),
    );
  }

  factory StopCardDismissalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StopCardDismissalData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      trigger: serializer.fromJson<String>(json['trigger']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'trigger': serializer.toJson<String>(trigger),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  StopCardDismissalData copyWith({
    int? id,
    String? date,
    String? trigger,
    DateTime? at,
  }) => StopCardDismissalData(
    id: id ?? this.id,
    date: date ?? this.date,
    trigger: trigger ?? this.trigger,
    at: at ?? this.at,
  );
  StopCardDismissalData copyWithCompanion(StopCardDismissalCompanion data) {
    return StopCardDismissalData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StopCardDismissalData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('trigger: $trigger, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, trigger, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StopCardDismissalData &&
          other.id == this.id &&
          other.date == this.date &&
          other.trigger == this.trigger &&
          other.at == this.at);
}

class StopCardDismissalCompanion
    extends UpdateCompanion<StopCardDismissalData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> trigger;
  final Value<DateTime> at;
  const StopCardDismissalCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.trigger = const Value.absent(),
    this.at = const Value.absent(),
  });
  StopCardDismissalCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String trigger,
    required DateTime at,
  }) : date = Value(date),
       trigger = Value(trigger),
       at = Value(at);
  static Insertable<StopCardDismissalData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? trigger,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (trigger != null) 'trigger': trigger,
      if (at != null) 'at': at,
    });
  }

  StopCardDismissalCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? trigger,
    Value<DateTime>? at,
  }) {
    return StopCardDismissalCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      trigger: trigger ?? this.trigger,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopCardDismissalCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('trigger: $trigger, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DailyLogTable dailyLog = $DailyLogTable(this);
  late final $WorkoutSessionTable workoutSession = $WorkoutSessionTable(this);
  late final $SetLogTable setLog = $SetLogTable(this);
  late final $RunLogTable runLog = $RunLogTable(this);
  late final $ActivityLogTable activityLog = $ActivityLogTable(this);
  late final $MealLogTable mealLog = $MealLogTable(this);
  late final $SupplementLogTable supplementLog = $SupplementLogTable(this);
  late final $MeasurementTable measurement = $MeasurementTable(this);
  late final $PerformanceTestTable performanceTest = $PerformanceTestTable(
    this,
  );
  late final $CheckinTable checkin = $CheckinTable(this);
  late final $PhotoSummaryTable photoSummary = $PhotoSummaryTable(this);
  late final $LabResultTable labResult = $LabResultTable(this);
  late final $PlanOverrideTable planOverride = $PlanOverrideTable(this);
  late final $PersonalBestTable personalBest = $PersonalBestTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $CigaretteLogTable cigaretteLog = $CigaretteLogTable(this);
  late final $CravingLogTable cravingLog = $CravingLogTable(this);
  late final $WeeklySummaryTable weeklySummary = $WeeklySummaryTable(this);
  late final $ShoppingListTable shoppingList = $ShoppingListTable(this);
  late final $ShoppingItemTable shoppingItem = $ShoppingItemTable(this);
  late final $ShoppingHaveTable shoppingHave = $ShoppingHaveTable(this);
  late final $TimelineLogTable timelineLog = $TimelineLogTable(this);
  late final $StopCardDismissalTable stopCardDismissal =
      $StopCardDismissalTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dailyLog,
    workoutSession,
    setLog,
    runLog,
    activityLog,
    mealLog,
    supplementLog,
    measurement,
    performanceTest,
    checkin,
    photoSummary,
    labResult,
    planOverride,
    personalBest,
    settings,
    cigaretteLog,
    cravingLog,
    weeklySummary,
    shoppingList,
    shoppingItem,
    shoppingHave,
    timelineLog,
    stopCardDismissal,
  ];
}

typedef $$DailyLogTableCreateCompanionBuilder = DailyLogCompanion Function({
  required String date,
  Value<double?> weightKg,
  Value<int?> wakingHr,
  Value<double?> sleepH,
  Value<int?> steps,
  Value<double?> waterL,
  Value<int?> cigarettes,
  Value<bool?> proteinHit,
  Value<int?> kcal,
  Value<int?> energy_1_10,
  Value<String?> notes,
  Value<String?> bedtime,
  Value<String?> wakeTime,
  Value<int> rowid,
});
typedef $$DailyLogTableUpdateCompanionBuilder = DailyLogCompanion Function({
  Value<String> date,
  Value<double?> weightKg,
  Value<int?> wakingHr,
  Value<double?> sleepH,
  Value<int?> steps,
  Value<double?> waterL,
  Value<int?> cigarettes,
  Value<bool?> proteinHit,
  Value<int?> kcal,
  Value<int?> energy_1_10,
  Value<String?> notes,
  Value<String?> bedtime,
  Value<String?> wakeTime,
  Value<int> rowid,
});

class $$DailyLogTableFilterComposer
    extends Composer<_$AppDatabase, $DailyLogTable> {
  $$DailyLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wakingHr => $composableBuilder(
    column: $table.wakingHr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepH => $composableBuilder(
    column: $table.sleepH,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterL => $composableBuilder(
    column: $table.waterL,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cigarettes => $composableBuilder(
    column: $table.cigarettes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get proteinHit => $composableBuilder(
    column: $table.proteinHit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energy_1_10 => $composableBuilder(
    column: $table.energy_1_10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bedtime => $composableBuilder(
    column: $table.bedtime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wakeTime => $composableBuilder(
    column: $table.wakeTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyLogTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyLogTable> {
  $$DailyLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wakingHr => $composableBuilder(
    column: $table.wakingHr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepH => $composableBuilder(
    column: $table.sleepH,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterL => $composableBuilder(
    column: $table.waterL,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cigarettes => $composableBuilder(
    column: $table.cigarettes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get proteinHit => $composableBuilder(
    column: $table.proteinHit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energy_1_10 => $composableBuilder(
    column: $table.energy_1_10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bedtime => $composableBuilder(
    column: $table.bedtime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wakeTime => $composableBuilder(
    column: $table.wakeTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyLogTable> {
  $$DailyLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get wakingHr =>
      $composableBuilder(column: $table.wakingHr, builder: (column) => column);

  GeneratedColumn<double> get sleepH =>
      $composableBuilder(column: $table.sleepH, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<double> get waterL =>
      $composableBuilder(column: $table.waterL, builder: (column) => column);

  GeneratedColumn<int> get cigarettes => $composableBuilder(
    column: $table.cigarettes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get proteinHit => $composableBuilder(
    column: $table.proteinHit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<int> get energy_1_10 => $composableBuilder(
    column: $table.energy_1_10,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get bedtime =>
      $composableBuilder(column: $table.bedtime, builder: (column) => column);

  GeneratedColumn<String> get wakeTime =>
      $composableBuilder(column: $table.wakeTime, builder: (column) => column);
}

class $$DailyLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyLogTable,
          DailyLogData,
          $$DailyLogTableFilterComposer,
          $$DailyLogTableOrderingComposer,
          $$DailyLogTableAnnotationComposer,
          $$DailyLogTableCreateCompanionBuilder,
          $$DailyLogTableUpdateCompanionBuilder,
          (
            DailyLogData,
            BaseReferences<_$AppDatabase, $DailyLogTable, DailyLogData>,
          ),
          DailyLogData,
          PrefetchHooks Function()
        > {
  $$DailyLogTableTableManager(_$AppDatabase db, $DailyLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> wakingHr = const Value.absent(),
                Value<double?> sleepH = const Value.absent(),
                Value<int?> steps = const Value.absent(),
                Value<double?> waterL = const Value.absent(),
                Value<int?> cigarettes = const Value.absent(),
                Value<bool?> proteinHit = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<int?> energy_1_10 = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> bedtime = const Value.absent(),
                Value<String?> wakeTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyLogCompanion(
                date: date,
                weightKg: weightKg,
                wakingHr: wakingHr,
                sleepH: sleepH,
                steps: steps,
                waterL: waterL,
                cigarettes: cigarettes,
                proteinHit: proteinHit,
                kcal: kcal,
                energy_1_10: energy_1_10,
                notes: notes,
                bedtime: bedtime,
                wakeTime: wakeTime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<double?> weightKg = const Value.absent(),
                Value<int?> wakingHr = const Value.absent(),
                Value<double?> sleepH = const Value.absent(),
                Value<int?> steps = const Value.absent(),
                Value<double?> waterL = const Value.absent(),
                Value<int?> cigarettes = const Value.absent(),
                Value<bool?> proteinHit = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<int?> energy_1_10 = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> bedtime = const Value.absent(),
                Value<String?> wakeTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyLogCompanion.insert(
                date: date,
                weightKg: weightKg,
                wakingHr: wakingHr,
                sleepH: sleepH,
                steps: steps,
                waterL: waterL,
                cigarettes: cigarettes,
                proteinHit: proteinHit,
                kcal: kcal,
                energy_1_10: energy_1_10,
                notes: notes,
                bedtime: bedtime,
                wakeTime: wakeTime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyLogTable, DailyLogData>(table),
                  BaseReferences<_$AppDatabase, $DailyLogTable, DailyLogData>(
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

typedef $$DailyLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyLogTable,
      DailyLogData,
      $$DailyLogTableFilterComposer,
      $$DailyLogTableOrderingComposer,
      $$DailyLogTableAnnotationComposer,
      $$DailyLogTableCreateCompanionBuilder,
      $$DailyLogTableUpdateCompanionBuilder,
      (
        DailyLogData,
        BaseReferences<_$AppDatabase, $DailyLogTable, DailyLogData>,
      ),
      DailyLogData,
      PrefetchHooks Function()
    >;
typedef $$WorkoutSessionTableCreateCompanionBuilder =
    WorkoutSessionCompanion Function({
      Value<int> id,
      required String date,
      required String workoutId,
      required int phase,
      required int week,
      Value<bool> isDeload,
      Value<bool> isLightDay,
      required DateTime startedAt,
      Value<DateTime?> finishedAt,
      Value<String?> notes,
      Value<int?> energy,
      Value<String?> endReason,
    });
typedef $$WorkoutSessionTableUpdateCompanionBuilder =
    WorkoutSessionCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> workoutId,
      Value<int> phase,
      Value<int> week,
      Value<bool> isDeload,
      Value<bool> isLightDay,
      Value<DateTime> startedAt,
      Value<DateTime?> finishedAt,
      Value<String?> notes,
      Value<int?> energy,
      Value<String?> endReason,
    });

final class $$WorkoutSessionTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutSessionTable,
          WorkoutSessionData
        > {
  $$WorkoutSessionTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SetLogTable, List<SetLogData>> _setLogRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.setLog,
    aliasName: 'workout_session__id__set_log__session_id',
  );

  $$SetLogTableProcessedTableManager get setLogRefs {
    final manager = $$SetLogTableTableManager(
      $_db,
      $_db.setLog,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_setLogRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionTable> {
  $$WorkoutSessionTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeload => $composableBuilder(
    column: $table.isDeload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLightDay => $composableBuilder(
    column: $table.isLightDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endReason => $composableBuilder(
    column: $table.endReason,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> setLogRefs(
    Expression<bool> Function($$SetLogTableFilterComposer f) f,
  ) {
    final $$SetLogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLog,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogTableFilterComposer(
            $db: $db,
            $table: $db.setLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionTable> {
  $$WorkoutSessionTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeload => $composableBuilder(
    column: $table.isDeload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLightDay => $composableBuilder(
    column: $table.isLightDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endReason => $composableBuilder(
    column: $table.endReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSessionTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionTable> {
  $$WorkoutSessionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<int> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<int> get week =>
      $composableBuilder(column: $table.week, builder: (column) => column);

  GeneratedColumn<bool> get isDeload =>
      $composableBuilder(column: $table.isDeload, builder: (column) => column);

  GeneratedColumn<bool> get isLightDay => $composableBuilder(
    column: $table.isLightDay,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<String> get endReason =>
      $composableBuilder(column: $table.endReason, builder: (column) => column);

  Expression<T> setLogRefs<T extends Object>(
    Expression<T> Function($$SetLogTableAnnotationComposer a) f,
  ) {
    final $$SetLogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLog,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogTableAnnotationComposer(
            $db: $db,
            $table: $db.setLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionTable,
          WorkoutSessionData,
          $$WorkoutSessionTableFilterComposer,
          $$WorkoutSessionTableOrderingComposer,
          $$WorkoutSessionTableAnnotationComposer,
          $$WorkoutSessionTableCreateCompanionBuilder,
          $$WorkoutSessionTableUpdateCompanionBuilder,
          (WorkoutSessionData, $$WorkoutSessionTableReferences),
          WorkoutSessionData,
          PrefetchHooks Function({bool setLogRefs})
        > {
  $$WorkoutSessionTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<int> phase = const Value.absent(),
                Value<int> week = const Value.absent(),
                Value<bool> isDeload = const Value.absent(),
                Value<bool> isLightDay = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<String?> endReason = const Value.absent(),
              }) => WorkoutSessionCompanion(
                id: id,
                date: date,
                workoutId: workoutId,
                phase: phase,
                week: week,
                isDeload: isDeload,
                isLightDay: isLightDay,
                startedAt: startedAt,
                finishedAt: finishedAt,
                notes: notes,
                energy: energy,
                endReason: endReason,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String workoutId,
                required int phase,
                required int week,
                Value<bool> isDeload = const Value.absent(),
                Value<bool> isLightDay = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<String?> endReason = const Value.absent(),
              }) => WorkoutSessionCompanion.insert(
                id: id,
                date: date,
                workoutId: workoutId,
                phase: phase,
                week: week,
                isDeload: isDeload,
                isLightDay: isLightDay,
                startedAt: startedAt,
                finishedAt: finishedAt,
                notes: notes,
                energy: energy,
                endReason: endReason,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionTable, WorkoutSessionData>(table),
                  $$WorkoutSessionTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({setLogRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (setLogRefs) db.setLog],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (setLogRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutSessionData,
                      $WorkoutSessionTable,
                      SetLogData,
                      $SetLogTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutSessionTableReferences
                          ._setLogRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutSessionTableReferences(
                            db,
                            table,
                            p0,
                          ).setLogRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSessionTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionTable,
      WorkoutSessionData,
      $$WorkoutSessionTableFilterComposer,
      $$WorkoutSessionTableOrderingComposer,
      $$WorkoutSessionTableAnnotationComposer,
      $$WorkoutSessionTableCreateCompanionBuilder,
      $$WorkoutSessionTableUpdateCompanionBuilder,
      (WorkoutSessionData, $$WorkoutSessionTableReferences),
      WorkoutSessionData,
      PrefetchHooks Function({bool setLogRefs})
    >;
typedef $$SetLogTableCreateCompanionBuilder = SetLogCompanion Function({
  Value<int> id,
  required int sessionId,
  required String exerciseId,
  required int setNo,
  Value<double?> weightKg,
  Value<int?> reps,
  Value<int?> seconds,
  Value<double?> rpe,
  Value<bool> isSubstitute,
  Value<DateTime?> loggedAt,
});
typedef $$SetLogTableUpdateCompanionBuilder = SetLogCompanion Function({
  Value<int> id,
  Value<int> sessionId,
  Value<String> exerciseId,
  Value<int> setNo,
  Value<double?> weightKg,
  Value<int?> reps,
  Value<int?> seconds,
  Value<double?> rpe,
  Value<bool> isSubstitute,
  Value<DateTime?> loggedAt,
});

final class $$SetLogTableReferences
    extends BaseReferences<_$AppDatabase, $SetLogTable, SetLogData> {
  $$SetLogTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutSessionTable _sessionIdTable(_$AppDatabase db) =>
      db.workoutSession.createAlias('set_log__session_id__workout_session__id');

  $$WorkoutSessionTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$WorkoutSessionTableTableManager(
      $_db,
      $_db.workoutSession,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SetLogTableFilterComposer
    extends Composer<_$AppDatabase, $SetLogTable> {
  $$SetLogTableFilterComposer({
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

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNo => $composableBuilder(
    column: $table.setNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSubstitute => $composableBuilder(
    column: $table.isSubstitute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionTableFilterComposer get sessionId {
    final $$WorkoutSessionTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSession,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionTableFilterComposer(
            $db: $db,
            $table: $db.workoutSession,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogTableOrderingComposer
    extends Composer<_$AppDatabase, $SetLogTable> {
  $$SetLogTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNo => $composableBuilder(
    column: $table.setNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSubstitute => $composableBuilder(
    column: $table.isSubstitute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionTableOrderingComposer get sessionId {
    final $$WorkoutSessionTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSession,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSession,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetLogTable> {
  $$SetLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get setNo =>
      $composableBuilder(column: $table.setNo, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<bool> get isSubstitute => $composableBuilder(
    column: $table.isSubstitute,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  $$WorkoutSessionTableAnnotationComposer get sessionId {
    final $$WorkoutSessionTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSession,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSession,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SetLogTable,
          SetLogData,
          $$SetLogTableFilterComposer,
          $$SetLogTableOrderingComposer,
          $$SetLogTableAnnotationComposer,
          $$SetLogTableCreateCompanionBuilder,
          $$SetLogTableUpdateCompanionBuilder,
          (SetLogData, $$SetLogTableReferences),
          SetLogData,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SetLogTableTableManager(_$AppDatabase db, $SetLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> setNo = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<bool> isSubstitute = const Value.absent(),
                Value<DateTime?> loggedAt = const Value.absent(),
              }) => SetLogCompanion(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                setNo: setNo,
                weightKg: weightKg,
                reps: reps,
                seconds: seconds,
                rpe: rpe,
                isSubstitute: isSubstitute,
                loggedAt: loggedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required String exerciseId,
                required int setNo,
                Value<double?> weightKg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<bool> isSubstitute = const Value.absent(),
                Value<DateTime?> loggedAt = const Value.absent(),
              }) => SetLogCompanion.insert(
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                setNo: setNo,
                weightKg: weightKg,
                reps: reps,
                seconds: seconds,
                rpe: rpe,
                isSubstitute: isSubstitute,
                loggedAt: loggedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SetLogTable, SetLogData>(table),
                  $$SetLogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SetLogTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SetLogTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SetLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SetLogTable,
      SetLogData,
      $$SetLogTableFilterComposer,
      $$SetLogTableOrderingComposer,
      $$SetLogTableAnnotationComposer,
      $$SetLogTableCreateCompanionBuilder,
      $$SetLogTableUpdateCompanionBuilder,
      (SetLogData, $$SetLogTableReferences),
      SetLogData,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$RunLogTableCreateCompanionBuilder = RunLogCompanion Function({
  Value<int> id,
  required String date,
  required String type,
  Value<double?> distanceKm,
  Value<double?> durationMin,
  Value<String?> notes,
});
typedef $$RunLogTableUpdateCompanionBuilder = RunLogCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<String> type,
  Value<double?> distanceKm,
  Value<double?> durationMin,
  Value<String?> notes,
});

class $$RunLogTableFilterComposer
    extends Composer<_$AppDatabase, $RunLogTable> {
  $$RunLogTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RunLogTableOrderingComposer
    extends Composer<_$AppDatabase, $RunLogTable> {
  $$RunLogTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RunLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $RunLogTable> {
  $$RunLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$RunLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RunLogTable,
          RunLogData,
          $$RunLogTableFilterComposer,
          $$RunLogTableOrderingComposer,
          $$RunLogTableAnnotationComposer,
          $$RunLogTableCreateCompanionBuilder,
          $$RunLogTableUpdateCompanionBuilder,
          (RunLogData, BaseReferences<_$AppDatabase, $RunLogTable, RunLogData>),
          RunLogData,
          PrefetchHooks Function()
        > {
  $$RunLogTableTableManager(_$AppDatabase db, $RunLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RunLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double?> distanceKm = const Value.absent(),
                Value<double?> durationMin = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => RunLogCompanion(
                id: id,
                date: date,
                type: type,
                distanceKm: distanceKm,
                durationMin: durationMin,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String type,
                Value<double?> distanceKm = const Value.absent(),
                Value<double?> durationMin = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => RunLogCompanion.insert(
                id: id,
                date: date,
                type: type,
                distanceKm: distanceKm,
                durationMin: durationMin,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RunLogTable, RunLogData>(table),
                  BaseReferences<_$AppDatabase, $RunLogTable, RunLogData>(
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

typedef $$RunLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RunLogTable,
      RunLogData,
      $$RunLogTableFilterComposer,
      $$RunLogTableOrderingComposer,
      $$RunLogTableAnnotationComposer,
      $$RunLogTableCreateCompanionBuilder,
      $$RunLogTableUpdateCompanionBuilder,
      (RunLogData, BaseReferences<_$AppDatabase, $RunLogTable, RunLogData>),
      RunLogData,
      PrefetchHooks Function()
    >;
typedef $$ActivityLogTableCreateCompanionBuilder =
    ActivityLogCompanion Function({
      Value<int> id,
      required String date,
      required String type,
      Value<int?> minutes,
    });
typedef $$ActivityLogTableUpdateCompanionBuilder =
    ActivityLogCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> type,
      Value<int?> minutes,
    });

class $$ActivityLogTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivityLogTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);
}

class $$ActivityLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityLogTable,
          ActivityLogData,
          $$ActivityLogTableFilterComposer,
          $$ActivityLogTableOrderingComposer,
          $$ActivityLogTableAnnotationComposer,
          $$ActivityLogTableCreateCompanionBuilder,
          $$ActivityLogTableUpdateCompanionBuilder,
          (
            ActivityLogData,
            BaseReferences<_$AppDatabase, $ActivityLogTable, ActivityLogData>,
          ),
          ActivityLogData,
          PrefetchHooks Function()
        > {
  $$ActivityLogTableTableManager(_$AppDatabase db, $ActivityLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
              }) => ActivityLogCompanion(
                id: id,
                date: date,
                type: type,
                minutes: minutes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String type,
                Value<int?> minutes = const Value.absent(),
              }) => ActivityLogCompanion.insert(
                id: id,
                date: date,
                type: type,
                minutes: minutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityLogTable, ActivityLogData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ActivityLogTable,
                    ActivityLogData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityLogTable,
      ActivityLogData,
      $$ActivityLogTableFilterComposer,
      $$ActivityLogTableOrderingComposer,
      $$ActivityLogTableAnnotationComposer,
      $$ActivityLogTableCreateCompanionBuilder,
      $$ActivityLogTableUpdateCompanionBuilder,
      (
        ActivityLogData,
        BaseReferences<_$AppDatabase, $ActivityLogTable, ActivityLogData>,
      ),
      ActivityLogData,
      PrefetchHooks Function()
    >;
typedef $$MealLogTableCreateCompanionBuilder = MealLogCompanion Function({
  Value<int> id,
  required String date,
  required String slot,
  Value<bool> eaten,
  Value<String?> swappedFoodIds,
  Value<int?> kcal,
  Value<double?> proteinG,
});
typedef $$MealLogTableUpdateCompanionBuilder = MealLogCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<String> slot,
  Value<bool> eaten,
  Value<String?> swappedFoodIds,
  Value<int?> kcal,
  Value<double?> proteinG,
});

class $$MealLogTableFilterComposer
    extends Composer<_$AppDatabase, $MealLogTable> {
  $$MealLogTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get eaten => $composableBuilder(
    column: $table.eaten,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get swappedFoodIds => $composableBuilder(
    column: $table.swappedFoodIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealLogTableOrderingComposer
    extends Composer<_$AppDatabase, $MealLogTable> {
  $$MealLogTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get eaten => $composableBuilder(
    column: $table.eaten,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get swappedFoodIds => $composableBuilder(
    column: $table.swappedFoodIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealLogTable> {
  $$MealLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<bool> get eaten =>
      $composableBuilder(column: $table.eaten, builder: (column) => column);

  GeneratedColumn<String> get swappedFoodIds => $composableBuilder(
    column: $table.swappedFoodIds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);
}

class $$MealLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealLogTable,
          MealLogData,
          $$MealLogTableFilterComposer,
          $$MealLogTableOrderingComposer,
          $$MealLogTableAnnotationComposer,
          $$MealLogTableCreateCompanionBuilder,
          $$MealLogTableUpdateCompanionBuilder,
          (
            MealLogData,
            BaseReferences<_$AppDatabase, $MealLogTable, MealLogData>,
          ),
          MealLogData,
          PrefetchHooks Function()
        > {
  $$MealLogTableTableManager(_$AppDatabase db, $MealLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> slot = const Value.absent(),
                Value<bool> eaten = const Value.absent(),
                Value<String?> swappedFoodIds = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
              }) => MealLogCompanion(
                id: id,
                date: date,
                slot: slot,
                eaten: eaten,
                swappedFoodIds: swappedFoodIds,
                kcal: kcal,
                proteinG: proteinG,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String slot,
                Value<bool> eaten = const Value.absent(),
                Value<String?> swappedFoodIds = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
              }) => MealLogCompanion.insert(
                id: id,
                date: date,
                slot: slot,
                eaten: eaten,
                swappedFoodIds: swappedFoodIds,
                kcal: kcal,
                proteinG: proteinG,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealLogTable, MealLogData>(table),
                  BaseReferences<_$AppDatabase, $MealLogTable, MealLogData>(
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

typedef $$MealLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealLogTable,
      MealLogData,
      $$MealLogTableFilterComposer,
      $$MealLogTableOrderingComposer,
      $$MealLogTableAnnotationComposer,
      $$MealLogTableCreateCompanionBuilder,
      $$MealLogTableUpdateCompanionBuilder,
      (MealLogData, BaseReferences<_$AppDatabase, $MealLogTable, MealLogData>),
      MealLogData,
      PrefetchHooks Function()
    >;
typedef $$SupplementLogTableCreateCompanionBuilder =
    SupplementLogCompanion Function({
      Value<int> id,
      required String date,
      required String supplementId,
      Value<bool> taken,
      Value<String?> time,
    });
typedef $$SupplementLogTableUpdateCompanionBuilder =
    SupplementLogCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> supplementId,
      Value<bool> taken,
      Value<String?> time,
    });

class $$SupplementLogTableFilterComposer
    extends Composer<_$AppDatabase, $SupplementLogTable> {
  $$SupplementLogTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplementId => $composableBuilder(
    column: $table.supplementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taken => $composableBuilder(
    column: $table.taken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SupplementLogTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplementLogTable> {
  $$SupplementLogTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplementId => $composableBuilder(
    column: $table.supplementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taken => $composableBuilder(
    column: $table.taken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SupplementLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplementLogTable> {
  $$SupplementLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get supplementId => $composableBuilder(
    column: $table.supplementId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get taken =>
      $composableBuilder(column: $table.taken, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);
}

class $$SupplementLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplementLogTable,
          SupplementLogData,
          $$SupplementLogTableFilterComposer,
          $$SupplementLogTableOrderingComposer,
          $$SupplementLogTableAnnotationComposer,
          $$SupplementLogTableCreateCompanionBuilder,
          $$SupplementLogTableUpdateCompanionBuilder,
          (
            SupplementLogData,
            BaseReferences<
              _$AppDatabase,
              $SupplementLogTable,
              SupplementLogData
            >,
          ),
          SupplementLogData,
          PrefetchHooks Function()
        > {
  $$SupplementLogTableTableManager(_$AppDatabase db, $SupplementLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplementLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplementLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplementLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> supplementId = const Value.absent(),
                Value<bool> taken = const Value.absent(),
                Value<String?> time = const Value.absent(),
              }) => SupplementLogCompanion(
                id: id,
                date: date,
                supplementId: supplementId,
                taken: taken,
                time: time,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String supplementId,
                Value<bool> taken = const Value.absent(),
                Value<String?> time = const Value.absent(),
              }) => SupplementLogCompanion.insert(
                id: id,
                date: date,
                supplementId: supplementId,
                taken: taken,
                time: time,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SupplementLogTable, SupplementLogData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SupplementLogTable,
                    SupplementLogData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SupplementLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplementLogTable,
      SupplementLogData,
      $$SupplementLogTableFilterComposer,
      $$SupplementLogTableOrderingComposer,
      $$SupplementLogTableAnnotationComposer,
      $$SupplementLogTableCreateCompanionBuilder,
      $$SupplementLogTableUpdateCompanionBuilder,
      (
        SupplementLogData,
        BaseReferences<_$AppDatabase, $SupplementLogTable, SupplementLogData>,
      ),
      SupplementLogData,
      PrefetchHooks Function()
    >;
typedef $$MeasurementTableCreateCompanionBuilder =
    MeasurementCompanion Function({
      Value<int> id,
      required String date,
      Value<double?> waistCm,
      Value<double?> hipCm,
      Value<double?> chestCm,
      Value<double?> armCm,
      Value<double?> thighCm,
      Value<double?> shoulderCm,
      Value<double?> bodyfatScalePct,
    });
typedef $$MeasurementTableUpdateCompanionBuilder =
    MeasurementCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<double?> waistCm,
      Value<double?> hipCm,
      Value<double?> chestCm,
      Value<double?> armCm,
      Value<double?> thighCm,
      Value<double?> shoulderCm,
      Value<double?> bodyfatScalePct,
    });

class $$MeasurementTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementTable> {
  $$MeasurementTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipCm => $composableBuilder(
    column: $table.hipCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shoulderCm => $composableBuilder(
    column: $table.shoulderCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyfatScalePct => $composableBuilder(
    column: $table.bodyfatScalePct,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MeasurementTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementTable> {
  $$MeasurementTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipCm => $composableBuilder(
    column: $table.hipCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shoulderCm => $composableBuilder(
    column: $table.shoulderCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyfatScalePct => $composableBuilder(
    column: $table.bodyfatScalePct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MeasurementTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementTable> {
  $$MeasurementTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipCm =>
      $composableBuilder(column: $table.hipCm, builder: (column) => column);

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get armCm =>
      $composableBuilder(column: $table.armCm, builder: (column) => column);

  GeneratedColumn<double> get thighCm =>
      $composableBuilder(column: $table.thighCm, builder: (column) => column);

  GeneratedColumn<double> get shoulderCm => $composableBuilder(
    column: $table.shoulderCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bodyfatScalePct => $composableBuilder(
    column: $table.bodyfatScalePct,
    builder: (column) => column,
  );
}

class $$MeasurementTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementTable,
          MeasurementData,
          $$MeasurementTableFilterComposer,
          $$MeasurementTableOrderingComposer,
          $$MeasurementTableAnnotationComposer,
          $$MeasurementTableCreateCompanionBuilder,
          $$MeasurementTableUpdateCompanionBuilder,
          (
            MeasurementData,
            BaseReferences<_$AppDatabase, $MeasurementTable, MeasurementData>,
          ),
          MeasurementData,
          PrefetchHooks Function()
        > {
  $$MeasurementTableTableManager(_$AppDatabase db, $MeasurementTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<double?> shoulderCm = const Value.absent(),
                Value<double?> bodyfatScalePct = const Value.absent(),
              }) => MeasurementCompanion(
                id: id,
                date: date,
                waistCm: waistCm,
                hipCm: hipCm,
                chestCm: chestCm,
                armCm: armCm,
                thighCm: thighCm,
                shoulderCm: shoulderCm,
                bodyfatScalePct: bodyfatScalePct,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<double?> shoulderCm = const Value.absent(),
                Value<double?> bodyfatScalePct = const Value.absent(),
              }) => MeasurementCompanion.insert(
                id: id,
                date: date,
                waistCm: waistCm,
                hipCm: hipCm,
                chestCm: chestCm,
                armCm: armCm,
                thighCm: thighCm,
                shoulderCm: shoulderCm,
                bodyfatScalePct: bodyfatScalePct,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementTable, MeasurementData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MeasurementTable,
                    MeasurementData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MeasurementTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementTable,
      MeasurementData,
      $$MeasurementTableFilterComposer,
      $$MeasurementTableOrderingComposer,
      $$MeasurementTableAnnotationComposer,
      $$MeasurementTableCreateCompanionBuilder,
      $$MeasurementTableUpdateCompanionBuilder,
      (
        MeasurementData,
        BaseReferences<_$AppDatabase, $MeasurementTable, MeasurementData>,
      ),
      MeasurementData,
      PrefetchHooks Function()
    >;
typedef $$PerformanceTestTableCreateCompanionBuilder =
    PerformanceTestCompanion Function({
      Value<int> id,
      required String date,
      Value<int?> maxPushups,
      Value<int?> maxPullups,
      Value<int?> plankS,
      Value<double?> sitReachCm,
      Value<double?> fiveKMin,
    });
typedef $$PerformanceTestTableUpdateCompanionBuilder =
    PerformanceTestCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<int?> maxPushups,
      Value<int?> maxPullups,
      Value<int?> plankS,
      Value<double?> sitReachCm,
      Value<double?> fiveKMin,
    });

class $$PerformanceTestTableFilterComposer
    extends Composer<_$AppDatabase, $PerformanceTestTable> {
  $$PerformanceTestTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxPushups => $composableBuilder(
    column: $table.maxPushups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxPullups => $composableBuilder(
    column: $table.maxPullups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plankS => $composableBuilder(
    column: $table.plankS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sitReachCm => $composableBuilder(
    column: $table.sitReachCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiveKMin => $composableBuilder(
    column: $table.fiveKMin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PerformanceTestTableOrderingComposer
    extends Composer<_$AppDatabase, $PerformanceTestTable> {
  $$PerformanceTestTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxPushups => $composableBuilder(
    column: $table.maxPushups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxPullups => $composableBuilder(
    column: $table.maxPullups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plankS => $composableBuilder(
    column: $table.plankS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sitReachCm => $composableBuilder(
    column: $table.sitReachCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiveKMin => $composableBuilder(
    column: $table.fiveKMin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerformanceTestTableAnnotationComposer
    extends Composer<_$AppDatabase, $PerformanceTestTable> {
  $$PerformanceTestTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get maxPushups => $composableBuilder(
    column: $table.maxPushups,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxPullups => $composableBuilder(
    column: $table.maxPullups,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plankS =>
      $composableBuilder(column: $table.plankS, builder: (column) => column);

  GeneratedColumn<double> get sitReachCm => $composableBuilder(
    column: $table.sitReachCm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fiveKMin =>
      $composableBuilder(column: $table.fiveKMin, builder: (column) => column);
}

class $$PerformanceTestTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PerformanceTestTable,
          PerformanceTestData,
          $$PerformanceTestTableFilterComposer,
          $$PerformanceTestTableOrderingComposer,
          $$PerformanceTestTableAnnotationComposer,
          $$PerformanceTestTableCreateCompanionBuilder,
          $$PerformanceTestTableUpdateCompanionBuilder,
          (
            PerformanceTestData,
            BaseReferences<
              _$AppDatabase,
              $PerformanceTestTable,
              PerformanceTestData
            >,
          ),
          PerformanceTestData,
          PrefetchHooks Function()
        > {
  $$PerformanceTestTableTableManager(
    _$AppDatabase db,
    $PerformanceTestTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerformanceTestTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerformanceTestTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerformanceTestTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int?> maxPushups = const Value.absent(),
                Value<int?> maxPullups = const Value.absent(),
                Value<int?> plankS = const Value.absent(),
                Value<double?> sitReachCm = const Value.absent(),
                Value<double?> fiveKMin = const Value.absent(),
              }) => PerformanceTestCompanion(
                id: id,
                date: date,
                maxPushups: maxPushups,
                maxPullups: maxPullups,
                plankS: plankS,
                sitReachCm: sitReachCm,
                fiveKMin: fiveKMin,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                Value<int?> maxPushups = const Value.absent(),
                Value<int?> maxPullups = const Value.absent(),
                Value<int?> plankS = const Value.absent(),
                Value<double?> sitReachCm = const Value.absent(),
                Value<double?> fiveKMin = const Value.absent(),
              }) => PerformanceTestCompanion.insert(
                id: id,
                date: date,
                maxPushups: maxPushups,
                maxPullups: maxPullups,
                plankS: plankS,
                sitReachCm: sitReachCm,
                fiveKMin: fiveKMin,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerformanceTestTable, PerformanceTestData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PerformanceTestTable,
                    PerformanceTestData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PerformanceTestTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PerformanceTestTable,
      PerformanceTestData,
      $$PerformanceTestTableFilterComposer,
      $$PerformanceTestTableOrderingComposer,
      $$PerformanceTestTableAnnotationComposer,
      $$PerformanceTestTableCreateCompanionBuilder,
      $$PerformanceTestTableUpdateCompanionBuilder,
      (
        PerformanceTestData,
        BaseReferences<
          _$AppDatabase,
          $PerformanceTestTable,
          PerformanceTestData
        >,
      ),
      PerformanceTestData,
      PrefetchHooks Function()
    >;
typedef $$CheckinTableCreateCompanionBuilder = CheckinCompanion Function({
  Value<int> id,
  required String date,
  required int week,
  Value<double?> dWeight,
  Value<double?> dWaist,
  Value<String?> ruleFired,
  Value<String?> suggestion,
  Value<bool> accepted,
  Value<String?> reportText,
});
typedef $$CheckinTableUpdateCompanionBuilder = CheckinCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<int> week,
  Value<double?> dWeight,
  Value<double?> dWaist,
  Value<String?> ruleFired,
  Value<String?> suggestion,
  Value<bool> accepted,
  Value<String?> reportText,
});

class $$CheckinTableFilterComposer
    extends Composer<_$AppDatabase, $CheckinTable> {
  $$CheckinTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dWeight => $composableBuilder(
    column: $table.dWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dWaist => $composableBuilder(
    column: $table.dWaist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleFired => $composableBuilder(
    column: $table.ruleFired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestion => $composableBuilder(
    column: $table.suggestion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportText => $composableBuilder(
    column: $table.reportText,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CheckinTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckinTable> {
  $$CheckinTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dWeight => $composableBuilder(
    column: $table.dWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dWaist => $composableBuilder(
    column: $table.dWaist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleFired => $composableBuilder(
    column: $table.ruleFired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestion => $composableBuilder(
    column: $table.suggestion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportText => $composableBuilder(
    column: $table.reportText,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckinTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckinTable> {
  $$CheckinTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get week =>
      $composableBuilder(column: $table.week, builder: (column) => column);

  GeneratedColumn<double> get dWeight =>
      $composableBuilder(column: $table.dWeight, builder: (column) => column);

  GeneratedColumn<double> get dWaist =>
      $composableBuilder(column: $table.dWaist, builder: (column) => column);

  GeneratedColumn<String> get ruleFired =>
      $composableBuilder(column: $table.ruleFired, builder: (column) => column);

  GeneratedColumn<String> get suggestion => $composableBuilder(
    column: $table.suggestion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get accepted =>
      $composableBuilder(column: $table.accepted, builder: (column) => column);

  GeneratedColumn<String> get reportText => $composableBuilder(
    column: $table.reportText,
    builder: (column) => column,
  );
}

class $$CheckinTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckinTable,
          CheckinData,
          $$CheckinTableFilterComposer,
          $$CheckinTableOrderingComposer,
          $$CheckinTableAnnotationComposer,
          $$CheckinTableCreateCompanionBuilder,
          $$CheckinTableUpdateCompanionBuilder,
          (
            CheckinData,
            BaseReferences<_$AppDatabase, $CheckinTable, CheckinData>,
          ),
          CheckinData,
          PrefetchHooks Function()
        > {
  $$CheckinTableTableManager(_$AppDatabase db, $CheckinTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckinTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckinTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckinTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> week = const Value.absent(),
                Value<double?> dWeight = const Value.absent(),
                Value<double?> dWaist = const Value.absent(),
                Value<String?> ruleFired = const Value.absent(),
                Value<String?> suggestion = const Value.absent(),
                Value<bool> accepted = const Value.absent(),
                Value<String?> reportText = const Value.absent(),
              }) => CheckinCompanion(
                id: id,
                date: date,
                week: week,
                dWeight: dWeight,
                dWaist: dWaist,
                ruleFired: ruleFired,
                suggestion: suggestion,
                accepted: accepted,
                reportText: reportText,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required int week,
                Value<double?> dWeight = const Value.absent(),
                Value<double?> dWaist = const Value.absent(),
                Value<String?> ruleFired = const Value.absent(),
                Value<String?> suggestion = const Value.absent(),
                Value<bool> accepted = const Value.absent(),
                Value<String?> reportText = const Value.absent(),
              }) => CheckinCompanion.insert(
                id: id,
                date: date,
                week: week,
                dWeight: dWeight,
                dWaist: dWaist,
                ruleFired: ruleFired,
                suggestion: suggestion,
                accepted: accepted,
                reportText: reportText,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckinTable, CheckinData>(table),
                  BaseReferences<_$AppDatabase, $CheckinTable, CheckinData>(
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

typedef $$CheckinTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckinTable,
      CheckinData,
      $$CheckinTableFilterComposer,
      $$CheckinTableOrderingComposer,
      $$CheckinTableAnnotationComposer,
      $$CheckinTableCreateCompanionBuilder,
      $$CheckinTableUpdateCompanionBuilder,
      (CheckinData, BaseReferences<_$AppDatabase, $CheckinTable, CheckinData>),
      CheckinData,
      PrefetchHooks Function()
    >;
typedef $$PhotoSummaryTableCreateCompanionBuilder =
    PhotoSummaryCompanion Function({
      Value<int> id,
      required String date,
      Value<double?> bfLow,
      Value<double?> bfHigh,
      Value<String?> apt,
      Value<String?> roundedShoulders,
      Value<String?> topPriority,
      required String rawLine,
    });
typedef $$PhotoSummaryTableUpdateCompanionBuilder =
    PhotoSummaryCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<double?> bfLow,
      Value<double?> bfHigh,
      Value<String?> apt,
      Value<String?> roundedShoulders,
      Value<String?> topPriority,
      Value<String> rawLine,
    });

class $$PhotoSummaryTableFilterComposer
    extends Composer<_$AppDatabase, $PhotoSummaryTable> {
  $$PhotoSummaryTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bfLow => $composableBuilder(
    column: $table.bfLow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bfHigh => $composableBuilder(
    column: $table.bfHigh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apt => $composableBuilder(
    column: $table.apt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roundedShoulders => $composableBuilder(
    column: $table.roundedShoulders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topPriority => $composableBuilder(
    column: $table.topPriority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawLine => $composableBuilder(
    column: $table.rawLine,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhotoSummaryTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotoSummaryTable> {
  $$PhotoSummaryTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bfLow => $composableBuilder(
    column: $table.bfLow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bfHigh => $composableBuilder(
    column: $table.bfHigh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apt => $composableBuilder(
    column: $table.apt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roundedShoulders => $composableBuilder(
    column: $table.roundedShoulders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topPriority => $composableBuilder(
    column: $table.topPriority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawLine => $composableBuilder(
    column: $table.rawLine,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhotoSummaryTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotoSummaryTable> {
  $$PhotoSummaryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get bfLow =>
      $composableBuilder(column: $table.bfLow, builder: (column) => column);

  GeneratedColumn<double> get bfHigh =>
      $composableBuilder(column: $table.bfHigh, builder: (column) => column);

  GeneratedColumn<String> get apt =>
      $composableBuilder(column: $table.apt, builder: (column) => column);

  GeneratedColumn<String> get roundedShoulders => $composableBuilder(
    column: $table.roundedShoulders,
    builder: (column) => column,
  );

  GeneratedColumn<String> get topPriority => $composableBuilder(
    column: $table.topPriority,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawLine =>
      $composableBuilder(column: $table.rawLine, builder: (column) => column);
}

class $$PhotoSummaryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotoSummaryTable,
          PhotoSummaryData,
          $$PhotoSummaryTableFilterComposer,
          $$PhotoSummaryTableOrderingComposer,
          $$PhotoSummaryTableAnnotationComposer,
          $$PhotoSummaryTableCreateCompanionBuilder,
          $$PhotoSummaryTableUpdateCompanionBuilder,
          (
            PhotoSummaryData,
            BaseReferences<_$AppDatabase, $PhotoSummaryTable, PhotoSummaryData>,
          ),
          PhotoSummaryData,
          PrefetchHooks Function()
        > {
  $$PhotoSummaryTableTableManager(_$AppDatabase db, $PhotoSummaryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotoSummaryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotoSummaryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoSummaryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double?> bfLow = const Value.absent(),
                Value<double?> bfHigh = const Value.absent(),
                Value<String?> apt = const Value.absent(),
                Value<String?> roundedShoulders = const Value.absent(),
                Value<String?> topPriority = const Value.absent(),
                Value<String> rawLine = const Value.absent(),
              }) => PhotoSummaryCompanion(
                id: id,
                date: date,
                bfLow: bfLow,
                bfHigh: bfHigh,
                apt: apt,
                roundedShoulders: roundedShoulders,
                topPriority: topPriority,
                rawLine: rawLine,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                Value<double?> bfLow = const Value.absent(),
                Value<double?> bfHigh = const Value.absent(),
                Value<String?> apt = const Value.absent(),
                Value<String?> roundedShoulders = const Value.absent(),
                Value<String?> topPriority = const Value.absent(),
                required String rawLine,
              }) => PhotoSummaryCompanion.insert(
                id: id,
                date: date,
                bfLow: bfLow,
                bfHigh: bfHigh,
                apt: apt,
                roundedShoulders: roundedShoulders,
                topPriority: topPriority,
                rawLine: rawLine,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotoSummaryTable, PhotoSummaryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PhotoSummaryTable,
                    PhotoSummaryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhotoSummaryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotoSummaryTable,
      PhotoSummaryData,
      $$PhotoSummaryTableFilterComposer,
      $$PhotoSummaryTableOrderingComposer,
      $$PhotoSummaryTableAnnotationComposer,
      $$PhotoSummaryTableCreateCompanionBuilder,
      $$PhotoSummaryTableUpdateCompanionBuilder,
      (
        PhotoSummaryData,
        BaseReferences<_$AppDatabase, $PhotoSummaryTable, PhotoSummaryData>,
      ),
      PhotoSummaryData,
      PrefetchHooks Function()
    >;
typedef $$LabResultTableCreateCompanionBuilder = LabResultCompanion Function({
  Value<int> id,
  required String date,
  required String marker,
  required double value,
  Value<String?> unit,
});
typedef $$LabResultTableUpdateCompanionBuilder = LabResultCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<String> marker,
  Value<double> value,
  Value<String?> unit,
});

class $$LabResultTableFilterComposer
    extends Composer<_$AppDatabase, $LabResultTable> {
  $$LabResultTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marker => $composableBuilder(
    column: $table.marker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LabResultTableOrderingComposer
    extends Composer<_$AppDatabase, $LabResultTable> {
  $$LabResultTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marker => $composableBuilder(
    column: $table.marker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LabResultTableAnnotationComposer
    extends Composer<_$AppDatabase, $LabResultTable> {
  $$LabResultTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get marker =>
      $composableBuilder(column: $table.marker, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);
}

class $$LabResultTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LabResultTable,
          LabResultData,
          $$LabResultTableFilterComposer,
          $$LabResultTableOrderingComposer,
          $$LabResultTableAnnotationComposer,
          $$LabResultTableCreateCompanionBuilder,
          $$LabResultTableUpdateCompanionBuilder,
          (
            LabResultData,
            BaseReferences<_$AppDatabase, $LabResultTable, LabResultData>,
          ),
          LabResultData,
          PrefetchHooks Function()
        > {
  $$LabResultTableTableManager(_$AppDatabase db, $LabResultTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LabResultTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LabResultTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LabResultTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> marker = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String?> unit = const Value.absent(),
              }) => LabResultCompanion(
                id: id,
                date: date,
                marker: marker,
                value: value,
                unit: unit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String marker,
                required double value,
                Value<String?> unit = const Value.absent(),
              }) => LabResultCompanion.insert(
                id: id,
                date: date,
                marker: marker,
                value: value,
                unit: unit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LabResultTable, LabResultData>(table),
                  BaseReferences<_$AppDatabase, $LabResultTable, LabResultData>(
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

typedef $$LabResultTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LabResultTable,
      LabResultData,
      $$LabResultTableFilterComposer,
      $$LabResultTableOrderingComposer,
      $$LabResultTableAnnotationComposer,
      $$LabResultTableCreateCompanionBuilder,
      $$LabResultTableUpdateCompanionBuilder,
      (
        LabResultData,
        BaseReferences<_$AppDatabase, $LabResultTable, LabResultData>,
      ),
      LabResultData,
      PrefetchHooks Function()
    >;
typedef $$PlanOverrideTableCreateCompanionBuilder =
    PlanOverrideCompanion Function({
      Value<int> id,
      required String date,
      required String kind,
      required int delta,
      Value<String?> reason,
      Value<bool> active,
    });
typedef $$PlanOverrideTableUpdateCompanionBuilder =
    PlanOverrideCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> kind,
      Value<int> delta,
      Value<String?> reason,
      Value<bool> active,
    });

class $$PlanOverrideTableFilterComposer
    extends Composer<_$AppDatabase, $PlanOverrideTable> {
  $$PlanOverrideTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanOverrideTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanOverrideTable> {
  $$PlanOverrideTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanOverrideTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanOverrideTable> {
  $$PlanOverrideTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$PlanOverrideTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanOverrideTable,
          PlanOverrideData,
          $$PlanOverrideTableFilterComposer,
          $$PlanOverrideTableOrderingComposer,
          $$PlanOverrideTableAnnotationComposer,
          $$PlanOverrideTableCreateCompanionBuilder,
          $$PlanOverrideTableUpdateCompanionBuilder,
          (
            PlanOverrideData,
            BaseReferences<_$AppDatabase, $PlanOverrideTable, PlanOverrideData>,
          ),
          PlanOverrideData,
          PrefetchHooks Function()
        > {
  $$PlanOverrideTableTableManager(_$AppDatabase db, $PlanOverrideTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanOverrideTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanOverrideTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanOverrideTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => PlanOverrideCompanion(
                id: id,
                date: date,
                kind: kind,
                delta: delta,
                reason: reason,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String kind,
                required int delta,
                Value<String?> reason = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => PlanOverrideCompanion.insert(
                id: id,
                date: date,
                kind: kind,
                delta: delta,
                reason: reason,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanOverrideTable, PlanOverrideData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlanOverrideTable,
                    PlanOverrideData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanOverrideTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanOverrideTable,
      PlanOverrideData,
      $$PlanOverrideTableFilterComposer,
      $$PlanOverrideTableOrderingComposer,
      $$PlanOverrideTableAnnotationComposer,
      $$PlanOverrideTableCreateCompanionBuilder,
      $$PlanOverrideTableUpdateCompanionBuilder,
      (
        PlanOverrideData,
        BaseReferences<_$AppDatabase, $PlanOverrideTable, PlanOverrideData>,
      ),
      PlanOverrideData,
      PrefetchHooks Function()
    >;
typedef $$PersonalBestTableCreateCompanionBuilder =
    PersonalBestCompanion Function({
      Value<int> id,
      required String exerciseId,
      required String date,
      required String kind,
      required double value,
      Value<int?> setId,
    });
typedef $$PersonalBestTableUpdateCompanionBuilder =
    PersonalBestCompanion Function({
      Value<int> id,
      Value<String> exerciseId,
      Value<String> date,
      Value<String> kind,
      Value<double> value,
      Value<int?> setId,
    });

class $$PersonalBestTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalBestTable> {
  $$PersonalBestTableFilterComposer({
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

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setId => $composableBuilder(
    column: $table.setId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalBestTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalBestTable> {
  $$PersonalBestTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setId => $composableBuilder(
    column: $table.setId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalBestTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalBestTable> {
  $$PersonalBestTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get setId =>
      $composableBuilder(column: $table.setId, builder: (column) => column);
}

class $$PersonalBestTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalBestTable,
          PersonalBestData,
          $$PersonalBestTableFilterComposer,
          $$PersonalBestTableOrderingComposer,
          $$PersonalBestTableAnnotationComposer,
          $$PersonalBestTableCreateCompanionBuilder,
          $$PersonalBestTableUpdateCompanionBuilder,
          (
            PersonalBestData,
            BaseReferences<_$AppDatabase, $PersonalBestTable, PersonalBestData>,
          ),
          PersonalBestData,
          PrefetchHooks Function()
        > {
  $$PersonalBestTableTableManager(_$AppDatabase db, $PersonalBestTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalBestTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalBestTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalBestTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int?> setId = const Value.absent(),
              }) => PersonalBestCompanion(
                id: id,
                exerciseId: exerciseId,
                date: date,
                kind: kind,
                value: value,
                setId: setId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String exerciseId,
                required String date,
                required String kind,
                required double value,
                Value<int?> setId = const Value.absent(),
              }) => PersonalBestCompanion.insert(
                id: id,
                exerciseId: exerciseId,
                date: date,
                kind: kind,
                value: value,
                setId: setId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalBestTable, PersonalBestData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonalBestTable,
                    PersonalBestData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalBestTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalBestTable,
      PersonalBestData,
      $$PersonalBestTableFilterComposer,
      $$PersonalBestTableOrderingComposer,
      $$PersonalBestTableAnnotationComposer,
      $$PersonalBestTableCreateCompanionBuilder,
      $$PersonalBestTableUpdateCompanionBuilder,
      (
        PersonalBestData,
        BaseReferences<_$AppDatabase, $PersonalBestTable, PersonalBestData>,
      ),
      PersonalBestData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$CigaretteLogTableCreateCompanionBuilder =
    CigaretteLogCompanion Function({
      Value<int> id,
      required String date,
      required DateTime at,
      Value<String?> trigger,
    });
typedef $$CigaretteLogTableUpdateCompanionBuilder =
    CigaretteLogCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<DateTime> at,
      Value<String?> trigger,
    });

class $$CigaretteLogTableFilterComposer
    extends Composer<_$AppDatabase, $CigaretteLogTable> {
  $$CigaretteLogTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CigaretteLogTableOrderingComposer
    extends Composer<_$AppDatabase, $CigaretteLogTable> {
  $$CigaretteLogTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CigaretteLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $CigaretteLogTable> {
  $$CigaretteLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);
}

class $$CigaretteLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CigaretteLogTable,
          CigaretteLogData,
          $$CigaretteLogTableFilterComposer,
          $$CigaretteLogTableOrderingComposer,
          $$CigaretteLogTableAnnotationComposer,
          $$CigaretteLogTableCreateCompanionBuilder,
          $$CigaretteLogTableUpdateCompanionBuilder,
          (
            CigaretteLogData,
            BaseReferences<_$AppDatabase, $CigaretteLogTable, CigaretteLogData>,
          ),
          CigaretteLogData,
          PrefetchHooks Function()
        > {
  $$CigaretteLogTableTableManager(_$AppDatabase db, $CigaretteLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CigaretteLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CigaretteLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CigaretteLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> trigger = const Value.absent(),
              }) => CigaretteLogCompanion(
                id: id,
                date: date,
                at: at,
                trigger: trigger,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required DateTime at,
                Value<String?> trigger = const Value.absent(),
              }) => CigaretteLogCompanion.insert(
                id: id,
                date: date,
                at: at,
                trigger: trigger,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CigaretteLogTable, CigaretteLogData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CigaretteLogTable,
                    CigaretteLogData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CigaretteLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CigaretteLogTable,
      CigaretteLogData,
      $$CigaretteLogTableFilterComposer,
      $$CigaretteLogTableOrderingComposer,
      $$CigaretteLogTableAnnotationComposer,
      $$CigaretteLogTableCreateCompanionBuilder,
      $$CigaretteLogTableUpdateCompanionBuilder,
      (
        CigaretteLogData,
        BaseReferences<_$AppDatabase, $CigaretteLogTable, CigaretteLogData>,
      ),
      CigaretteLogData,
      PrefetchHooks Function()
    >;
typedef $$CravingLogTableCreateCompanionBuilder = CravingLogCompanion Function({
  Value<int> id,
  required String date,
  required DateTime at,
  required bool resisted,
  Value<String?> action,
});
typedef $$CravingLogTableUpdateCompanionBuilder = CravingLogCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<DateTime> at,
  Value<bool> resisted,
  Value<String?> action,
});

class $$CravingLogTableFilterComposer
    extends Composer<_$AppDatabase, $CravingLogTable> {
  $$CravingLogTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resisted => $composableBuilder(
    column: $table.resisted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CravingLogTableOrderingComposer
    extends Composer<_$AppDatabase, $CravingLogTable> {
  $$CravingLogTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resisted => $composableBuilder(
    column: $table.resisted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CravingLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $CravingLogTable> {
  $$CravingLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<bool> get resisted =>
      $composableBuilder(column: $table.resisted, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);
}

class $$CravingLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CravingLogTable,
          CravingLogData,
          $$CravingLogTableFilterComposer,
          $$CravingLogTableOrderingComposer,
          $$CravingLogTableAnnotationComposer,
          $$CravingLogTableCreateCompanionBuilder,
          $$CravingLogTableUpdateCompanionBuilder,
          (
            CravingLogData,
            BaseReferences<_$AppDatabase, $CravingLogTable, CravingLogData>,
          ),
          CravingLogData,
          PrefetchHooks Function()
        > {
  $$CravingLogTableTableManager(_$AppDatabase db, $CravingLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CravingLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CravingLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CravingLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<bool> resisted = const Value.absent(),
                Value<String?> action = const Value.absent(),
              }) => CravingLogCompanion(
                id: id,
                date: date,
                at: at,
                resisted: resisted,
                action: action,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required DateTime at,
                required bool resisted,
                Value<String?> action = const Value.absent(),
              }) => CravingLogCompanion.insert(
                id: id,
                date: date,
                at: at,
                resisted: resisted,
                action: action,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CravingLogTable, CravingLogData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CravingLogTable,
                    CravingLogData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CravingLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CravingLogTable,
      CravingLogData,
      $$CravingLogTableFilterComposer,
      $$CravingLogTableOrderingComposer,
      $$CravingLogTableAnnotationComposer,
      $$CravingLogTableCreateCompanionBuilder,
      $$CravingLogTableUpdateCompanionBuilder,
      (
        CravingLogData,
        BaseReferences<_$AppDatabase, $CravingLogTable, CravingLogData>,
      ),
      CravingLogData,
      PrefetchHooks Function()
    >;
typedef $$WeeklySummaryTableCreateCompanionBuilder =
    WeeklySummaryCompanion Function({
      Value<int> id,
      required int week,
      required String json,
      required DateTime createdAt,
      Value<bool> dismissed,
    });
typedef $$WeeklySummaryTableUpdateCompanionBuilder =
    WeeklySummaryCompanion Function({
      Value<int> id,
      Value<int> week,
      Value<String> json,
      Value<DateTime> createdAt,
      Value<bool> dismissed,
    });

class $$WeeklySummaryTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklySummaryTable> {
  $$WeeklySummaryTableFilterComposer({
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

  ColumnFilters<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dismissed => $composableBuilder(
    column: $table.dismissed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeklySummaryTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklySummaryTable> {
  $$WeeklySummaryTableOrderingComposer({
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

  ColumnOrderings<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dismissed => $composableBuilder(
    column: $table.dismissed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeklySummaryTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklySummaryTable> {
  $$WeeklySummaryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get week =>
      $composableBuilder(column: $table.week, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get dismissed =>
      $composableBuilder(column: $table.dismissed, builder: (column) => column);
}

class $$WeeklySummaryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeklySummaryTable,
          WeeklySummaryData,
          $$WeeklySummaryTableFilterComposer,
          $$WeeklySummaryTableOrderingComposer,
          $$WeeklySummaryTableAnnotationComposer,
          $$WeeklySummaryTableCreateCompanionBuilder,
          $$WeeklySummaryTableUpdateCompanionBuilder,
          (
            WeeklySummaryData,
            BaseReferences<
              _$AppDatabase,
              $WeeklySummaryTable,
              WeeklySummaryData
            >,
          ),
          WeeklySummaryData,
          PrefetchHooks Function()
        > {
  $$WeeklySummaryTableTableManager(_$AppDatabase db, $WeeklySummaryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklySummaryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklySummaryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklySummaryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> week = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> dismissed = const Value.absent(),
              }) => WeeklySummaryCompanion(
                id: id,
                week: week,
                json: json,
                createdAt: createdAt,
                dismissed: dismissed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int week,
                required String json,
                required DateTime createdAt,
                Value<bool> dismissed = const Value.absent(),
              }) => WeeklySummaryCompanion.insert(
                id: id,
                week: week,
                json: json,
                createdAt: createdAt,
                dismissed: dismissed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeeklySummaryTable, WeeklySummaryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WeeklySummaryTable,
                    WeeklySummaryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeklySummaryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeklySummaryTable,
      WeeklySummaryData,
      $$WeeklySummaryTableFilterComposer,
      $$WeeklySummaryTableOrderingComposer,
      $$WeeklySummaryTableAnnotationComposer,
      $$WeeklySummaryTableCreateCompanionBuilder,
      $$WeeklySummaryTableUpdateCompanionBuilder,
      (
        WeeklySummaryData,
        BaseReferences<_$AppDatabase, $WeeklySummaryTable, WeeklySummaryData>,
      ),
      WeeklySummaryData,
      PrefetchHooks Function()
    >;
typedef $$ShoppingListTableCreateCompanionBuilder =
    ShoppingListCompanion Function({
      Value<int> id,
      required DateTime createdAt,
      required String periodType,
      required String startDate,
      required String endDate,
      required String settingsSnapshot,
    });
typedef $$ShoppingListTableUpdateCompanionBuilder =
    ShoppingListCompanion Function({
      Value<int> id,
      Value<DateTime> createdAt,
      Value<String> periodType,
      Value<String> startDate,
      Value<String> endDate,
      Value<String> settingsSnapshot,
    });

final class $$ShoppingListTableReferences
    extends
        BaseReferences<_$AppDatabase, $ShoppingListTable, ShoppingListData> {
  $$ShoppingListTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShoppingItemTable, List<ShoppingItemData>>
  _shoppingItemRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.shoppingItem,
    aliasName: 'shopping_list__id__shopping_item__list_id',
  );

  $$ShoppingItemTableProcessedTableManager get shoppingItemRefs {
    final manager = $$ShoppingItemTableTableManager(
      $_db,
      $_db.shoppingItem,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_shoppingItemRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShoppingListTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingListTable> {
  $$ShoppingListTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsSnapshot => $composableBuilder(
    column: $table.settingsSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shoppingItemRefs(
    Expression<bool> Function($$ShoppingItemTableFilterComposer f) f,
  ) {
    final $$ShoppingItemTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingItem,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingItemTableFilterComposer(
            $db: $db,
            $table: $db.shoppingItem,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShoppingListTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingListTable> {
  $$ShoppingListTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsSnapshot => $composableBuilder(
    column: $table.settingsSnapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShoppingListTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingListTable> {
  $$ShoppingListTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get settingsSnapshot => $composableBuilder(
    column: $table.settingsSnapshot,
    builder: (column) => column,
  );

  Expression<T> shoppingItemRefs<T extends Object>(
    Expression<T> Function($$ShoppingItemTableAnnotationComposer a) f,
  ) {
    final $$ShoppingItemTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingItem,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingItemTableAnnotationComposer(
            $db: $db,
            $table: $db.shoppingItem,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShoppingListTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingListTable,
          ShoppingListData,
          $$ShoppingListTableFilterComposer,
          $$ShoppingListTableOrderingComposer,
          $$ShoppingListTableAnnotationComposer,
          $$ShoppingListTableCreateCompanionBuilder,
          $$ShoppingListTableUpdateCompanionBuilder,
          (ShoppingListData, $$ShoppingListTableReferences),
          ShoppingListData,
          PrefetchHooks Function({bool shoppingItemRefs})
        > {
  $$ShoppingListTableTableManager(_$AppDatabase db, $ShoppingListTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> periodType = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<String> settingsSnapshot = const Value.absent(),
              }) => ShoppingListCompanion(
                id: id,
                createdAt: createdAt,
                periodType: periodType,
                startDate: startDate,
                endDate: endDate,
                settingsSnapshot: settingsSnapshot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime createdAt,
                required String periodType,
                required String startDate,
                required String endDate,
                required String settingsSnapshot,
              }) => ShoppingListCompanion.insert(
                id: id,
                createdAt: createdAt,
                periodType: periodType,
                startDate: startDate,
                endDate: endDate,
                settingsSnapshot: settingsSnapshot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingListTable, ShoppingListData>(table),
                  $$ShoppingListTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shoppingItemRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (shoppingItemRefs) db.shoppingItem],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shoppingItemRefs)
                    await $_getPrefetchedDataByColumns<
                      ShoppingListData,
                      $ShoppingListTable,
                      ShoppingItemData,
                      $ShoppingItemTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShoppingListTableReferences
                          ._shoppingItemRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ShoppingListTableReferences(
                            db,
                            table,
                            p0,
                          ).shoppingItemRefs,
                      currentColumn: 'id',
                      referencedColumn: 'list_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShoppingListTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingListTable,
      ShoppingListData,
      $$ShoppingListTableFilterComposer,
      $$ShoppingListTableOrderingComposer,
      $$ShoppingListTableAnnotationComposer,
      $$ShoppingListTableCreateCompanionBuilder,
      $$ShoppingListTableUpdateCompanionBuilder,
      (ShoppingListData, $$ShoppingListTableReferences),
      ShoppingListData,
      PrefetchHooks Function({bool shoppingItemRefs})
    >;
typedef $$ShoppingItemTableCreateCompanionBuilder =
    ShoppingItemCompanion Function({
      Value<int> id,
      required int listId,
      required String ingredientId,
      required String section,
      required double qtyNeeded,
      required double qtyToBuy,
      required String displayText,
      Value<bool> lowUse,
      Value<bool> ticked,
    });
typedef $$ShoppingItemTableUpdateCompanionBuilder =
    ShoppingItemCompanion Function({
      Value<int> id,
      Value<int> listId,
      Value<String> ingredientId,
      Value<String> section,
      Value<double> qtyNeeded,
      Value<double> qtyToBuy,
      Value<String> displayText,
      Value<bool> lowUse,
      Value<bool> ticked,
    });

final class $$ShoppingItemTableReferences
    extends
        BaseReferences<_$AppDatabase, $ShoppingItemTable, ShoppingItemData> {
  $$ShoppingItemTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShoppingListTable _listIdTable(_$AppDatabase db) =>
      db.shoppingList.createAlias('shopping_item__list_id__shopping_list__id');

  $$ShoppingListTableProcessedTableManager get listId {
    final $_column = $_itemColumn<int>('list_id')!;

    final manager = $$ShoppingListTableTableManager(
      $_db,
      $_db.shoppingList,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShoppingItemTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingItemTable> {
  $$ShoppingItemTableFilterComposer({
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

  ColumnFilters<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qtyNeeded => $composableBuilder(
    column: $table.qtyNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qtyToBuy => $composableBuilder(
    column: $table.qtyToBuy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayText => $composableBuilder(
    column: $table.displayText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lowUse => $composableBuilder(
    column: $table.lowUse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ticked => $composableBuilder(
    column: $table.ticked,
    builder: (column) => ColumnFilters(column),
  );

  $$ShoppingListTableFilterComposer get listId {
    final $$ShoppingListTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingList,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListTableFilterComposer(
            $db: $db,
            $table: $db.shoppingList,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingItemTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingItemTable> {
  $$ShoppingItemTableOrderingComposer({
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

  ColumnOrderings<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qtyNeeded => $composableBuilder(
    column: $table.qtyNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qtyToBuy => $composableBuilder(
    column: $table.qtyToBuy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayText => $composableBuilder(
    column: $table.displayText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lowUse => $composableBuilder(
    column: $table.lowUse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ticked => $composableBuilder(
    column: $table.ticked,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShoppingListTableOrderingComposer get listId {
    final $$ShoppingListTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingList,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListTableOrderingComposer(
            $db: $db,
            $table: $db.shoppingList,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingItemTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingItemTable> {
  $$ShoppingItemTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<double> get qtyNeeded =>
      $composableBuilder(column: $table.qtyNeeded, builder: (column) => column);

  GeneratedColumn<double> get qtyToBuy =>
      $composableBuilder(column: $table.qtyToBuy, builder: (column) => column);

  GeneratedColumn<String> get displayText => $composableBuilder(
    column: $table.displayText,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lowUse =>
      $composableBuilder(column: $table.lowUse, builder: (column) => column);

  GeneratedColumn<bool> get ticked =>
      $composableBuilder(column: $table.ticked, builder: (column) => column);

  $$ShoppingListTableAnnotationComposer get listId {
    final $$ShoppingListTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingList,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListTableAnnotationComposer(
            $db: $db,
            $table: $db.shoppingList,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingItemTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingItemTable,
          ShoppingItemData,
          $$ShoppingItemTableFilterComposer,
          $$ShoppingItemTableOrderingComposer,
          $$ShoppingItemTableAnnotationComposer,
          $$ShoppingItemTableCreateCompanionBuilder,
          $$ShoppingItemTableUpdateCompanionBuilder,
          (ShoppingItemData, $$ShoppingItemTableReferences),
          ShoppingItemData,
          PrefetchHooks Function({bool listId})
        > {
  $$ShoppingItemTableTableManager(_$AppDatabase db, $ShoppingItemTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingItemTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingItemTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingItemTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> listId = const Value.absent(),
                Value<String> ingredientId = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<double> qtyNeeded = const Value.absent(),
                Value<double> qtyToBuy = const Value.absent(),
                Value<String> displayText = const Value.absent(),
                Value<bool> lowUse = const Value.absent(),
                Value<bool> ticked = const Value.absent(),
              }) => ShoppingItemCompanion(
                id: id,
                listId: listId,
                ingredientId: ingredientId,
                section: section,
                qtyNeeded: qtyNeeded,
                qtyToBuy: qtyToBuy,
                displayText: displayText,
                lowUse: lowUse,
                ticked: ticked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int listId,
                required String ingredientId,
                required String section,
                required double qtyNeeded,
                required double qtyToBuy,
                required String displayText,
                Value<bool> lowUse = const Value.absent(),
                Value<bool> ticked = const Value.absent(),
              }) => ShoppingItemCompanion.insert(
                id: id,
                listId: listId,
                ingredientId: ingredientId,
                section: section,
                qtyNeeded: qtyNeeded,
                qtyToBuy: qtyToBuy,
                displayText: displayText,
                lowUse: lowUse,
                ticked: ticked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingItemTable, ShoppingItemData>(table),
                  $$ShoppingItemTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$ShoppingItemTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$ShoppingItemTableReferences
                            ._listIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShoppingItemTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingItemTable,
      ShoppingItemData,
      $$ShoppingItemTableFilterComposer,
      $$ShoppingItemTableOrderingComposer,
      $$ShoppingItemTableAnnotationComposer,
      $$ShoppingItemTableCreateCompanionBuilder,
      $$ShoppingItemTableUpdateCompanionBuilder,
      (ShoppingItemData, $$ShoppingItemTableReferences),
      ShoppingItemData,
      PrefetchHooks Function({bool listId})
    >;
typedef $$ShoppingHaveTableCreateCompanionBuilder =
    ShoppingHaveCompanion Function({
      required String ingredientId,
      Value<bool> haveEnough,
      Value<double?> qty,
      required String validUntil,
      Value<int> rowid,
    });
typedef $$ShoppingHaveTableUpdateCompanionBuilder =
    ShoppingHaveCompanion Function({
      Value<String> ingredientId,
      Value<bool> haveEnough,
      Value<double?> qty,
      Value<String> validUntil,
      Value<int> rowid,
    });

class $$ShoppingHaveTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingHaveTable> {
  $$ShoppingHaveTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get haveEnough => $composableBuilder(
    column: $table.haveEnough,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShoppingHaveTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingHaveTable> {
  $$ShoppingHaveTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get haveEnough => $composableBuilder(
    column: $table.haveEnough,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShoppingHaveTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingHaveTable> {
  $$ShoppingHaveTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get haveEnough => $composableBuilder(
    column: $table.haveEnough,
    builder: (column) => column,
  );

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<String> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => column,
  );
}

class $$ShoppingHaveTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingHaveTable,
          ShoppingHaveData,
          $$ShoppingHaveTableFilterComposer,
          $$ShoppingHaveTableOrderingComposer,
          $$ShoppingHaveTableAnnotationComposer,
          $$ShoppingHaveTableCreateCompanionBuilder,
          $$ShoppingHaveTableUpdateCompanionBuilder,
          (
            ShoppingHaveData,
            BaseReferences<_$AppDatabase, $ShoppingHaveTable, ShoppingHaveData>,
          ),
          ShoppingHaveData,
          PrefetchHooks Function()
        > {
  $$ShoppingHaveTableTableManager(_$AppDatabase db, $ShoppingHaveTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingHaveTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingHaveTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingHaveTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ingredientId = const Value.absent(),
                Value<bool> haveEnough = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                Value<String> validUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingHaveCompanion(
                ingredientId: ingredientId,
                haveEnough: haveEnough,
                qty: qty,
                validUntil: validUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ingredientId,
                Value<bool> haveEnough = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                required String validUntil,
                Value<int> rowid = const Value.absent(),
              }) => ShoppingHaveCompanion.insert(
                ingredientId: ingredientId,
                haveEnough: haveEnough,
                qty: qty,
                validUntil: validUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingHaveTable, ShoppingHaveData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ShoppingHaveTable,
                    ShoppingHaveData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShoppingHaveTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingHaveTable,
      ShoppingHaveData,
      $$ShoppingHaveTableFilterComposer,
      $$ShoppingHaveTableOrderingComposer,
      $$ShoppingHaveTableAnnotationComposer,
      $$ShoppingHaveTableCreateCompanionBuilder,
      $$ShoppingHaveTableUpdateCompanionBuilder,
      (
        ShoppingHaveData,
        BaseReferences<_$AppDatabase, $ShoppingHaveTable, ShoppingHaveData>,
      ),
      ShoppingHaveData,
      PrefetchHooks Function()
    >;
typedef $$TimelineLogTableCreateCompanionBuilder =
    TimelineLogCompanion Function({
      required String date,
      required String itemKey,
      required String state,
      Value<String?> reason,
      Value<DateTime?> snoozeUntil,
      Value<int> rowid,
    });
typedef $$TimelineLogTableUpdateCompanionBuilder =
    TimelineLogCompanion Function({
      Value<String> date,
      Value<String> itemKey,
      Value<String> state,
      Value<String?> reason,
      Value<DateTime?> snoozeUntil,
      Value<int> rowid,
    });

class $$TimelineLogTableFilterComposer
    extends Composer<_$AppDatabase, $TimelineLogTable> {
  $$TimelineLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimelineLogTableOrderingComposer
    extends Composer<_$AppDatabase, $TimelineLogTable> {
  $$TimelineLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimelineLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimelineLogTable> {
  $$TimelineLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get itemKey =>
      $composableBuilder(column: $table.itemKey, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get snoozeUntil => $composableBuilder(
    column: $table.snoozeUntil,
    builder: (column) => column,
  );
}

class $$TimelineLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimelineLogTable,
          TimelineLogData,
          $$TimelineLogTableFilterComposer,
          $$TimelineLogTableOrderingComposer,
          $$TimelineLogTableAnnotationComposer,
          $$TimelineLogTableCreateCompanionBuilder,
          $$TimelineLogTableUpdateCompanionBuilder,
          (
            TimelineLogData,
            BaseReferences<_$AppDatabase, $TimelineLogTable, TimelineLogData>,
          ),
          TimelineLogData,
          PrefetchHooks Function()
        > {
  $$TimelineLogTableTableManager(_$AppDatabase db, $TimelineLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimelineLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimelineLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimelineLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<String> itemKey = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<DateTime?> snoozeUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineLogCompanion(
                date: date,
                itemKey: itemKey,
                state: state,
                reason: reason,
                snoozeUntil: snoozeUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                required String itemKey,
                required String state,
                Value<String?> reason = const Value.absent(),
                Value<DateTime?> snoozeUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineLogCompanion.insert(
                date: date,
                itemKey: itemKey,
                state: state,
                reason: reason,
                snoozeUntil: snoozeUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimelineLogTable, TimelineLogData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TimelineLogTable,
                    TimelineLogData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimelineLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimelineLogTable,
      TimelineLogData,
      $$TimelineLogTableFilterComposer,
      $$TimelineLogTableOrderingComposer,
      $$TimelineLogTableAnnotationComposer,
      $$TimelineLogTableCreateCompanionBuilder,
      $$TimelineLogTableUpdateCompanionBuilder,
      (
        TimelineLogData,
        BaseReferences<_$AppDatabase, $TimelineLogTable, TimelineLogData>,
      ),
      TimelineLogData,
      PrefetchHooks Function()
    >;
typedef $$StopCardDismissalTableCreateCompanionBuilder =
    StopCardDismissalCompanion Function({
      Value<int> id,
      required String date,
      required String trigger,
      required DateTime at,
    });
typedef $$StopCardDismissalTableUpdateCompanionBuilder =
    StopCardDismissalCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> trigger,
      Value<DateTime> at,
    });

class $$StopCardDismissalTableFilterComposer
    extends Composer<_$AppDatabase, $StopCardDismissalTable> {
  $$StopCardDismissalTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StopCardDismissalTableOrderingComposer
    extends Composer<_$AppDatabase, $StopCardDismissalTable> {
  $$StopCardDismissalTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StopCardDismissalTableAnnotationComposer
    extends Composer<_$AppDatabase, $StopCardDismissalTable> {
  $$StopCardDismissalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$StopCardDismissalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StopCardDismissalTable,
          StopCardDismissalData,
          $$StopCardDismissalTableFilterComposer,
          $$StopCardDismissalTableOrderingComposer,
          $$StopCardDismissalTableAnnotationComposer,
          $$StopCardDismissalTableCreateCompanionBuilder,
          $$StopCardDismissalTableUpdateCompanionBuilder,
          (
            StopCardDismissalData,
            BaseReferences<
              _$AppDatabase,
              $StopCardDismissalTable,
              StopCardDismissalData
            >,
          ),
          StopCardDismissalData,
          PrefetchHooks Function()
        > {
  $$StopCardDismissalTableTableManager(
    _$AppDatabase db,
    $StopCardDismissalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopCardDismissalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopCardDismissalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopCardDismissalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => StopCardDismissalCompanion(
                id: id,
                date: date,
                trigger: trigger,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String trigger,
                required DateTime at,
              }) => StopCardDismissalCompanion.insert(
                id: id,
                date: date,
                trigger: trigger,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StopCardDismissalTable, StopCardDismissalData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $StopCardDismissalTable,
                    StopCardDismissalData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StopCardDismissalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StopCardDismissalTable,
      StopCardDismissalData,
      $$StopCardDismissalTableFilterComposer,
      $$StopCardDismissalTableOrderingComposer,
      $$StopCardDismissalTableAnnotationComposer,
      $$StopCardDismissalTableCreateCompanionBuilder,
      $$StopCardDismissalTableUpdateCompanionBuilder,
      (
        StopCardDismissalData,
        BaseReferences<
          _$AppDatabase,
          $StopCardDismissalTable,
          StopCardDismissalData
        >,
      ),
      StopCardDismissalData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DailyLogTableTableManager get dailyLog =>
      $$DailyLogTableTableManager(_db, _db.dailyLog);
  $$WorkoutSessionTableTableManager get workoutSession =>
      $$WorkoutSessionTableTableManager(_db, _db.workoutSession);
  $$SetLogTableTableManager get setLog =>
      $$SetLogTableTableManager(_db, _db.setLog);
  $$RunLogTableTableManager get runLog =>
      $$RunLogTableTableManager(_db, _db.runLog);
  $$ActivityLogTableTableManager get activityLog =>
      $$ActivityLogTableTableManager(_db, _db.activityLog);
  $$MealLogTableTableManager get mealLog =>
      $$MealLogTableTableManager(_db, _db.mealLog);
  $$SupplementLogTableTableManager get supplementLog =>
      $$SupplementLogTableTableManager(_db, _db.supplementLog);
  $$MeasurementTableTableManager get measurement =>
      $$MeasurementTableTableManager(_db, _db.measurement);
  $$PerformanceTestTableTableManager get performanceTest =>
      $$PerformanceTestTableTableManager(_db, _db.performanceTest);
  $$CheckinTableTableManager get checkin =>
      $$CheckinTableTableManager(_db, _db.checkin);
  $$PhotoSummaryTableTableManager get photoSummary =>
      $$PhotoSummaryTableTableManager(_db, _db.photoSummary);
  $$LabResultTableTableManager get labResult =>
      $$LabResultTableTableManager(_db, _db.labResult);
  $$PlanOverrideTableTableManager get planOverride =>
      $$PlanOverrideTableTableManager(_db, _db.planOverride);
  $$PersonalBestTableTableManager get personalBest =>
      $$PersonalBestTableTableManager(_db, _db.personalBest);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$CigaretteLogTableTableManager get cigaretteLog =>
      $$CigaretteLogTableTableManager(_db, _db.cigaretteLog);
  $$CravingLogTableTableManager get cravingLog =>
      $$CravingLogTableTableManager(_db, _db.cravingLog);
  $$WeeklySummaryTableTableManager get weeklySummary =>
      $$WeeklySummaryTableTableManager(_db, _db.weeklySummary);
  $$ShoppingListTableTableManager get shoppingList =>
      $$ShoppingListTableTableManager(_db, _db.shoppingList);
  $$ShoppingItemTableTableManager get shoppingItem =>
      $$ShoppingItemTableTableManager(_db, _db.shoppingItem);
  $$ShoppingHaveTableTableManager get shoppingHave =>
      $$ShoppingHaveTableTableManager(_db, _db.shoppingHave);
  $$TimelineLogTableTableManager get timelineLog =>
      $$TimelineLogTableTableManager(_db, _db.timelineLog);
  $$StopCardDismissalTableTableManager get stopCardDismissal =>
      $$StopCardDismissalTableTableManager(_db, _db.stopCardDismissal);
}
