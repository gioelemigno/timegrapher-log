// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $WatchesTable extends Watches with TableInfo<$WatchesTable, Watch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<String> serial = GeneratedColumn<String>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _beatRateBphMeta = const VerificationMeta(
    'beatRateBph',
  );
  @override
  late final GeneratedColumn<int> beatRateBph = GeneratedColumn<int>(
    'beat_rate_bph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _liftAngleDegMeta = const VerificationMeta(
    'liftAngleDeg',
  );
  @override
  late final GeneratedColumn<double> liftAngleDeg = GeneratedColumn<double>(
    'lift_angle_deg',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoFileMeta = const VerificationMeta(
    'photoFile',
  );
  @override
  late final GeneratedColumn<String> photoFile = GeneratedColumn<String>(
    'photo_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    brand,
    serial,
    beatRateBph,
    liftAngleDeg,
    notes,
    photoFile,
    archived,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watches';
  @override
  VerificationContext validateIntegrity(
    Insertable<Watch> instance, {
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    }
    if (data.containsKey('beat_rate_bph')) {
      context.handle(
        _beatRateBphMeta,
        beatRateBph.isAcceptableOrUnknown(
          data['beat_rate_bph']!,
          _beatRateBphMeta,
        ),
      );
    }
    if (data.containsKey('lift_angle_deg')) {
      context.handle(
        _liftAngleDegMeta,
        liftAngleDeg.isAcceptableOrUnknown(
          data['lift_angle_deg']!,
          _liftAngleDegMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('photo_file')) {
      context.handle(
        _photoFileMeta,
        photoFile.isAcceptableOrUnknown(data['photo_file']!, _photoFileMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Watch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Watch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial'],
      )!,
      beatRateBph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}beat_rate_bph'],
      ),
      liftAngleDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lift_angle_deg'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      photoFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_file'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WatchesTable createAlias(String alias) {
    return $WatchesTable(attachedDatabase, alias);
  }
}

class Watch extends DataClass implements Insertable<Watch> {
  final int id;
  final String name;
  final String brand;
  final String serial;
  final int? beatRateBph;
  final double? liftAngleDeg;
  final String notes;

  /// Photo file, kept in the photo folder of "session" `-id`.
  final String? photoFile;
  final bool archived;
  final DateTime createdAt;
  const Watch({
    required this.id,
    required this.name,
    required this.brand,
    required this.serial,
    this.beatRateBph,
    this.liftAngleDeg,
    required this.notes,
    this.photoFile,
    required this.archived,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['brand'] = Variable<String>(brand);
    map['serial'] = Variable<String>(serial);
    if (!nullToAbsent || beatRateBph != null) {
      map['beat_rate_bph'] = Variable<int>(beatRateBph);
    }
    if (!nullToAbsent || liftAngleDeg != null) {
      map['lift_angle_deg'] = Variable<double>(liftAngleDeg);
    }
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || photoFile != null) {
      map['photo_file'] = Variable<String>(photoFile);
    }
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WatchesCompanion toCompanion(bool nullToAbsent) {
    return WatchesCompanion(
      id: Value(id),
      name: Value(name),
      brand: Value(brand),
      serial: Value(serial),
      beatRateBph: beatRateBph == null && nullToAbsent
          ? const Value.absent()
          : Value(beatRateBph),
      liftAngleDeg: liftAngleDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(liftAngleDeg),
      notes: Value(notes),
      photoFile: photoFile == null && nullToAbsent
          ? const Value.absent()
          : Value(photoFile),
      archived: Value(archived),
      createdAt: Value(createdAt),
    );
  }

  factory Watch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Watch(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String>(json['brand']),
      serial: serializer.fromJson<String>(json['serial']),
      beatRateBph: serializer.fromJson<int?>(json['beatRateBph']),
      liftAngleDeg: serializer.fromJson<double?>(json['liftAngleDeg']),
      notes: serializer.fromJson<String>(json['notes']),
      photoFile: serializer.fromJson<String?>(json['photoFile']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String>(brand),
      'serial': serializer.toJson<String>(serial),
      'beatRateBph': serializer.toJson<int?>(beatRateBph),
      'liftAngleDeg': serializer.toJson<double?>(liftAngleDeg),
      'notes': serializer.toJson<String>(notes),
      'photoFile': serializer.toJson<String?>(photoFile),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Watch copyWith({
    int? id,
    String? name,
    String? brand,
    String? serial,
    Value<int?> beatRateBph = const Value.absent(),
    Value<double?> liftAngleDeg = const Value.absent(),
    String? notes,
    Value<String?> photoFile = const Value.absent(),
    bool? archived,
    DateTime? createdAt,
  }) => Watch(
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    serial: serial ?? this.serial,
    beatRateBph: beatRateBph.present ? beatRateBph.value : this.beatRateBph,
    liftAngleDeg: liftAngleDeg.present ? liftAngleDeg.value : this.liftAngleDeg,
    notes: notes ?? this.notes,
    photoFile: photoFile.present ? photoFile.value : this.photoFile,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
  );
  Watch copyWithCompanion(WatchesCompanion data) {
    return Watch(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      serial: data.serial.present ? data.serial.value : this.serial,
      beatRateBph: data.beatRateBph.present
          ? data.beatRateBph.value
          : this.beatRateBph,
      liftAngleDeg: data.liftAngleDeg.present
          ? data.liftAngleDeg.value
          : this.liftAngleDeg,
      notes: data.notes.present ? data.notes.value : this.notes,
      photoFile: data.photoFile.present ? data.photoFile.value : this.photoFile,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Watch(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('serial: $serial, ')
          ..write('beatRateBph: $beatRateBph, ')
          ..write('liftAngleDeg: $liftAngleDeg, ')
          ..write('notes: $notes, ')
          ..write('photoFile: $photoFile, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    brand,
    serial,
    beatRateBph,
    liftAngleDeg,
    notes,
    photoFile,
    archived,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Watch &&
          other.id == this.id &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.serial == this.serial &&
          other.beatRateBph == this.beatRateBph &&
          other.liftAngleDeg == this.liftAngleDeg &&
          other.notes == this.notes &&
          other.photoFile == this.photoFile &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt);
}

class WatchesCompanion extends UpdateCompanion<Watch> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> brand;
  final Value<String> serial;
  final Value<int?> beatRateBph;
  final Value<double?> liftAngleDeg;
  final Value<String> notes;
  final Value<String?> photoFile;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  const WatchesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.serial = const Value.absent(),
    this.beatRateBph = const Value.absent(),
    this.liftAngleDeg = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoFile = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WatchesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.serial = const Value.absent(),
    this.beatRateBph = const Value.absent(),
    this.liftAngleDeg = const Value.absent(),
    this.notes = const Value.absent(),
    this.photoFile = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Watch> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? serial,
    Expression<int>? beatRateBph,
    Expression<double>? liftAngleDeg,
    Expression<String>? notes,
    Expression<String>? photoFile,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (serial != null) 'serial': serial,
      if (beatRateBph != null) 'beat_rate_bph': beatRateBph,
      if (liftAngleDeg != null) 'lift_angle_deg': liftAngleDeg,
      if (notes != null) 'notes': notes,
      if (photoFile != null) 'photo_file': photoFile,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? brand,
    Value<String>? serial,
    Value<int?>? beatRateBph,
    Value<double?>? liftAngleDeg,
    Value<String>? notes,
    Value<String?>? photoFile,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
  }) {
    return WatchesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      serial: serial ?? this.serial,
      beatRateBph: beatRateBph ?? this.beatRateBph,
      liftAngleDeg: liftAngleDeg ?? this.liftAngleDeg,
      notes: notes ?? this.notes,
      photoFile: photoFile ?? this.photoFile,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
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
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (serial.present) {
      map['serial'] = Variable<String>(serial.value);
    }
    if (beatRateBph.present) {
      map['beat_rate_bph'] = Variable<int>(beatRateBph.value);
    }
    if (liftAngleDeg.present) {
      map['lift_angle_deg'] = Variable<double>(liftAngleDeg.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (photoFile.present) {
      map['photo_file'] = Variable<String>(photoFile.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('serial: $serial, ')
          ..write('beatRateBph: $beatRateBph, ')
          ..write('liftAngleDeg: $liftAngleDeg, ')
          ..write('notes: $notes, ')
          ..write('photoFile: $photoFile, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _watchNameMeta = const VerificationMeta(
    'watchName',
  );
  @override
  late final GeneratedColumn<String> watchName = GeneratedColumn<String>(
    'watch_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _beatRateBphMeta = const VerificationMeta(
    'beatRateBph',
  );
  @override
  late final GeneratedColumn<int> beatRateBph = GeneratedColumn<int>(
    'beat_rate_bph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _liftAngleDegMeta = const VerificationMeta(
    'liftAngleDeg',
  );
  @override
  late final GeneratedColumn<double> liftAngleDeg = GeneratedColumn<double>(
    'lift_angle_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureCMeta = const VerificationMeta(
    'temperatureC',
  );
  @override
  late final GeneratedColumn<double> temperatureC = GeneratedColumn<double>(
    'temperature_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _demagnetizedMeta = const VerificationMeta(
    'demagnetized',
  );
  @override
  late final GeneratedColumn<bool> demagnetized = GeneratedColumn<bool>(
    'demagnetized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demagnetized" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _periodSMeta = const VerificationMeta(
    'periodS',
  );
  @override
  late final GeneratedColumn<int> periodS = GeneratedColumn<int>(
    'period_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settleSMeta = const VerificationMeta(
    'settleS',
  );
  @override
  late final GeneratedColumn<int> settleS = GeneratedColumn<int>(
    'settle_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullUpdatesNMeta = const VerificationMeta(
    'fullUpdatesN',
  );
  @override
  late final GeneratedColumn<int> fullUpdatesN = GeneratedColumn<int>(
    'full_updates_n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windAtMeta = const VerificationMeta('windAt');
  @override
  late final GeneratedColumn<DateTime> windAt = GeneratedColumn<DateTime>(
    'wind_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restMinMeta = const VerificationMeta(
    'restMin',
  );
  @override
  late final GeneratedColumn<int> restMin = GeneratedColumn<int>(
    'rest_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mountPhotoFileMeta = const VerificationMeta(
    'mountPhotoFile',
  );
  @override
  late final GeneratedColumn<String> mountPhotoFile = GeneratedColumn<String>(
    'mount_photo_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionsOrderMeta = const VerificationMeta(
    'positionsOrder',
  );
  @override
  late final GeneratedColumn<String> positionsOrder = GeneratedColumn<String>(
    'positions_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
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
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('setup'),
  );
  static const VerificationMeta _currentIndexMeta = const VerificationMeta(
    'currentIndex',
  );
  @override
  late final GeneratedColumn<int> currentIndex = GeneratedColumn<int>(
    'current_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _linkedSessionIdMeta = const VerificationMeta(
    'linkedSessionId',
  );
  @override
  late final GeneratedColumn<int> linkedSessionId = GeneratedColumn<int>(
    'linked_session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _restGraceSMeta = const VerificationMeta(
    'restGraceS',
  );
  @override
  late final GeneratedColumn<int> restGraceS = GeneratedColumn<int>(
    'rest_grace_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _restExpireSMeta = const VerificationMeta(
    'restExpireS',
  );
  @override
  late final GeneratedColumn<int> restExpireS = GeneratedColumn<int>(
    'rest_expire_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(900),
  );
  static const VerificationMeta _posGraceSMeta = const VerificationMeta(
    'posGraceS',
  );
  @override
  late final GeneratedColumn<int> posGraceS = GeneratedColumn<int>(
    'pos_grace_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _posExpireSMeta = const VerificationMeta(
    'posExpireS',
  );
  @override
  late final GeneratedColumn<int> posExpireS = GeneratedColumn<int>(
    'pos_expire_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _restDelaySMeta = const VerificationMeta(
    'restDelayS',
  );
  @override
  late final GeneratedColumn<double> restDelayS = GeneratedColumn<double>(
    'rest_delay_s',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restStatusMeta = const VerificationMeta(
    'restStatus',
  );
  @override
  late final GeneratedColumn<String> restStatus = GeneratedColumn<String>(
    'rest_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ok'),
  );
  static const VerificationMeta _invalidMeta = const VerificationMeta(
    'invalid',
  );
  @override
  late final GeneratedColumn<bool> invalid = GeneratedColumn<bool>(
    'invalid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("invalid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _invalidReasonMeta = const VerificationMeta(
    'invalidReason',
  );
  @override
  late final GeneratedColumn<String> invalidReason = GeneratedColumn<String>(
    'invalid_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _watchIdMeta = const VerificationMeta(
    'watchId',
  );
  @override
  late final GeneratedColumn<int> watchId = GeneratedColumn<int>(
    'watch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('initial'),
  );
  static const VerificationMeta _diagnosisMeta = const VerificationMeta(
    'diagnosis',
  );
  @override
  late final GeneratedColumn<String> diagnosis = GeneratedColumn<String>(
    'diagnosis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _placeShownAtMeta = const VerificationMeta(
    'placeShownAt',
  );
  @override
  late final GeneratedColumn<DateTime> placeShownAt = GeneratedColumn<DateTime>(
    'place_shown_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    watchName,
    beatRateBph,
    liftAngleDeg,
    temperatureC,
    demagnetized,
    notes,
    periodS,
    settleS,
    fullUpdatesN,
    windAt,
    restMin,
    mountPhotoFile,
    positionsOrder,
    appVersion,
    createdAt,
    stage,
    currentIndex,
    linkedSessionId,
    restGraceS,
    restExpireS,
    posGraceS,
    posExpireS,
    restDelayS,
    restStatus,
    invalid,
    invalidReason,
    watchId,
    kind,
    diagnosis,
    placeShownAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('watch_name')) {
      context.handle(
        _watchNameMeta,
        watchName.isAcceptableOrUnknown(data['watch_name']!, _watchNameMeta),
      );
    }
    if (data.containsKey('beat_rate_bph')) {
      context.handle(
        _beatRateBphMeta,
        beatRateBph.isAcceptableOrUnknown(
          data['beat_rate_bph']!,
          _beatRateBphMeta,
        ),
      );
    }
    if (data.containsKey('lift_angle_deg')) {
      context.handle(
        _liftAngleDegMeta,
        liftAngleDeg.isAcceptableOrUnknown(
          data['lift_angle_deg']!,
          _liftAngleDegMeta,
        ),
      );
    }
    if (data.containsKey('temperature_c')) {
      context.handle(
        _temperatureCMeta,
        temperatureC.isAcceptableOrUnknown(
          data['temperature_c']!,
          _temperatureCMeta,
        ),
      );
    }
    if (data.containsKey('demagnetized')) {
      context.handle(
        _demagnetizedMeta,
        demagnetized.isAcceptableOrUnknown(
          data['demagnetized']!,
          _demagnetizedMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('period_s')) {
      context.handle(
        _periodSMeta,
        periodS.isAcceptableOrUnknown(data['period_s']!, _periodSMeta),
      );
    } else if (isInserting) {
      context.missing(_periodSMeta);
    }
    if (data.containsKey('settle_s')) {
      context.handle(
        _settleSMeta,
        settleS.isAcceptableOrUnknown(data['settle_s']!, _settleSMeta),
      );
    } else if (isInserting) {
      context.missing(_settleSMeta);
    }
    if (data.containsKey('full_updates_n')) {
      context.handle(
        _fullUpdatesNMeta,
        fullUpdatesN.isAcceptableOrUnknown(
          data['full_updates_n']!,
          _fullUpdatesNMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fullUpdatesNMeta);
    }
    if (data.containsKey('wind_at')) {
      context.handle(
        _windAtMeta,
        windAt.isAcceptableOrUnknown(data['wind_at']!, _windAtMeta),
      );
    }
    if (data.containsKey('rest_min')) {
      context.handle(
        _restMinMeta,
        restMin.isAcceptableOrUnknown(data['rest_min']!, _restMinMeta),
      );
    } else if (isInserting) {
      context.missing(_restMinMeta);
    }
    if (data.containsKey('mount_photo_file')) {
      context.handle(
        _mountPhotoFileMeta,
        mountPhotoFile.isAcceptableOrUnknown(
          data['mount_photo_file']!,
          _mountPhotoFileMeta,
        ),
      );
    }
    if (data.containsKey('positions_order')) {
      context.handle(
        _positionsOrderMeta,
        positionsOrder.isAcceptableOrUnknown(
          data['positions_order']!,
          _positionsOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionsOrderMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    }
    if (data.containsKey('current_index')) {
      context.handle(
        _currentIndexMeta,
        currentIndex.isAcceptableOrUnknown(
          data['current_index']!,
          _currentIndexMeta,
        ),
      );
    }
    if (data.containsKey('linked_session_id')) {
      context.handle(
        _linkedSessionIdMeta,
        linkedSessionId.isAcceptableOrUnknown(
          data['linked_session_id']!,
          _linkedSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('rest_grace_s')) {
      context.handle(
        _restGraceSMeta,
        restGraceS.isAcceptableOrUnknown(
          data['rest_grace_s']!,
          _restGraceSMeta,
        ),
      );
    }
    if (data.containsKey('rest_expire_s')) {
      context.handle(
        _restExpireSMeta,
        restExpireS.isAcceptableOrUnknown(
          data['rest_expire_s']!,
          _restExpireSMeta,
        ),
      );
    }
    if (data.containsKey('pos_grace_s')) {
      context.handle(
        _posGraceSMeta,
        posGraceS.isAcceptableOrUnknown(data['pos_grace_s']!, _posGraceSMeta),
      );
    }
    if (data.containsKey('pos_expire_s')) {
      context.handle(
        _posExpireSMeta,
        posExpireS.isAcceptableOrUnknown(
          data['pos_expire_s']!,
          _posExpireSMeta,
        ),
      );
    }
    if (data.containsKey('rest_delay_s')) {
      context.handle(
        _restDelaySMeta,
        restDelayS.isAcceptableOrUnknown(
          data['rest_delay_s']!,
          _restDelaySMeta,
        ),
      );
    }
    if (data.containsKey('rest_status')) {
      context.handle(
        _restStatusMeta,
        restStatus.isAcceptableOrUnknown(data['rest_status']!, _restStatusMeta),
      );
    }
    if (data.containsKey('invalid')) {
      context.handle(
        _invalidMeta,
        invalid.isAcceptableOrUnknown(data['invalid']!, _invalidMeta),
      );
    }
    if (data.containsKey('invalid_reason')) {
      context.handle(
        _invalidReasonMeta,
        invalidReason.isAcceptableOrUnknown(
          data['invalid_reason']!,
          _invalidReasonMeta,
        ),
      );
    }
    if (data.containsKey('watch_id')) {
      context.handle(
        _watchIdMeta,
        watchId.isAcceptableOrUnknown(data['watch_id']!, _watchIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('diagnosis')) {
      context.handle(
        _diagnosisMeta,
        diagnosis.isAcceptableOrUnknown(data['diagnosis']!, _diagnosisMeta),
      );
    }
    if (data.containsKey('place_shown_at')) {
      context.handle(
        _placeShownAtMeta,
        placeShownAt.isAcceptableOrUnknown(
          data['place_shown_at']!,
          _placeShownAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      watchName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_name'],
      )!,
      beatRateBph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}beat_rate_bph'],
      ),
      liftAngleDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lift_angle_deg'],
      ),
      temperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature_c'],
      ),
      demagnetized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demagnetized'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      periodS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_s'],
      )!,
      settleS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}settle_s'],
      )!,
      fullUpdatesN: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}full_updates_n'],
      )!,
      windAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}wind_at'],
      ),
      restMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_min'],
      )!,
      mountPhotoFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mount_photo_file'],
      ),
      positionsOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}positions_order'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      currentIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_index'],
      )!,
      linkedSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_session_id'],
      ),
      restGraceS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_grace_s'],
      )!,
      restExpireS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_expire_s'],
      )!,
      posGraceS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pos_grace_s'],
      )!,
      posExpireS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pos_expire_s'],
      )!,
      restDelayS: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rest_delay_s'],
      ),
      restStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rest_status'],
      )!,
      invalid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}invalid'],
      )!,
      invalidReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invalid_reason'],
      )!,
      watchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watch_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      diagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnosis'],
      )!,
      placeShownAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}place_shown_at'],
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int id;
  final String watchName;
  final int? beatRateBph;
  final double? liftAngleDeg;
  final double? temperatureC;
  final bool demagnetized;
  final String notes;
  final int periodS;
  final int settleS;
  final int fullUpdatesN;
  final DateTime? windAt;
  final int restMin;
  final String? mountPhotoFile;

  /// JSON list of the positions of this session, in order (code, and name for
  /// custom ones).
  final String positionsOrder;
  final String appVersion;
  final DateTime createdAt;
  final String stage;
  final int currentIndex;
  final int? linkedSessionId;
  final int restGraceS;
  final int restExpireS;
  final int posGraceS;
  final int posExpireS;

  /// How long after the end of the rest the first position was shown, and
  /// the verdict (`ok`, `late`, `expired`).
  final double? restDelayS;
  final String restStatus;

  /// Set when the session started too late. Never deleted automatically.
  final bool invalid;
  final String invalidReason;

  /// The watch of the library this session belongs to.
  final int? watchId;

  /// `initial`, or `recheck` for the reading after 24 h: a hidden session
  /// linked (`linkedSessionId`) to the initial one, with the same wind time.
  final String kind;

  /// The person's reading of the results (diagnosis), written afterwards.
  final String diagnosis;

  /// When the current position was shown (start of the placement delay).
  final DateTime? placeShownAt;
  const Session({
    required this.id,
    required this.watchName,
    this.beatRateBph,
    this.liftAngleDeg,
    this.temperatureC,
    required this.demagnetized,
    required this.notes,
    required this.periodS,
    required this.settleS,
    required this.fullUpdatesN,
    this.windAt,
    required this.restMin,
    this.mountPhotoFile,
    required this.positionsOrder,
    required this.appVersion,
    required this.createdAt,
    required this.stage,
    required this.currentIndex,
    this.linkedSessionId,
    required this.restGraceS,
    required this.restExpireS,
    required this.posGraceS,
    required this.posExpireS,
    this.restDelayS,
    required this.restStatus,
    required this.invalid,
    required this.invalidReason,
    this.watchId,
    required this.kind,
    required this.diagnosis,
    this.placeShownAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['watch_name'] = Variable<String>(watchName);
    if (!nullToAbsent || beatRateBph != null) {
      map['beat_rate_bph'] = Variable<int>(beatRateBph);
    }
    if (!nullToAbsent || liftAngleDeg != null) {
      map['lift_angle_deg'] = Variable<double>(liftAngleDeg);
    }
    if (!nullToAbsent || temperatureC != null) {
      map['temperature_c'] = Variable<double>(temperatureC);
    }
    map['demagnetized'] = Variable<bool>(demagnetized);
    map['notes'] = Variable<String>(notes);
    map['period_s'] = Variable<int>(periodS);
    map['settle_s'] = Variable<int>(settleS);
    map['full_updates_n'] = Variable<int>(fullUpdatesN);
    if (!nullToAbsent || windAt != null) {
      map['wind_at'] = Variable<DateTime>(windAt);
    }
    map['rest_min'] = Variable<int>(restMin);
    if (!nullToAbsent || mountPhotoFile != null) {
      map['mount_photo_file'] = Variable<String>(mountPhotoFile);
    }
    map['positions_order'] = Variable<String>(positionsOrder);
    map['app_version'] = Variable<String>(appVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['stage'] = Variable<String>(stage);
    map['current_index'] = Variable<int>(currentIndex);
    if (!nullToAbsent || linkedSessionId != null) {
      map['linked_session_id'] = Variable<int>(linkedSessionId);
    }
    map['rest_grace_s'] = Variable<int>(restGraceS);
    map['rest_expire_s'] = Variable<int>(restExpireS);
    map['pos_grace_s'] = Variable<int>(posGraceS);
    map['pos_expire_s'] = Variable<int>(posExpireS);
    if (!nullToAbsent || restDelayS != null) {
      map['rest_delay_s'] = Variable<double>(restDelayS);
    }
    map['rest_status'] = Variable<String>(restStatus);
    map['invalid'] = Variable<bool>(invalid);
    map['invalid_reason'] = Variable<String>(invalidReason);
    if (!nullToAbsent || watchId != null) {
      map['watch_id'] = Variable<int>(watchId);
    }
    map['kind'] = Variable<String>(kind);
    map['diagnosis'] = Variable<String>(diagnosis);
    if (!nullToAbsent || placeShownAt != null) {
      map['place_shown_at'] = Variable<DateTime>(placeShownAt);
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      watchName: Value(watchName),
      beatRateBph: beatRateBph == null && nullToAbsent
          ? const Value.absent()
          : Value(beatRateBph),
      liftAngleDeg: liftAngleDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(liftAngleDeg),
      temperatureC: temperatureC == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatureC),
      demagnetized: Value(demagnetized),
      notes: Value(notes),
      periodS: Value(periodS),
      settleS: Value(settleS),
      fullUpdatesN: Value(fullUpdatesN),
      windAt: windAt == null && nullToAbsent
          ? const Value.absent()
          : Value(windAt),
      restMin: Value(restMin),
      mountPhotoFile: mountPhotoFile == null && nullToAbsent
          ? const Value.absent()
          : Value(mountPhotoFile),
      positionsOrder: Value(positionsOrder),
      appVersion: Value(appVersion),
      createdAt: Value(createdAt),
      stage: Value(stage),
      currentIndex: Value(currentIndex),
      linkedSessionId: linkedSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedSessionId),
      restGraceS: Value(restGraceS),
      restExpireS: Value(restExpireS),
      posGraceS: Value(posGraceS),
      posExpireS: Value(posExpireS),
      restDelayS: restDelayS == null && nullToAbsent
          ? const Value.absent()
          : Value(restDelayS),
      restStatus: Value(restStatus),
      invalid: Value(invalid),
      invalidReason: Value(invalidReason),
      watchId: watchId == null && nullToAbsent
          ? const Value.absent()
          : Value(watchId),
      kind: Value(kind),
      diagnosis: Value(diagnosis),
      placeShownAt: placeShownAt == null && nullToAbsent
          ? const Value.absent()
          : Value(placeShownAt),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<int>(json['id']),
      watchName: serializer.fromJson<String>(json['watchName']),
      beatRateBph: serializer.fromJson<int?>(json['beatRateBph']),
      liftAngleDeg: serializer.fromJson<double?>(json['liftAngleDeg']),
      temperatureC: serializer.fromJson<double?>(json['temperatureC']),
      demagnetized: serializer.fromJson<bool>(json['demagnetized']),
      notes: serializer.fromJson<String>(json['notes']),
      periodS: serializer.fromJson<int>(json['periodS']),
      settleS: serializer.fromJson<int>(json['settleS']),
      fullUpdatesN: serializer.fromJson<int>(json['fullUpdatesN']),
      windAt: serializer.fromJson<DateTime?>(json['windAt']),
      restMin: serializer.fromJson<int>(json['restMin']),
      mountPhotoFile: serializer.fromJson<String?>(json['mountPhotoFile']),
      positionsOrder: serializer.fromJson<String>(json['positionsOrder']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      stage: serializer.fromJson<String>(json['stage']),
      currentIndex: serializer.fromJson<int>(json['currentIndex']),
      linkedSessionId: serializer.fromJson<int?>(json['linkedSessionId']),
      restGraceS: serializer.fromJson<int>(json['restGraceS']),
      restExpireS: serializer.fromJson<int>(json['restExpireS']),
      posGraceS: serializer.fromJson<int>(json['posGraceS']),
      posExpireS: serializer.fromJson<int>(json['posExpireS']),
      restDelayS: serializer.fromJson<double?>(json['restDelayS']),
      restStatus: serializer.fromJson<String>(json['restStatus']),
      invalid: serializer.fromJson<bool>(json['invalid']),
      invalidReason: serializer.fromJson<String>(json['invalidReason']),
      watchId: serializer.fromJson<int?>(json['watchId']),
      kind: serializer.fromJson<String>(json['kind']),
      diagnosis: serializer.fromJson<String>(json['diagnosis']),
      placeShownAt: serializer.fromJson<DateTime?>(json['placeShownAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'watchName': serializer.toJson<String>(watchName),
      'beatRateBph': serializer.toJson<int?>(beatRateBph),
      'liftAngleDeg': serializer.toJson<double?>(liftAngleDeg),
      'temperatureC': serializer.toJson<double?>(temperatureC),
      'demagnetized': serializer.toJson<bool>(demagnetized),
      'notes': serializer.toJson<String>(notes),
      'periodS': serializer.toJson<int>(periodS),
      'settleS': serializer.toJson<int>(settleS),
      'fullUpdatesN': serializer.toJson<int>(fullUpdatesN),
      'windAt': serializer.toJson<DateTime?>(windAt),
      'restMin': serializer.toJson<int>(restMin),
      'mountPhotoFile': serializer.toJson<String?>(mountPhotoFile),
      'positionsOrder': serializer.toJson<String>(positionsOrder),
      'appVersion': serializer.toJson<String>(appVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'stage': serializer.toJson<String>(stage),
      'currentIndex': serializer.toJson<int>(currentIndex),
      'linkedSessionId': serializer.toJson<int?>(linkedSessionId),
      'restGraceS': serializer.toJson<int>(restGraceS),
      'restExpireS': serializer.toJson<int>(restExpireS),
      'posGraceS': serializer.toJson<int>(posGraceS),
      'posExpireS': serializer.toJson<int>(posExpireS),
      'restDelayS': serializer.toJson<double?>(restDelayS),
      'restStatus': serializer.toJson<String>(restStatus),
      'invalid': serializer.toJson<bool>(invalid),
      'invalidReason': serializer.toJson<String>(invalidReason),
      'watchId': serializer.toJson<int?>(watchId),
      'kind': serializer.toJson<String>(kind),
      'diagnosis': serializer.toJson<String>(diagnosis),
      'placeShownAt': serializer.toJson<DateTime?>(placeShownAt),
    };
  }

  Session copyWith({
    int? id,
    String? watchName,
    Value<int?> beatRateBph = const Value.absent(),
    Value<double?> liftAngleDeg = const Value.absent(),
    Value<double?> temperatureC = const Value.absent(),
    bool? demagnetized,
    String? notes,
    int? periodS,
    int? settleS,
    int? fullUpdatesN,
    Value<DateTime?> windAt = const Value.absent(),
    int? restMin,
    Value<String?> mountPhotoFile = const Value.absent(),
    String? positionsOrder,
    String? appVersion,
    DateTime? createdAt,
    String? stage,
    int? currentIndex,
    Value<int?> linkedSessionId = const Value.absent(),
    int? restGraceS,
    int? restExpireS,
    int? posGraceS,
    int? posExpireS,
    Value<double?> restDelayS = const Value.absent(),
    String? restStatus,
    bool? invalid,
    String? invalidReason,
    Value<int?> watchId = const Value.absent(),
    String? kind,
    String? diagnosis,
    Value<DateTime?> placeShownAt = const Value.absent(),
  }) => Session(
    id: id ?? this.id,
    watchName: watchName ?? this.watchName,
    beatRateBph: beatRateBph.present ? beatRateBph.value : this.beatRateBph,
    liftAngleDeg: liftAngleDeg.present ? liftAngleDeg.value : this.liftAngleDeg,
    temperatureC: temperatureC.present ? temperatureC.value : this.temperatureC,
    demagnetized: demagnetized ?? this.demagnetized,
    notes: notes ?? this.notes,
    periodS: periodS ?? this.periodS,
    settleS: settleS ?? this.settleS,
    fullUpdatesN: fullUpdatesN ?? this.fullUpdatesN,
    windAt: windAt.present ? windAt.value : this.windAt,
    restMin: restMin ?? this.restMin,
    mountPhotoFile: mountPhotoFile.present
        ? mountPhotoFile.value
        : this.mountPhotoFile,
    positionsOrder: positionsOrder ?? this.positionsOrder,
    appVersion: appVersion ?? this.appVersion,
    createdAt: createdAt ?? this.createdAt,
    stage: stage ?? this.stage,
    currentIndex: currentIndex ?? this.currentIndex,
    linkedSessionId: linkedSessionId.present
        ? linkedSessionId.value
        : this.linkedSessionId,
    restGraceS: restGraceS ?? this.restGraceS,
    restExpireS: restExpireS ?? this.restExpireS,
    posGraceS: posGraceS ?? this.posGraceS,
    posExpireS: posExpireS ?? this.posExpireS,
    restDelayS: restDelayS.present ? restDelayS.value : this.restDelayS,
    restStatus: restStatus ?? this.restStatus,
    invalid: invalid ?? this.invalid,
    invalidReason: invalidReason ?? this.invalidReason,
    watchId: watchId.present ? watchId.value : this.watchId,
    kind: kind ?? this.kind,
    diagnosis: diagnosis ?? this.diagnosis,
    placeShownAt: placeShownAt.present ? placeShownAt.value : this.placeShownAt,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      watchName: data.watchName.present ? data.watchName.value : this.watchName,
      beatRateBph: data.beatRateBph.present
          ? data.beatRateBph.value
          : this.beatRateBph,
      liftAngleDeg: data.liftAngleDeg.present
          ? data.liftAngleDeg.value
          : this.liftAngleDeg,
      temperatureC: data.temperatureC.present
          ? data.temperatureC.value
          : this.temperatureC,
      demagnetized: data.demagnetized.present
          ? data.demagnetized.value
          : this.demagnetized,
      notes: data.notes.present ? data.notes.value : this.notes,
      periodS: data.periodS.present ? data.periodS.value : this.periodS,
      settleS: data.settleS.present ? data.settleS.value : this.settleS,
      fullUpdatesN: data.fullUpdatesN.present
          ? data.fullUpdatesN.value
          : this.fullUpdatesN,
      windAt: data.windAt.present ? data.windAt.value : this.windAt,
      restMin: data.restMin.present ? data.restMin.value : this.restMin,
      mountPhotoFile: data.mountPhotoFile.present
          ? data.mountPhotoFile.value
          : this.mountPhotoFile,
      positionsOrder: data.positionsOrder.present
          ? data.positionsOrder.value
          : this.positionsOrder,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      stage: data.stage.present ? data.stage.value : this.stage,
      currentIndex: data.currentIndex.present
          ? data.currentIndex.value
          : this.currentIndex,
      linkedSessionId: data.linkedSessionId.present
          ? data.linkedSessionId.value
          : this.linkedSessionId,
      restGraceS: data.restGraceS.present
          ? data.restGraceS.value
          : this.restGraceS,
      restExpireS: data.restExpireS.present
          ? data.restExpireS.value
          : this.restExpireS,
      posGraceS: data.posGraceS.present ? data.posGraceS.value : this.posGraceS,
      posExpireS: data.posExpireS.present
          ? data.posExpireS.value
          : this.posExpireS,
      restDelayS: data.restDelayS.present
          ? data.restDelayS.value
          : this.restDelayS,
      restStatus: data.restStatus.present
          ? data.restStatus.value
          : this.restStatus,
      invalid: data.invalid.present ? data.invalid.value : this.invalid,
      invalidReason: data.invalidReason.present
          ? data.invalidReason.value
          : this.invalidReason,
      watchId: data.watchId.present ? data.watchId.value : this.watchId,
      kind: data.kind.present ? data.kind.value : this.kind,
      diagnosis: data.diagnosis.present ? data.diagnosis.value : this.diagnosis,
      placeShownAt: data.placeShownAt.present
          ? data.placeShownAt.value
          : this.placeShownAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('watchName: $watchName, ')
          ..write('beatRateBph: $beatRateBph, ')
          ..write('liftAngleDeg: $liftAngleDeg, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('demagnetized: $demagnetized, ')
          ..write('notes: $notes, ')
          ..write('periodS: $periodS, ')
          ..write('settleS: $settleS, ')
          ..write('fullUpdatesN: $fullUpdatesN, ')
          ..write('windAt: $windAt, ')
          ..write('restMin: $restMin, ')
          ..write('mountPhotoFile: $mountPhotoFile, ')
          ..write('positionsOrder: $positionsOrder, ')
          ..write('appVersion: $appVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('stage: $stage, ')
          ..write('currentIndex: $currentIndex, ')
          ..write('linkedSessionId: $linkedSessionId, ')
          ..write('restGraceS: $restGraceS, ')
          ..write('restExpireS: $restExpireS, ')
          ..write('posGraceS: $posGraceS, ')
          ..write('posExpireS: $posExpireS, ')
          ..write('restDelayS: $restDelayS, ')
          ..write('restStatus: $restStatus, ')
          ..write('invalid: $invalid, ')
          ..write('invalidReason: $invalidReason, ')
          ..write('watchId: $watchId, ')
          ..write('kind: $kind, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('placeShownAt: $placeShownAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    watchName,
    beatRateBph,
    liftAngleDeg,
    temperatureC,
    demagnetized,
    notes,
    periodS,
    settleS,
    fullUpdatesN,
    windAt,
    restMin,
    mountPhotoFile,
    positionsOrder,
    appVersion,
    createdAt,
    stage,
    currentIndex,
    linkedSessionId,
    restGraceS,
    restExpireS,
    posGraceS,
    posExpireS,
    restDelayS,
    restStatus,
    invalid,
    invalidReason,
    watchId,
    kind,
    diagnosis,
    placeShownAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.watchName == this.watchName &&
          other.beatRateBph == this.beatRateBph &&
          other.liftAngleDeg == this.liftAngleDeg &&
          other.temperatureC == this.temperatureC &&
          other.demagnetized == this.demagnetized &&
          other.notes == this.notes &&
          other.periodS == this.periodS &&
          other.settleS == this.settleS &&
          other.fullUpdatesN == this.fullUpdatesN &&
          other.windAt == this.windAt &&
          other.restMin == this.restMin &&
          other.mountPhotoFile == this.mountPhotoFile &&
          other.positionsOrder == this.positionsOrder &&
          other.appVersion == this.appVersion &&
          other.createdAt == this.createdAt &&
          other.stage == this.stage &&
          other.currentIndex == this.currentIndex &&
          other.linkedSessionId == this.linkedSessionId &&
          other.restGraceS == this.restGraceS &&
          other.restExpireS == this.restExpireS &&
          other.posGraceS == this.posGraceS &&
          other.posExpireS == this.posExpireS &&
          other.restDelayS == this.restDelayS &&
          other.restStatus == this.restStatus &&
          other.invalid == this.invalid &&
          other.invalidReason == this.invalidReason &&
          other.watchId == this.watchId &&
          other.kind == this.kind &&
          other.diagnosis == this.diagnosis &&
          other.placeShownAt == this.placeShownAt);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<String> watchName;
  final Value<int?> beatRateBph;
  final Value<double?> liftAngleDeg;
  final Value<double?> temperatureC;
  final Value<bool> demagnetized;
  final Value<String> notes;
  final Value<int> periodS;
  final Value<int> settleS;
  final Value<int> fullUpdatesN;
  final Value<DateTime?> windAt;
  final Value<int> restMin;
  final Value<String?> mountPhotoFile;
  final Value<String> positionsOrder;
  final Value<String> appVersion;
  final Value<DateTime> createdAt;
  final Value<String> stage;
  final Value<int> currentIndex;
  final Value<int?> linkedSessionId;
  final Value<int> restGraceS;
  final Value<int> restExpireS;
  final Value<int> posGraceS;
  final Value<int> posExpireS;
  final Value<double?> restDelayS;
  final Value<String> restStatus;
  final Value<bool> invalid;
  final Value<String> invalidReason;
  final Value<int?> watchId;
  final Value<String> kind;
  final Value<String> diagnosis;
  final Value<DateTime?> placeShownAt;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.watchName = const Value.absent(),
    this.beatRateBph = const Value.absent(),
    this.liftAngleDeg = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.demagnetized = const Value.absent(),
    this.notes = const Value.absent(),
    this.periodS = const Value.absent(),
    this.settleS = const Value.absent(),
    this.fullUpdatesN = const Value.absent(),
    this.windAt = const Value.absent(),
    this.restMin = const Value.absent(),
    this.mountPhotoFile = const Value.absent(),
    this.positionsOrder = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.stage = const Value.absent(),
    this.currentIndex = const Value.absent(),
    this.linkedSessionId = const Value.absent(),
    this.restGraceS = const Value.absent(),
    this.restExpireS = const Value.absent(),
    this.posGraceS = const Value.absent(),
    this.posExpireS = const Value.absent(),
    this.restDelayS = const Value.absent(),
    this.restStatus = const Value.absent(),
    this.invalid = const Value.absent(),
    this.invalidReason = const Value.absent(),
    this.watchId = const Value.absent(),
    this.kind = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.placeShownAt = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    this.watchName = const Value.absent(),
    this.beatRateBph = const Value.absent(),
    this.liftAngleDeg = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.demagnetized = const Value.absent(),
    this.notes = const Value.absent(),
    required int periodS,
    required int settleS,
    required int fullUpdatesN,
    this.windAt = const Value.absent(),
    required int restMin,
    this.mountPhotoFile = const Value.absent(),
    required String positionsOrder,
    required String appVersion,
    required DateTime createdAt,
    this.stage = const Value.absent(),
    this.currentIndex = const Value.absent(),
    this.linkedSessionId = const Value.absent(),
    this.restGraceS = const Value.absent(),
    this.restExpireS = const Value.absent(),
    this.posGraceS = const Value.absent(),
    this.posExpireS = const Value.absent(),
    this.restDelayS = const Value.absent(),
    this.restStatus = const Value.absent(),
    this.invalid = const Value.absent(),
    this.invalidReason = const Value.absent(),
    this.watchId = const Value.absent(),
    this.kind = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.placeShownAt = const Value.absent(),
  }) : periodS = Value(periodS),
       settleS = Value(settleS),
       fullUpdatesN = Value(fullUpdatesN),
       restMin = Value(restMin),
       positionsOrder = Value(positionsOrder),
       appVersion = Value(appVersion),
       createdAt = Value(createdAt);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<String>? watchName,
    Expression<int>? beatRateBph,
    Expression<double>? liftAngleDeg,
    Expression<double>? temperatureC,
    Expression<bool>? demagnetized,
    Expression<String>? notes,
    Expression<int>? periodS,
    Expression<int>? settleS,
    Expression<int>? fullUpdatesN,
    Expression<DateTime>? windAt,
    Expression<int>? restMin,
    Expression<String>? mountPhotoFile,
    Expression<String>? positionsOrder,
    Expression<String>? appVersion,
    Expression<DateTime>? createdAt,
    Expression<String>? stage,
    Expression<int>? currentIndex,
    Expression<int>? linkedSessionId,
    Expression<int>? restGraceS,
    Expression<int>? restExpireS,
    Expression<int>? posGraceS,
    Expression<int>? posExpireS,
    Expression<double>? restDelayS,
    Expression<String>? restStatus,
    Expression<bool>? invalid,
    Expression<String>? invalidReason,
    Expression<int>? watchId,
    Expression<String>? kind,
    Expression<String>? diagnosis,
    Expression<DateTime>? placeShownAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (watchName != null) 'watch_name': watchName,
      if (beatRateBph != null) 'beat_rate_bph': beatRateBph,
      if (liftAngleDeg != null) 'lift_angle_deg': liftAngleDeg,
      if (temperatureC != null) 'temperature_c': temperatureC,
      if (demagnetized != null) 'demagnetized': demagnetized,
      if (notes != null) 'notes': notes,
      if (periodS != null) 'period_s': periodS,
      if (settleS != null) 'settle_s': settleS,
      if (fullUpdatesN != null) 'full_updates_n': fullUpdatesN,
      if (windAt != null) 'wind_at': windAt,
      if (restMin != null) 'rest_min': restMin,
      if (mountPhotoFile != null) 'mount_photo_file': mountPhotoFile,
      if (positionsOrder != null) 'positions_order': positionsOrder,
      if (appVersion != null) 'app_version': appVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (stage != null) 'stage': stage,
      if (currentIndex != null) 'current_index': currentIndex,
      if (linkedSessionId != null) 'linked_session_id': linkedSessionId,
      if (restGraceS != null) 'rest_grace_s': restGraceS,
      if (restExpireS != null) 'rest_expire_s': restExpireS,
      if (posGraceS != null) 'pos_grace_s': posGraceS,
      if (posExpireS != null) 'pos_expire_s': posExpireS,
      if (restDelayS != null) 'rest_delay_s': restDelayS,
      if (restStatus != null) 'rest_status': restStatus,
      if (invalid != null) 'invalid': invalid,
      if (invalidReason != null) 'invalid_reason': invalidReason,
      if (watchId != null) 'watch_id': watchId,
      if (kind != null) 'kind': kind,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (placeShownAt != null) 'place_shown_at': placeShownAt,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? watchName,
    Value<int?>? beatRateBph,
    Value<double?>? liftAngleDeg,
    Value<double?>? temperatureC,
    Value<bool>? demagnetized,
    Value<String>? notes,
    Value<int>? periodS,
    Value<int>? settleS,
    Value<int>? fullUpdatesN,
    Value<DateTime?>? windAt,
    Value<int>? restMin,
    Value<String?>? mountPhotoFile,
    Value<String>? positionsOrder,
    Value<String>? appVersion,
    Value<DateTime>? createdAt,
    Value<String>? stage,
    Value<int>? currentIndex,
    Value<int?>? linkedSessionId,
    Value<int>? restGraceS,
    Value<int>? restExpireS,
    Value<int>? posGraceS,
    Value<int>? posExpireS,
    Value<double?>? restDelayS,
    Value<String>? restStatus,
    Value<bool>? invalid,
    Value<String>? invalidReason,
    Value<int?>? watchId,
    Value<String>? kind,
    Value<String>? diagnosis,
    Value<DateTime?>? placeShownAt,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      watchName: watchName ?? this.watchName,
      beatRateBph: beatRateBph ?? this.beatRateBph,
      liftAngleDeg: liftAngleDeg ?? this.liftAngleDeg,
      temperatureC: temperatureC ?? this.temperatureC,
      demagnetized: demagnetized ?? this.demagnetized,
      notes: notes ?? this.notes,
      periodS: periodS ?? this.periodS,
      settleS: settleS ?? this.settleS,
      fullUpdatesN: fullUpdatesN ?? this.fullUpdatesN,
      windAt: windAt ?? this.windAt,
      restMin: restMin ?? this.restMin,
      mountPhotoFile: mountPhotoFile ?? this.mountPhotoFile,
      positionsOrder: positionsOrder ?? this.positionsOrder,
      appVersion: appVersion ?? this.appVersion,
      createdAt: createdAt ?? this.createdAt,
      stage: stage ?? this.stage,
      currentIndex: currentIndex ?? this.currentIndex,
      linkedSessionId: linkedSessionId ?? this.linkedSessionId,
      restGraceS: restGraceS ?? this.restGraceS,
      restExpireS: restExpireS ?? this.restExpireS,
      posGraceS: posGraceS ?? this.posGraceS,
      posExpireS: posExpireS ?? this.posExpireS,
      restDelayS: restDelayS ?? this.restDelayS,
      restStatus: restStatus ?? this.restStatus,
      invalid: invalid ?? this.invalid,
      invalidReason: invalidReason ?? this.invalidReason,
      watchId: watchId ?? this.watchId,
      kind: kind ?? this.kind,
      diagnosis: diagnosis ?? this.diagnosis,
      placeShownAt: placeShownAt ?? this.placeShownAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (watchName.present) {
      map['watch_name'] = Variable<String>(watchName.value);
    }
    if (beatRateBph.present) {
      map['beat_rate_bph'] = Variable<int>(beatRateBph.value);
    }
    if (liftAngleDeg.present) {
      map['lift_angle_deg'] = Variable<double>(liftAngleDeg.value);
    }
    if (temperatureC.present) {
      map['temperature_c'] = Variable<double>(temperatureC.value);
    }
    if (demagnetized.present) {
      map['demagnetized'] = Variable<bool>(demagnetized.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (periodS.present) {
      map['period_s'] = Variable<int>(periodS.value);
    }
    if (settleS.present) {
      map['settle_s'] = Variable<int>(settleS.value);
    }
    if (fullUpdatesN.present) {
      map['full_updates_n'] = Variable<int>(fullUpdatesN.value);
    }
    if (windAt.present) {
      map['wind_at'] = Variable<DateTime>(windAt.value);
    }
    if (restMin.present) {
      map['rest_min'] = Variable<int>(restMin.value);
    }
    if (mountPhotoFile.present) {
      map['mount_photo_file'] = Variable<String>(mountPhotoFile.value);
    }
    if (positionsOrder.present) {
      map['positions_order'] = Variable<String>(positionsOrder.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (currentIndex.present) {
      map['current_index'] = Variable<int>(currentIndex.value);
    }
    if (linkedSessionId.present) {
      map['linked_session_id'] = Variable<int>(linkedSessionId.value);
    }
    if (restGraceS.present) {
      map['rest_grace_s'] = Variable<int>(restGraceS.value);
    }
    if (restExpireS.present) {
      map['rest_expire_s'] = Variable<int>(restExpireS.value);
    }
    if (posGraceS.present) {
      map['pos_grace_s'] = Variable<int>(posGraceS.value);
    }
    if (posExpireS.present) {
      map['pos_expire_s'] = Variable<int>(posExpireS.value);
    }
    if (restDelayS.present) {
      map['rest_delay_s'] = Variable<double>(restDelayS.value);
    }
    if (restStatus.present) {
      map['rest_status'] = Variable<String>(restStatus.value);
    }
    if (invalid.present) {
      map['invalid'] = Variable<bool>(invalid.value);
    }
    if (invalidReason.present) {
      map['invalid_reason'] = Variable<String>(invalidReason.value);
    }
    if (watchId.present) {
      map['watch_id'] = Variable<int>(watchId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (diagnosis.present) {
      map['diagnosis'] = Variable<String>(diagnosis.value);
    }
    if (placeShownAt.present) {
      map['place_shown_at'] = Variable<DateTime>(placeShownAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('watchName: $watchName, ')
          ..write('beatRateBph: $beatRateBph, ')
          ..write('liftAngleDeg: $liftAngleDeg, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('demagnetized: $demagnetized, ')
          ..write('notes: $notes, ')
          ..write('periodS: $periodS, ')
          ..write('settleS: $settleS, ')
          ..write('fullUpdatesN: $fullUpdatesN, ')
          ..write('windAt: $windAt, ')
          ..write('restMin: $restMin, ')
          ..write('mountPhotoFile: $mountPhotoFile, ')
          ..write('positionsOrder: $positionsOrder, ')
          ..write('appVersion: $appVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('stage: $stage, ')
          ..write('currentIndex: $currentIndex, ')
          ..write('linkedSessionId: $linkedSessionId, ')
          ..write('restGraceS: $restGraceS, ')
          ..write('restExpireS: $restExpireS, ')
          ..write('posGraceS: $posGraceS, ')
          ..write('posExpireS: $posExpireS, ')
          ..write('restDelayS: $restDelayS, ')
          ..write('restStatus: $restStatus, ')
          ..write('invalid: $invalid, ')
          ..write('invalidReason: $invalidReason, ')
          ..write('watchId: $watchId, ')
          ..write('kind: $kind, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('placeShownAt: $placeShownAt')
          ..write(')'))
        .toString();
  }
}

class $PositionRecordsTable extends PositionRecords
    with TableInfo<$PositionRecordsTable, PositionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionRecordsTable(this.attachedDatabase, [this._alias]);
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
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionIndexMeta = const VerificationMeta(
    'positionIndex',
  );
  @override
  late final GeneratedColumn<int> positionIndex = GeneratedColumn<int>(
    'position_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionCodeMeta = const VerificationMeta(
    'positionCode',
  );
  @override
  late final GeneratedColumn<String> positionCode = GeneratedColumn<String>(
    'position_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedAtMeta = const VerificationMeta(
    'placedAt',
  );
  @override
  late final GeneratedColumn<DateTime> placedAt = GeneratedColumn<DateTime>(
    'placed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _settleEndAtMeta = const VerificationMeta(
    'settleEndAt',
  );
  @override
  late final GeneratedColumn<DateTime> settleEndAt = GeneratedColumn<DateTime>(
    'settle_end_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resetAtMeta = const VerificationMeta(
    'resetAt',
  );
  @override
  late final GeneratedColumn<DateTime> resetAt = GeneratedColumn<DateTime>(
    'reset_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoAtMeta = const VerificationMeta(
    'photoAt',
  );
  @override
  late final GeneratedColumn<DateTime> photoAt = GeneratedColumn<DateTime>(
    'photo_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsSinceWindAtResetMeta =
      const VerificationMeta('secondsSinceWindAtReset');
  @override
  late final GeneratedColumn<double> secondsSinceWindAtReset =
      GeneratedColumn<double>(
        'seconds_since_wind_at_reset',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _secondsSinceResetAtPhotoMeta =
      const VerificationMeta('secondsSinceResetAtPhoto');
  @override
  late final GeneratedColumn<double> secondsSinceResetAtPhoto =
      GeneratedColumn<double>(
        'seconds_since_reset_at_photo',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nFullUpdatesBeforePhotoMeta =
      const VerificationMeta('nFullUpdatesBeforePhoto');
  @override
  late final GeneratedColumn<int> nFullUpdatesBeforePhoto =
      GeneratedColumn<int>(
        'n_full_updates_before_photo',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _photoInWindowMeta = const VerificationMeta(
    'photoInWindow',
  );
  @override
  late final GeneratedColumn<bool> photoInWindow = GeneratedColumn<bool>(
    'photo_in_window',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("photo_in_window" IN (0, 1))',
    ),
  );
  static const VerificationMeta _rateSdMeta = const VerificationMeta('rateSd');
  @override
  late final GeneratedColumn<double> rateSd = GeneratedColumn<double>(
    'rate_sd',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amplitudeDegMeta = const VerificationMeta(
    'amplitudeDeg',
  );
  @override
  late final GeneratedColumn<double> amplitudeDeg = GeneratedColumn<double>(
    'amplitude_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _beatErrorMsMeta = const VerificationMeta(
    'beatErrorMs',
  );
  @override
  late final GeneratedColumn<double> beatErrorMs = GeneratedColumn<double>(
    'beat_error_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoFileMeta = const VerificationMeta(
    'photoFile',
  );
  @override
  late final GeneratedColumn<String> photoFile = GeneratedColumn<String>(
    'photo_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalPhotoFileMeta = const VerificationMeta(
    'originalPhotoFile',
  );
  @override
  late final GeneratedColumn<String> originalPhotoFile =
      GeneratedColumn<String>(
        'original_photo_file',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _placeDelaySMeta = const VerificationMeta(
    'placeDelayS',
  );
  @override
  late final GeneratedColumn<double> placeDelayS = GeneratedColumn<double>(
    'place_delay_s',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _delayStatusMeta = const VerificationMeta(
    'delayStatus',
  );
  @override
  late final GeneratedColumn<String> delayStatus = GeneratedColumn<String>(
    'delay_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ok'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    positionIndex,
    positionCode,
    placedAt,
    settleEndAt,
    resetAt,
    photoAt,
    secondsSinceWindAtReset,
    secondsSinceResetAtPhoto,
    nFullUpdatesBeforePhoto,
    photoInWindow,
    rateSd,
    amplitudeDeg,
    beatErrorMs,
    photoFile,
    originalPhotoFile,
    note,
    placeDelayS,
    delayStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'position_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PositionRecord> instance, {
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
    if (data.containsKey('position_index')) {
      context.handle(
        _positionIndexMeta,
        positionIndex.isAcceptableOrUnknown(
          data['position_index']!,
          _positionIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionIndexMeta);
    }
    if (data.containsKey('position_code')) {
      context.handle(
        _positionCodeMeta,
        positionCode.isAcceptableOrUnknown(
          data['position_code']!,
          _positionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionCodeMeta);
    }
    if (data.containsKey('placed_at')) {
      context.handle(
        _placedAtMeta,
        placedAt.isAcceptableOrUnknown(data['placed_at']!, _placedAtMeta),
      );
    }
    if (data.containsKey('settle_end_at')) {
      context.handle(
        _settleEndAtMeta,
        settleEndAt.isAcceptableOrUnknown(
          data['settle_end_at']!,
          _settleEndAtMeta,
        ),
      );
    }
    if (data.containsKey('reset_at')) {
      context.handle(
        _resetAtMeta,
        resetAt.isAcceptableOrUnknown(data['reset_at']!, _resetAtMeta),
      );
    }
    if (data.containsKey('photo_at')) {
      context.handle(
        _photoAtMeta,
        photoAt.isAcceptableOrUnknown(data['photo_at']!, _photoAtMeta),
      );
    }
    if (data.containsKey('seconds_since_wind_at_reset')) {
      context.handle(
        _secondsSinceWindAtResetMeta,
        secondsSinceWindAtReset.isAcceptableOrUnknown(
          data['seconds_since_wind_at_reset']!,
          _secondsSinceWindAtResetMeta,
        ),
      );
    }
    if (data.containsKey('seconds_since_reset_at_photo')) {
      context.handle(
        _secondsSinceResetAtPhotoMeta,
        secondsSinceResetAtPhoto.isAcceptableOrUnknown(
          data['seconds_since_reset_at_photo']!,
          _secondsSinceResetAtPhotoMeta,
        ),
      );
    }
    if (data.containsKey('n_full_updates_before_photo')) {
      context.handle(
        _nFullUpdatesBeforePhotoMeta,
        nFullUpdatesBeforePhoto.isAcceptableOrUnknown(
          data['n_full_updates_before_photo']!,
          _nFullUpdatesBeforePhotoMeta,
        ),
      );
    }
    if (data.containsKey('photo_in_window')) {
      context.handle(
        _photoInWindowMeta,
        photoInWindow.isAcceptableOrUnknown(
          data['photo_in_window']!,
          _photoInWindowMeta,
        ),
      );
    }
    if (data.containsKey('rate_sd')) {
      context.handle(
        _rateSdMeta,
        rateSd.isAcceptableOrUnknown(data['rate_sd']!, _rateSdMeta),
      );
    }
    if (data.containsKey('amplitude_deg')) {
      context.handle(
        _amplitudeDegMeta,
        amplitudeDeg.isAcceptableOrUnknown(
          data['amplitude_deg']!,
          _amplitudeDegMeta,
        ),
      );
    }
    if (data.containsKey('beat_error_ms')) {
      context.handle(
        _beatErrorMsMeta,
        beatErrorMs.isAcceptableOrUnknown(
          data['beat_error_ms']!,
          _beatErrorMsMeta,
        ),
      );
    }
    if (data.containsKey('photo_file')) {
      context.handle(
        _photoFileMeta,
        photoFile.isAcceptableOrUnknown(data['photo_file']!, _photoFileMeta),
      );
    }
    if (data.containsKey('original_photo_file')) {
      context.handle(
        _originalPhotoFileMeta,
        originalPhotoFile.isAcceptableOrUnknown(
          data['original_photo_file']!,
          _originalPhotoFileMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('place_delay_s')) {
      context.handle(
        _placeDelaySMeta,
        placeDelayS.isAcceptableOrUnknown(
          data['place_delay_s']!,
          _placeDelaySMeta,
        ),
      );
    }
    if (data.containsKey('delay_status')) {
      context.handle(
        _delayStatusMeta,
        delayStatus.isAcceptableOrUnknown(
          data['delay_status']!,
          _delayStatusMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, positionIndex},
  ];
  @override
  PositionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PositionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      positionIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_index'],
      )!,
      positionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position_code'],
      )!,
      placedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}placed_at'],
      ),
      settleEndAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}settle_end_at'],
      ),
      resetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reset_at'],
      ),
      photoAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}photo_at'],
      ),
      secondsSinceWindAtReset: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}seconds_since_wind_at_reset'],
      ),
      secondsSinceResetAtPhoto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}seconds_since_reset_at_photo'],
      ),
      nFullUpdatesBeforePhoto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n_full_updates_before_photo'],
      ),
      photoInWindow: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}photo_in_window'],
      ),
      rateSd: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_sd'],
      ),
      amplitudeDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amplitude_deg'],
      ),
      beatErrorMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}beat_error_ms'],
      ),
      photoFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_file'],
      ),
      originalPhotoFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_photo_file'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      placeDelayS: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}place_delay_s'],
      ),
      delayStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delay_status'],
      )!,
    );
  }

  @override
  $PositionRecordsTable createAlias(String alias) {
    return $PositionRecordsTable(attachedDatabase, alias);
  }
}

class PositionRecord extends DataClass implements Insertable<PositionRecord> {
  final int id;
  final int sessionId;
  final int positionIndex;
  final String positionCode;
  final DateTime? placedAt;
  final DateTime? settleEndAt;
  final DateTime? resetAt;
  final DateTime? photoAt;
  final double? secondsSinceWindAtReset;
  final double? secondsSinceResetAtPhoto;
  final int? nFullUpdatesBeforePhoto;
  final bool? photoInWindow;
  final double? rateSd;
  final double? amplitudeDeg;
  final double? beatErrorMs;
  final String? photoFile;

  /// The unlabeled original, kept next to the labeled photo.
  final String? originalPhotoFile;
  final String note;

  /// Seconds from showing the position to "Placed", and the verdict.
  final double? placeDelayS;
  final String delayStatus;
  const PositionRecord({
    required this.id,
    required this.sessionId,
    required this.positionIndex,
    required this.positionCode,
    this.placedAt,
    this.settleEndAt,
    this.resetAt,
    this.photoAt,
    this.secondsSinceWindAtReset,
    this.secondsSinceResetAtPhoto,
    this.nFullUpdatesBeforePhoto,
    this.photoInWindow,
    this.rateSd,
    this.amplitudeDeg,
    this.beatErrorMs,
    this.photoFile,
    this.originalPhotoFile,
    required this.note,
    this.placeDelayS,
    required this.delayStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['position_index'] = Variable<int>(positionIndex);
    map['position_code'] = Variable<String>(positionCode);
    if (!nullToAbsent || placedAt != null) {
      map['placed_at'] = Variable<DateTime>(placedAt);
    }
    if (!nullToAbsent || settleEndAt != null) {
      map['settle_end_at'] = Variable<DateTime>(settleEndAt);
    }
    if (!nullToAbsent || resetAt != null) {
      map['reset_at'] = Variable<DateTime>(resetAt);
    }
    if (!nullToAbsent || photoAt != null) {
      map['photo_at'] = Variable<DateTime>(photoAt);
    }
    if (!nullToAbsent || secondsSinceWindAtReset != null) {
      map['seconds_since_wind_at_reset'] = Variable<double>(
        secondsSinceWindAtReset,
      );
    }
    if (!nullToAbsent || secondsSinceResetAtPhoto != null) {
      map['seconds_since_reset_at_photo'] = Variable<double>(
        secondsSinceResetAtPhoto,
      );
    }
    if (!nullToAbsent || nFullUpdatesBeforePhoto != null) {
      map['n_full_updates_before_photo'] = Variable<int>(
        nFullUpdatesBeforePhoto,
      );
    }
    if (!nullToAbsent || photoInWindow != null) {
      map['photo_in_window'] = Variable<bool>(photoInWindow);
    }
    if (!nullToAbsent || rateSd != null) {
      map['rate_sd'] = Variable<double>(rateSd);
    }
    if (!nullToAbsent || amplitudeDeg != null) {
      map['amplitude_deg'] = Variable<double>(amplitudeDeg);
    }
    if (!nullToAbsent || beatErrorMs != null) {
      map['beat_error_ms'] = Variable<double>(beatErrorMs);
    }
    if (!nullToAbsent || photoFile != null) {
      map['photo_file'] = Variable<String>(photoFile);
    }
    if (!nullToAbsent || originalPhotoFile != null) {
      map['original_photo_file'] = Variable<String>(originalPhotoFile);
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || placeDelayS != null) {
      map['place_delay_s'] = Variable<double>(placeDelayS);
    }
    map['delay_status'] = Variable<String>(delayStatus);
    return map;
  }

  PositionRecordsCompanion toCompanion(bool nullToAbsent) {
    return PositionRecordsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      positionIndex: Value(positionIndex),
      positionCode: Value(positionCode),
      placedAt: placedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(placedAt),
      settleEndAt: settleEndAt == null && nullToAbsent
          ? const Value.absent()
          : Value(settleEndAt),
      resetAt: resetAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resetAt),
      photoAt: photoAt == null && nullToAbsent
          ? const Value.absent()
          : Value(photoAt),
      secondsSinceWindAtReset: secondsSinceWindAtReset == null && nullToAbsent
          ? const Value.absent()
          : Value(secondsSinceWindAtReset),
      secondsSinceResetAtPhoto: secondsSinceResetAtPhoto == null && nullToAbsent
          ? const Value.absent()
          : Value(secondsSinceResetAtPhoto),
      nFullUpdatesBeforePhoto: nFullUpdatesBeforePhoto == null && nullToAbsent
          ? const Value.absent()
          : Value(nFullUpdatesBeforePhoto),
      photoInWindow: photoInWindow == null && nullToAbsent
          ? const Value.absent()
          : Value(photoInWindow),
      rateSd: rateSd == null && nullToAbsent
          ? const Value.absent()
          : Value(rateSd),
      amplitudeDeg: amplitudeDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(amplitudeDeg),
      beatErrorMs: beatErrorMs == null && nullToAbsent
          ? const Value.absent()
          : Value(beatErrorMs),
      photoFile: photoFile == null && nullToAbsent
          ? const Value.absent()
          : Value(photoFile),
      originalPhotoFile: originalPhotoFile == null && nullToAbsent
          ? const Value.absent()
          : Value(originalPhotoFile),
      note: Value(note),
      placeDelayS: placeDelayS == null && nullToAbsent
          ? const Value.absent()
          : Value(placeDelayS),
      delayStatus: Value(delayStatus),
    );
  }

  factory PositionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PositionRecord(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      positionIndex: serializer.fromJson<int>(json['positionIndex']),
      positionCode: serializer.fromJson<String>(json['positionCode']),
      placedAt: serializer.fromJson<DateTime?>(json['placedAt']),
      settleEndAt: serializer.fromJson<DateTime?>(json['settleEndAt']),
      resetAt: serializer.fromJson<DateTime?>(json['resetAt']),
      photoAt: serializer.fromJson<DateTime?>(json['photoAt']),
      secondsSinceWindAtReset: serializer.fromJson<double?>(
        json['secondsSinceWindAtReset'],
      ),
      secondsSinceResetAtPhoto: serializer.fromJson<double?>(
        json['secondsSinceResetAtPhoto'],
      ),
      nFullUpdatesBeforePhoto: serializer.fromJson<int?>(
        json['nFullUpdatesBeforePhoto'],
      ),
      photoInWindow: serializer.fromJson<bool?>(json['photoInWindow']),
      rateSd: serializer.fromJson<double?>(json['rateSd']),
      amplitudeDeg: serializer.fromJson<double?>(json['amplitudeDeg']),
      beatErrorMs: serializer.fromJson<double?>(json['beatErrorMs']),
      photoFile: serializer.fromJson<String?>(json['photoFile']),
      originalPhotoFile: serializer.fromJson<String?>(
        json['originalPhotoFile'],
      ),
      note: serializer.fromJson<String>(json['note']),
      placeDelayS: serializer.fromJson<double?>(json['placeDelayS']),
      delayStatus: serializer.fromJson<String>(json['delayStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'positionIndex': serializer.toJson<int>(positionIndex),
      'positionCode': serializer.toJson<String>(positionCode),
      'placedAt': serializer.toJson<DateTime?>(placedAt),
      'settleEndAt': serializer.toJson<DateTime?>(settleEndAt),
      'resetAt': serializer.toJson<DateTime?>(resetAt),
      'photoAt': serializer.toJson<DateTime?>(photoAt),
      'secondsSinceWindAtReset': serializer.toJson<double?>(
        secondsSinceWindAtReset,
      ),
      'secondsSinceResetAtPhoto': serializer.toJson<double?>(
        secondsSinceResetAtPhoto,
      ),
      'nFullUpdatesBeforePhoto': serializer.toJson<int?>(
        nFullUpdatesBeforePhoto,
      ),
      'photoInWindow': serializer.toJson<bool?>(photoInWindow),
      'rateSd': serializer.toJson<double?>(rateSd),
      'amplitudeDeg': serializer.toJson<double?>(amplitudeDeg),
      'beatErrorMs': serializer.toJson<double?>(beatErrorMs),
      'photoFile': serializer.toJson<String?>(photoFile),
      'originalPhotoFile': serializer.toJson<String?>(originalPhotoFile),
      'note': serializer.toJson<String>(note),
      'placeDelayS': serializer.toJson<double?>(placeDelayS),
      'delayStatus': serializer.toJson<String>(delayStatus),
    };
  }

  PositionRecord copyWith({
    int? id,
    int? sessionId,
    int? positionIndex,
    String? positionCode,
    Value<DateTime?> placedAt = const Value.absent(),
    Value<DateTime?> settleEndAt = const Value.absent(),
    Value<DateTime?> resetAt = const Value.absent(),
    Value<DateTime?> photoAt = const Value.absent(),
    Value<double?> secondsSinceWindAtReset = const Value.absent(),
    Value<double?> secondsSinceResetAtPhoto = const Value.absent(),
    Value<int?> nFullUpdatesBeforePhoto = const Value.absent(),
    Value<bool?> photoInWindow = const Value.absent(),
    Value<double?> rateSd = const Value.absent(),
    Value<double?> amplitudeDeg = const Value.absent(),
    Value<double?> beatErrorMs = const Value.absent(),
    Value<String?> photoFile = const Value.absent(),
    Value<String?> originalPhotoFile = const Value.absent(),
    String? note,
    Value<double?> placeDelayS = const Value.absent(),
    String? delayStatus,
  }) => PositionRecord(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    positionIndex: positionIndex ?? this.positionIndex,
    positionCode: positionCode ?? this.positionCode,
    placedAt: placedAt.present ? placedAt.value : this.placedAt,
    settleEndAt: settleEndAt.present ? settleEndAt.value : this.settleEndAt,
    resetAt: resetAt.present ? resetAt.value : this.resetAt,
    photoAt: photoAt.present ? photoAt.value : this.photoAt,
    secondsSinceWindAtReset: secondsSinceWindAtReset.present
        ? secondsSinceWindAtReset.value
        : this.secondsSinceWindAtReset,
    secondsSinceResetAtPhoto: secondsSinceResetAtPhoto.present
        ? secondsSinceResetAtPhoto.value
        : this.secondsSinceResetAtPhoto,
    nFullUpdatesBeforePhoto: nFullUpdatesBeforePhoto.present
        ? nFullUpdatesBeforePhoto.value
        : this.nFullUpdatesBeforePhoto,
    photoInWindow: photoInWindow.present
        ? photoInWindow.value
        : this.photoInWindow,
    rateSd: rateSd.present ? rateSd.value : this.rateSd,
    amplitudeDeg: amplitudeDeg.present ? amplitudeDeg.value : this.amplitudeDeg,
    beatErrorMs: beatErrorMs.present ? beatErrorMs.value : this.beatErrorMs,
    photoFile: photoFile.present ? photoFile.value : this.photoFile,
    originalPhotoFile: originalPhotoFile.present
        ? originalPhotoFile.value
        : this.originalPhotoFile,
    note: note ?? this.note,
    placeDelayS: placeDelayS.present ? placeDelayS.value : this.placeDelayS,
    delayStatus: delayStatus ?? this.delayStatus,
  );
  PositionRecord copyWithCompanion(PositionRecordsCompanion data) {
    return PositionRecord(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      positionIndex: data.positionIndex.present
          ? data.positionIndex.value
          : this.positionIndex,
      positionCode: data.positionCode.present
          ? data.positionCode.value
          : this.positionCode,
      placedAt: data.placedAt.present ? data.placedAt.value : this.placedAt,
      settleEndAt: data.settleEndAt.present
          ? data.settleEndAt.value
          : this.settleEndAt,
      resetAt: data.resetAt.present ? data.resetAt.value : this.resetAt,
      photoAt: data.photoAt.present ? data.photoAt.value : this.photoAt,
      secondsSinceWindAtReset: data.secondsSinceWindAtReset.present
          ? data.secondsSinceWindAtReset.value
          : this.secondsSinceWindAtReset,
      secondsSinceResetAtPhoto: data.secondsSinceResetAtPhoto.present
          ? data.secondsSinceResetAtPhoto.value
          : this.secondsSinceResetAtPhoto,
      nFullUpdatesBeforePhoto: data.nFullUpdatesBeforePhoto.present
          ? data.nFullUpdatesBeforePhoto.value
          : this.nFullUpdatesBeforePhoto,
      photoInWindow: data.photoInWindow.present
          ? data.photoInWindow.value
          : this.photoInWindow,
      rateSd: data.rateSd.present ? data.rateSd.value : this.rateSd,
      amplitudeDeg: data.amplitudeDeg.present
          ? data.amplitudeDeg.value
          : this.amplitudeDeg,
      beatErrorMs: data.beatErrorMs.present
          ? data.beatErrorMs.value
          : this.beatErrorMs,
      photoFile: data.photoFile.present ? data.photoFile.value : this.photoFile,
      originalPhotoFile: data.originalPhotoFile.present
          ? data.originalPhotoFile.value
          : this.originalPhotoFile,
      note: data.note.present ? data.note.value : this.note,
      placeDelayS: data.placeDelayS.present
          ? data.placeDelayS.value
          : this.placeDelayS,
      delayStatus: data.delayStatus.present
          ? data.delayStatus.value
          : this.delayStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PositionRecord(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('positionIndex: $positionIndex, ')
          ..write('positionCode: $positionCode, ')
          ..write('placedAt: $placedAt, ')
          ..write('settleEndAt: $settleEndAt, ')
          ..write('resetAt: $resetAt, ')
          ..write('photoAt: $photoAt, ')
          ..write('secondsSinceWindAtReset: $secondsSinceWindAtReset, ')
          ..write('secondsSinceResetAtPhoto: $secondsSinceResetAtPhoto, ')
          ..write('nFullUpdatesBeforePhoto: $nFullUpdatesBeforePhoto, ')
          ..write('photoInWindow: $photoInWindow, ')
          ..write('rateSd: $rateSd, ')
          ..write('amplitudeDeg: $amplitudeDeg, ')
          ..write('beatErrorMs: $beatErrorMs, ')
          ..write('photoFile: $photoFile, ')
          ..write('originalPhotoFile: $originalPhotoFile, ')
          ..write('note: $note, ')
          ..write('placeDelayS: $placeDelayS, ')
          ..write('delayStatus: $delayStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    positionIndex,
    positionCode,
    placedAt,
    settleEndAt,
    resetAt,
    photoAt,
    secondsSinceWindAtReset,
    secondsSinceResetAtPhoto,
    nFullUpdatesBeforePhoto,
    photoInWindow,
    rateSd,
    amplitudeDeg,
    beatErrorMs,
    photoFile,
    originalPhotoFile,
    note,
    placeDelayS,
    delayStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PositionRecord &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.positionIndex == this.positionIndex &&
          other.positionCode == this.positionCode &&
          other.placedAt == this.placedAt &&
          other.settleEndAt == this.settleEndAt &&
          other.resetAt == this.resetAt &&
          other.photoAt == this.photoAt &&
          other.secondsSinceWindAtReset == this.secondsSinceWindAtReset &&
          other.secondsSinceResetAtPhoto == this.secondsSinceResetAtPhoto &&
          other.nFullUpdatesBeforePhoto == this.nFullUpdatesBeforePhoto &&
          other.photoInWindow == this.photoInWindow &&
          other.rateSd == this.rateSd &&
          other.amplitudeDeg == this.amplitudeDeg &&
          other.beatErrorMs == this.beatErrorMs &&
          other.photoFile == this.photoFile &&
          other.originalPhotoFile == this.originalPhotoFile &&
          other.note == this.note &&
          other.placeDelayS == this.placeDelayS &&
          other.delayStatus == this.delayStatus);
}

class PositionRecordsCompanion extends UpdateCompanion<PositionRecord> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> positionIndex;
  final Value<String> positionCode;
  final Value<DateTime?> placedAt;
  final Value<DateTime?> settleEndAt;
  final Value<DateTime?> resetAt;
  final Value<DateTime?> photoAt;
  final Value<double?> secondsSinceWindAtReset;
  final Value<double?> secondsSinceResetAtPhoto;
  final Value<int?> nFullUpdatesBeforePhoto;
  final Value<bool?> photoInWindow;
  final Value<double?> rateSd;
  final Value<double?> amplitudeDeg;
  final Value<double?> beatErrorMs;
  final Value<String?> photoFile;
  final Value<String?> originalPhotoFile;
  final Value<String> note;
  final Value<double?> placeDelayS;
  final Value<String> delayStatus;
  const PositionRecordsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.positionIndex = const Value.absent(),
    this.positionCode = const Value.absent(),
    this.placedAt = const Value.absent(),
    this.settleEndAt = const Value.absent(),
    this.resetAt = const Value.absent(),
    this.photoAt = const Value.absent(),
    this.secondsSinceWindAtReset = const Value.absent(),
    this.secondsSinceResetAtPhoto = const Value.absent(),
    this.nFullUpdatesBeforePhoto = const Value.absent(),
    this.photoInWindow = const Value.absent(),
    this.rateSd = const Value.absent(),
    this.amplitudeDeg = const Value.absent(),
    this.beatErrorMs = const Value.absent(),
    this.photoFile = const Value.absent(),
    this.originalPhotoFile = const Value.absent(),
    this.note = const Value.absent(),
    this.placeDelayS = const Value.absent(),
    this.delayStatus = const Value.absent(),
  });
  PositionRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int positionIndex,
    required String positionCode,
    this.placedAt = const Value.absent(),
    this.settleEndAt = const Value.absent(),
    this.resetAt = const Value.absent(),
    this.photoAt = const Value.absent(),
    this.secondsSinceWindAtReset = const Value.absent(),
    this.secondsSinceResetAtPhoto = const Value.absent(),
    this.nFullUpdatesBeforePhoto = const Value.absent(),
    this.photoInWindow = const Value.absent(),
    this.rateSd = const Value.absent(),
    this.amplitudeDeg = const Value.absent(),
    this.beatErrorMs = const Value.absent(),
    this.photoFile = const Value.absent(),
    this.originalPhotoFile = const Value.absent(),
    this.note = const Value.absent(),
    this.placeDelayS = const Value.absent(),
    this.delayStatus = const Value.absent(),
  }) : sessionId = Value(sessionId),
       positionIndex = Value(positionIndex),
       positionCode = Value(positionCode);
  static Insertable<PositionRecord> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? positionIndex,
    Expression<String>? positionCode,
    Expression<DateTime>? placedAt,
    Expression<DateTime>? settleEndAt,
    Expression<DateTime>? resetAt,
    Expression<DateTime>? photoAt,
    Expression<double>? secondsSinceWindAtReset,
    Expression<double>? secondsSinceResetAtPhoto,
    Expression<int>? nFullUpdatesBeforePhoto,
    Expression<bool>? photoInWindow,
    Expression<double>? rateSd,
    Expression<double>? amplitudeDeg,
    Expression<double>? beatErrorMs,
    Expression<String>? photoFile,
    Expression<String>? originalPhotoFile,
    Expression<String>? note,
    Expression<double>? placeDelayS,
    Expression<String>? delayStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (positionIndex != null) 'position_index': positionIndex,
      if (positionCode != null) 'position_code': positionCode,
      if (placedAt != null) 'placed_at': placedAt,
      if (settleEndAt != null) 'settle_end_at': settleEndAt,
      if (resetAt != null) 'reset_at': resetAt,
      if (photoAt != null) 'photo_at': photoAt,
      if (secondsSinceWindAtReset != null)
        'seconds_since_wind_at_reset': secondsSinceWindAtReset,
      if (secondsSinceResetAtPhoto != null)
        'seconds_since_reset_at_photo': secondsSinceResetAtPhoto,
      if (nFullUpdatesBeforePhoto != null)
        'n_full_updates_before_photo': nFullUpdatesBeforePhoto,
      if (photoInWindow != null) 'photo_in_window': photoInWindow,
      if (rateSd != null) 'rate_sd': rateSd,
      if (amplitudeDeg != null) 'amplitude_deg': amplitudeDeg,
      if (beatErrorMs != null) 'beat_error_ms': beatErrorMs,
      if (photoFile != null) 'photo_file': photoFile,
      if (originalPhotoFile != null) 'original_photo_file': originalPhotoFile,
      if (note != null) 'note': note,
      if (placeDelayS != null) 'place_delay_s': placeDelayS,
      if (delayStatus != null) 'delay_status': delayStatus,
    });
  }

  PositionRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? positionIndex,
    Value<String>? positionCode,
    Value<DateTime?>? placedAt,
    Value<DateTime?>? settleEndAt,
    Value<DateTime?>? resetAt,
    Value<DateTime?>? photoAt,
    Value<double?>? secondsSinceWindAtReset,
    Value<double?>? secondsSinceResetAtPhoto,
    Value<int?>? nFullUpdatesBeforePhoto,
    Value<bool?>? photoInWindow,
    Value<double?>? rateSd,
    Value<double?>? amplitudeDeg,
    Value<double?>? beatErrorMs,
    Value<String?>? photoFile,
    Value<String?>? originalPhotoFile,
    Value<String>? note,
    Value<double?>? placeDelayS,
    Value<String>? delayStatus,
  }) {
    return PositionRecordsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      positionIndex: positionIndex ?? this.positionIndex,
      positionCode: positionCode ?? this.positionCode,
      placedAt: placedAt ?? this.placedAt,
      settleEndAt: settleEndAt ?? this.settleEndAt,
      resetAt: resetAt ?? this.resetAt,
      photoAt: photoAt ?? this.photoAt,
      secondsSinceWindAtReset:
          secondsSinceWindAtReset ?? this.secondsSinceWindAtReset,
      secondsSinceResetAtPhoto:
          secondsSinceResetAtPhoto ?? this.secondsSinceResetAtPhoto,
      nFullUpdatesBeforePhoto:
          nFullUpdatesBeforePhoto ?? this.nFullUpdatesBeforePhoto,
      photoInWindow: photoInWindow ?? this.photoInWindow,
      rateSd: rateSd ?? this.rateSd,
      amplitudeDeg: amplitudeDeg ?? this.amplitudeDeg,
      beatErrorMs: beatErrorMs ?? this.beatErrorMs,
      photoFile: photoFile ?? this.photoFile,
      originalPhotoFile: originalPhotoFile ?? this.originalPhotoFile,
      note: note ?? this.note,
      placeDelayS: placeDelayS ?? this.placeDelayS,
      delayStatus: delayStatus ?? this.delayStatus,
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
    if (positionIndex.present) {
      map['position_index'] = Variable<int>(positionIndex.value);
    }
    if (positionCode.present) {
      map['position_code'] = Variable<String>(positionCode.value);
    }
    if (placedAt.present) {
      map['placed_at'] = Variable<DateTime>(placedAt.value);
    }
    if (settleEndAt.present) {
      map['settle_end_at'] = Variable<DateTime>(settleEndAt.value);
    }
    if (resetAt.present) {
      map['reset_at'] = Variable<DateTime>(resetAt.value);
    }
    if (photoAt.present) {
      map['photo_at'] = Variable<DateTime>(photoAt.value);
    }
    if (secondsSinceWindAtReset.present) {
      map['seconds_since_wind_at_reset'] = Variable<double>(
        secondsSinceWindAtReset.value,
      );
    }
    if (secondsSinceResetAtPhoto.present) {
      map['seconds_since_reset_at_photo'] = Variable<double>(
        secondsSinceResetAtPhoto.value,
      );
    }
    if (nFullUpdatesBeforePhoto.present) {
      map['n_full_updates_before_photo'] = Variable<int>(
        nFullUpdatesBeforePhoto.value,
      );
    }
    if (photoInWindow.present) {
      map['photo_in_window'] = Variable<bool>(photoInWindow.value);
    }
    if (rateSd.present) {
      map['rate_sd'] = Variable<double>(rateSd.value);
    }
    if (amplitudeDeg.present) {
      map['amplitude_deg'] = Variable<double>(amplitudeDeg.value);
    }
    if (beatErrorMs.present) {
      map['beat_error_ms'] = Variable<double>(beatErrorMs.value);
    }
    if (photoFile.present) {
      map['photo_file'] = Variable<String>(photoFile.value);
    }
    if (originalPhotoFile.present) {
      map['original_photo_file'] = Variable<String>(originalPhotoFile.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (placeDelayS.present) {
      map['place_delay_s'] = Variable<double>(placeDelayS.value);
    }
    if (delayStatus.present) {
      map['delay_status'] = Variable<String>(delayStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('positionIndex: $positionIndex, ')
          ..write('positionCode: $positionCode, ')
          ..write('placedAt: $placedAt, ')
          ..write('settleEndAt: $settleEndAt, ')
          ..write('resetAt: $resetAt, ')
          ..write('photoAt: $photoAt, ')
          ..write('secondsSinceWindAtReset: $secondsSinceWindAtReset, ')
          ..write('secondsSinceResetAtPhoto: $secondsSinceResetAtPhoto, ')
          ..write('nFullUpdatesBeforePhoto: $nFullUpdatesBeforePhoto, ')
          ..write('photoInWindow: $photoInWindow, ')
          ..write('rateSd: $rateSd, ')
          ..write('amplitudeDeg: $amplitudeDeg, ')
          ..write('beatErrorMs: $beatErrorMs, ')
          ..write('photoFile: $photoFile, ')
          ..write('originalPhotoFile: $originalPhotoFile, ')
          ..write('note: $note, ')
          ..write('placeDelayS: $placeDelayS, ')
          ..write('delayStatus: $delayStatus')
          ..write(')'))
        .toString();
  }
}

class $ExtraPhotosTable extends ExtraPhotos
    with TableInfo<$ExtraPhotosTable, ExtraPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtraPhotosTable(this.attachedDatabase, [this._alias]);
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
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionIndexMeta = const VerificationMeta(
    'positionIndex',
  );
  @override
  late final GeneratedColumn<int> positionIndex = GeneratedColumn<int>(
    'position_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalFileMeta = const VerificationMeta(
    'originalFile',
  );
  @override
  late final GeneratedColumn<String> originalFile = GeneratedColumn<String>(
    'original_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    positionIndex,
    kind,
    file,
    originalFile,
    takenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extra_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExtraPhoto> instance, {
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
    if (data.containsKey('position_index')) {
      context.handle(
        _positionIndexMeta,
        positionIndex.isAcceptableOrUnknown(
          data['position_index']!,
          _positionIndexMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    if (data.containsKey('original_file')) {
      context.handle(
        _originalFileMeta,
        originalFile.isAcceptableOrUnknown(
          data['original_file']!,
          _originalFileMeta,
        ),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtraPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtraPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      positionIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_index'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
      originalFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_file'],
      ),
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
    );
  }

  @override
  $ExtraPhotosTable createAlias(String alias) {
    return $ExtraPhotosTable(attachedDatabase, alias);
  }
}

class ExtraPhoto extends DataClass implements Insertable<ExtraPhoto> {
  final int id;
  final int sessionId;
  final int? positionIndex;
  final String kind;
  final String file;
  final String? originalFile;
  final DateTime takenAt;
  const ExtraPhoto({
    required this.id,
    required this.sessionId,
    this.positionIndex,
    required this.kind,
    required this.file,
    this.originalFile,
    required this.takenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    if (!nullToAbsent || positionIndex != null) {
      map['position_index'] = Variable<int>(positionIndex);
    }
    map['kind'] = Variable<String>(kind);
    map['file'] = Variable<String>(file);
    if (!nullToAbsent || originalFile != null) {
      map['original_file'] = Variable<String>(originalFile);
    }
    map['taken_at'] = Variable<DateTime>(takenAt);
    return map;
  }

  ExtraPhotosCompanion toCompanion(bool nullToAbsent) {
    return ExtraPhotosCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      positionIndex: positionIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(positionIndex),
      kind: Value(kind),
      file: Value(file),
      originalFile: originalFile == null && nullToAbsent
          ? const Value.absent()
          : Value(originalFile),
      takenAt: Value(takenAt),
    );
  }

  factory ExtraPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtraPhoto(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      positionIndex: serializer.fromJson<int?>(json['positionIndex']),
      kind: serializer.fromJson<String>(json['kind']),
      file: serializer.fromJson<String>(json['file']),
      originalFile: serializer.fromJson<String?>(json['originalFile']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'positionIndex': serializer.toJson<int?>(positionIndex),
      'kind': serializer.toJson<String>(kind),
      'file': serializer.toJson<String>(file),
      'originalFile': serializer.toJson<String?>(originalFile),
      'takenAt': serializer.toJson<DateTime>(takenAt),
    };
  }

  ExtraPhoto copyWith({
    int? id,
    int? sessionId,
    Value<int?> positionIndex = const Value.absent(),
    String? kind,
    String? file,
    Value<String?> originalFile = const Value.absent(),
    DateTime? takenAt,
  }) => ExtraPhoto(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    positionIndex: positionIndex.present
        ? positionIndex.value
        : this.positionIndex,
    kind: kind ?? this.kind,
    file: file ?? this.file,
    originalFile: originalFile.present ? originalFile.value : this.originalFile,
    takenAt: takenAt ?? this.takenAt,
  );
  ExtraPhoto copyWithCompanion(ExtraPhotosCompanion data) {
    return ExtraPhoto(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      positionIndex: data.positionIndex.present
          ? data.positionIndex.value
          : this.positionIndex,
      kind: data.kind.present ? data.kind.value : this.kind,
      file: data.file.present ? data.file.value : this.file,
      originalFile: data.originalFile.present
          ? data.originalFile.value
          : this.originalFile,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtraPhoto(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('positionIndex: $positionIndex, ')
          ..write('kind: $kind, ')
          ..write('file: $file, ')
          ..write('originalFile: $originalFile, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    positionIndex,
    kind,
    file,
    originalFile,
    takenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtraPhoto &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.positionIndex == this.positionIndex &&
          other.kind == this.kind &&
          other.file == this.file &&
          other.originalFile == this.originalFile &&
          other.takenAt == this.takenAt);
}

class ExtraPhotosCompanion extends UpdateCompanion<ExtraPhoto> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int?> positionIndex;
  final Value<String> kind;
  final Value<String> file;
  final Value<String?> originalFile;
  final Value<DateTime> takenAt;
  const ExtraPhotosCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.positionIndex = const Value.absent(),
    this.kind = const Value.absent(),
    this.file = const Value.absent(),
    this.originalFile = const Value.absent(),
    this.takenAt = const Value.absent(),
  });
  ExtraPhotosCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    this.positionIndex = const Value.absent(),
    required String kind,
    required String file,
    this.originalFile = const Value.absent(),
    required DateTime takenAt,
  }) : sessionId = Value(sessionId),
       kind = Value(kind),
       file = Value(file),
       takenAt = Value(takenAt);
  static Insertable<ExtraPhoto> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? positionIndex,
    Expression<String>? kind,
    Expression<String>? file,
    Expression<String>? originalFile,
    Expression<DateTime>? takenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (positionIndex != null) 'position_index': positionIndex,
      if (kind != null) 'kind': kind,
      if (file != null) 'file': file,
      if (originalFile != null) 'original_file': originalFile,
      if (takenAt != null) 'taken_at': takenAt,
    });
  }

  ExtraPhotosCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int?>? positionIndex,
    Value<String>? kind,
    Value<String>? file,
    Value<String?>? originalFile,
    Value<DateTime>? takenAt,
  }) {
    return ExtraPhotosCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      positionIndex: positionIndex ?? this.positionIndex,
      kind: kind ?? this.kind,
      file: file ?? this.file,
      originalFile: originalFile ?? this.originalFile,
      takenAt: takenAt ?? this.takenAt,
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
    if (positionIndex.present) {
      map['position_index'] = Variable<int>(positionIndex.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (originalFile.present) {
      map['original_file'] = Variable<String>(originalFile.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtraPhotosCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('positionIndex: $positionIndex, ')
          ..write('kind: $kind, ')
          ..write('file: $file, ')
          ..write('originalFile: $originalFile, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }
}

class $WatchDefaultsTable extends WatchDefaults
    with TableInfo<$WatchDefaultsTable, WatchDefault> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchDefaultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _watchNameMeta = const VerificationMeta(
    'watchName',
  );
  @override
  late final GeneratedColumn<String> watchName = GeneratedColumn<String>(
    'watch_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beatRateBphMeta = const VerificationMeta(
    'beatRateBph',
  );
  @override
  late final GeneratedColumn<int> beatRateBph = GeneratedColumn<int>(
    'beat_rate_bph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _liftAngleDegMeta = const VerificationMeta(
    'liftAngleDeg',
  );
  @override
  late final GeneratedColumn<double> liftAngleDeg = GeneratedColumn<double>(
    'lift_angle_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionsJsonMeta = const VerificationMeta(
    'positionsJson',
  );
  @override
  late final GeneratedColumn<String> positionsJson = GeneratedColumn<String>(
    'positions_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    watchName,
    beatRateBph,
    liftAngleDeg,
    positionsJson,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_defaults';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchDefault> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('watch_name')) {
      context.handle(
        _watchNameMeta,
        watchName.isAcceptableOrUnknown(data['watch_name']!, _watchNameMeta),
      );
    } else if (isInserting) {
      context.missing(_watchNameMeta);
    }
    if (data.containsKey('beat_rate_bph')) {
      context.handle(
        _beatRateBphMeta,
        beatRateBph.isAcceptableOrUnknown(
          data['beat_rate_bph']!,
          _beatRateBphMeta,
        ),
      );
    }
    if (data.containsKey('lift_angle_deg')) {
      context.handle(
        _liftAngleDegMeta,
        liftAngleDeg.isAcceptableOrUnknown(
          data['lift_angle_deg']!,
          _liftAngleDegMeta,
        ),
      );
    }
    if (data.containsKey('positions_json')) {
      context.handle(
        _positionsJsonMeta,
        positionsJson.isAcceptableOrUnknown(
          data['positions_json']!,
          _positionsJsonMeta,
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
  Set<GeneratedColumn> get $primaryKey => {watchName};
  @override
  WatchDefault map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchDefault(
      watchName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_name'],
      )!,
      beatRateBph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}beat_rate_bph'],
      ),
      liftAngleDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lift_angle_deg'],
      ),
      positionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}positions_json'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $WatchDefaultsTable createAlias(String alias) {
    return $WatchDefaultsTable(attachedDatabase, alias);
  }
}

class WatchDefault extends DataClass implements Insertable<WatchDefault> {
  final String watchName;
  final int? beatRateBph;
  final double? liftAngleDeg;
  final String? positionsJson;
  final String notes;
  const WatchDefault({
    required this.watchName,
    this.beatRateBph,
    this.liftAngleDeg,
    this.positionsJson,
    required this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['watch_name'] = Variable<String>(watchName);
    if (!nullToAbsent || beatRateBph != null) {
      map['beat_rate_bph'] = Variable<int>(beatRateBph);
    }
    if (!nullToAbsent || liftAngleDeg != null) {
      map['lift_angle_deg'] = Variable<double>(liftAngleDeg);
    }
    if (!nullToAbsent || positionsJson != null) {
      map['positions_json'] = Variable<String>(positionsJson);
    }
    map['notes'] = Variable<String>(notes);
    return map;
  }

  WatchDefaultsCompanion toCompanion(bool nullToAbsent) {
    return WatchDefaultsCompanion(
      watchName: Value(watchName),
      beatRateBph: beatRateBph == null && nullToAbsent
          ? const Value.absent()
          : Value(beatRateBph),
      liftAngleDeg: liftAngleDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(liftAngleDeg),
      positionsJson: positionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(positionsJson),
      notes: Value(notes),
    );
  }

  factory WatchDefault.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchDefault(
      watchName: serializer.fromJson<String>(json['watchName']),
      beatRateBph: serializer.fromJson<int?>(json['beatRateBph']),
      liftAngleDeg: serializer.fromJson<double?>(json['liftAngleDeg']),
      positionsJson: serializer.fromJson<String?>(json['positionsJson']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'watchName': serializer.toJson<String>(watchName),
      'beatRateBph': serializer.toJson<int?>(beatRateBph),
      'liftAngleDeg': serializer.toJson<double?>(liftAngleDeg),
      'positionsJson': serializer.toJson<String?>(positionsJson),
      'notes': serializer.toJson<String>(notes),
    };
  }

  WatchDefault copyWith({
    String? watchName,
    Value<int?> beatRateBph = const Value.absent(),
    Value<double?> liftAngleDeg = const Value.absent(),
    Value<String?> positionsJson = const Value.absent(),
    String? notes,
  }) => WatchDefault(
    watchName: watchName ?? this.watchName,
    beatRateBph: beatRateBph.present ? beatRateBph.value : this.beatRateBph,
    liftAngleDeg: liftAngleDeg.present ? liftAngleDeg.value : this.liftAngleDeg,
    positionsJson: positionsJson.present
        ? positionsJson.value
        : this.positionsJson,
    notes: notes ?? this.notes,
  );
  WatchDefault copyWithCompanion(WatchDefaultsCompanion data) {
    return WatchDefault(
      watchName: data.watchName.present ? data.watchName.value : this.watchName,
      beatRateBph: data.beatRateBph.present
          ? data.beatRateBph.value
          : this.beatRateBph,
      liftAngleDeg: data.liftAngleDeg.present
          ? data.liftAngleDeg.value
          : this.liftAngleDeg,
      positionsJson: data.positionsJson.present
          ? data.positionsJson.value
          : this.positionsJson,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchDefault(')
          ..write('watchName: $watchName, ')
          ..write('beatRateBph: $beatRateBph, ')
          ..write('liftAngleDeg: $liftAngleDeg, ')
          ..write('positionsJson: $positionsJson, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(watchName, beatRateBph, liftAngleDeg, positionsJson, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchDefault &&
          other.watchName == this.watchName &&
          other.beatRateBph == this.beatRateBph &&
          other.liftAngleDeg == this.liftAngleDeg &&
          other.positionsJson == this.positionsJson &&
          other.notes == this.notes);
}

class WatchDefaultsCompanion extends UpdateCompanion<WatchDefault> {
  final Value<String> watchName;
  final Value<int?> beatRateBph;
  final Value<double?> liftAngleDeg;
  final Value<String?> positionsJson;
  final Value<String> notes;
  final Value<int> rowid;
  const WatchDefaultsCompanion({
    this.watchName = const Value.absent(),
    this.beatRateBph = const Value.absent(),
    this.liftAngleDeg = const Value.absent(),
    this.positionsJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchDefaultsCompanion.insert({
    required String watchName,
    this.beatRateBph = const Value.absent(),
    this.liftAngleDeg = const Value.absent(),
    this.positionsJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : watchName = Value(watchName);
  static Insertable<WatchDefault> custom({
    Expression<String>? watchName,
    Expression<int>? beatRateBph,
    Expression<double>? liftAngleDeg,
    Expression<String>? positionsJson,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (watchName != null) 'watch_name': watchName,
      if (beatRateBph != null) 'beat_rate_bph': beatRateBph,
      if (liftAngleDeg != null) 'lift_angle_deg': liftAngleDeg,
      if (positionsJson != null) 'positions_json': positionsJson,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchDefaultsCompanion copyWith({
    Value<String>? watchName,
    Value<int?>? beatRateBph,
    Value<double?>? liftAngleDeg,
    Value<String?>? positionsJson,
    Value<String>? notes,
    Value<int>? rowid,
  }) {
    return WatchDefaultsCompanion(
      watchName: watchName ?? this.watchName,
      beatRateBph: beatRateBph ?? this.beatRateBph,
      liftAngleDeg: liftAngleDeg ?? this.liftAngleDeg,
      positionsJson: positionsJson ?? this.positionsJson,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (watchName.present) {
      map['watch_name'] = Variable<String>(watchName.value);
    }
    if (beatRateBph.present) {
      map['beat_rate_bph'] = Variable<int>(beatRateBph.value);
    }
    if (liftAngleDeg.present) {
      map['lift_angle_deg'] = Variable<double>(liftAngleDeg.value);
    }
    if (positionsJson.present) {
      map['positions_json'] = Variable<String>(positionsJson.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchDefaultsCompanion(')
          ..write('watchName: $watchName, ')
          ..write('beatRateBph: $beatRateBph, ')
          ..write('liftAngleDeg: $liftAngleDeg, ')
          ..write('positionsJson: $positionsJson, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WatchesTable watches = $WatchesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $PositionRecordsTable positionRecords = $PositionRecordsTable(
    this,
  );
  late final $ExtraPhotosTable extraPhotos = $ExtraPhotosTable(this);
  late final $WatchDefaultsTable watchDefaults = $WatchDefaultsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    watches,
    sessions,
    positionRecords,
    extraPhotos,
    watchDefaults,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('position_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('extra_photos', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$WatchesTableCreateCompanionBuilder = WatchesCompanion Function({
  Value<int> id,
  required String name,
  Value<String> brand,
  Value<String> serial,
  Value<int?> beatRateBph,
  Value<double?> liftAngleDeg,
  Value<String> notes,
  Value<String?> photoFile,
  Value<bool> archived,
  required DateTime createdAt,
});
typedef $$WatchesTableUpdateCompanionBuilder = WatchesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> brand,
  Value<String> serial,
  Value<int?> beatRateBph,
  Value<double?> liftAngleDeg,
  Value<String> notes,
  Value<String?> photoFile,
  Value<bool> archived,
  Value<DateTime> createdAt,
});

final class $$WatchesTableReferences
    extends BaseReferences<_$AppDatabase, $WatchesTable, Watch> {
  $$WatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'watches__id__sessions__watch_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.watchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WatchesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableFilterComposer({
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

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoFile => $composableBuilder(
    column: $table.photoFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableOrderingComposer({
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

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoFile => $composableBuilder(
    column: $table.photoFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableAnnotationComposer({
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

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get photoFile =>
      $composableBuilder(column: $table.photoFile, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchesTable,
          Watch,
          $$WatchesTableFilterComposer,
          $$WatchesTableOrderingComposer,
          $$WatchesTableAnnotationComposer,
          $$WatchesTableCreateCompanionBuilder,
          $$WatchesTableUpdateCompanionBuilder,
          (Watch, $$WatchesTableReferences),
          Watch,
          PrefetchHooks Function({bool sessionsRefs})
        > {
  $$WatchesTableTableManager(_$AppDatabase db, $WatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> serial = const Value.absent(),
                Value<int?> beatRateBph = const Value.absent(),
                Value<double?> liftAngleDeg = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoFile = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WatchesCompanion(
                id: id,
                name: name,
                brand: brand,
                serial: serial,
                beatRateBph: beatRateBph,
                liftAngleDeg: liftAngleDeg,
                notes: notes,
                photoFile: photoFile,
                archived: archived,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> brand = const Value.absent(),
                Value<String> serial = const Value.absent(),
                Value<int?> beatRateBph = const Value.absent(),
                Value<double?> liftAngleDeg = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> photoFile = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
              }) => WatchesCompanion.insert(
                id: id,
                name: name,
                brand: brand,
                serial: serial,
                beatRateBph: beatRateBph,
                liftAngleDeg: liftAngleDeg,
                notes: notes,
                photoFile: photoFile,
                archived: archived,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchesTable, Watch>(table),
                  $$WatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (sessionsRefs) db.sessions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Watch,
                      $WatchesTable,
                      Session,
                      $SessionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WatchesTableReferences
                          ._sessionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WatchesTableReferences(db, table, p0).sessionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'watch_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchesTable,
      Watch,
      $$WatchesTableFilterComposer,
      $$WatchesTableOrderingComposer,
      $$WatchesTableAnnotationComposer,
      $$WatchesTableCreateCompanionBuilder,
      $$WatchesTableUpdateCompanionBuilder,
      (Watch, $$WatchesTableReferences),
      Watch,
      PrefetchHooks Function({bool sessionsRefs})
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<String> watchName,
  Value<int?> beatRateBph,
  Value<double?> liftAngleDeg,
  Value<double?> temperatureC,
  Value<bool> demagnetized,
  Value<String> notes,
  required int periodS,
  required int settleS,
  required int fullUpdatesN,
  Value<DateTime?> windAt,
  required int restMin,
  Value<String?> mountPhotoFile,
  required String positionsOrder,
  required String appVersion,
  required DateTime createdAt,
  Value<String> stage,
  Value<int> currentIndex,
  Value<int?> linkedSessionId,
  Value<int> restGraceS,
  Value<int> restExpireS,
  Value<int> posGraceS,
  Value<int> posExpireS,
  Value<double?> restDelayS,
  Value<String> restStatus,
  Value<bool> invalid,
  Value<String> invalidReason,
  Value<int?> watchId,
  Value<String> kind,
  Value<String> diagnosis,
  Value<DateTime?> placeShownAt,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<String> watchName,
  Value<int?> beatRateBph,
  Value<double?> liftAngleDeg,
  Value<double?> temperatureC,
  Value<bool> demagnetized,
  Value<String> notes,
  Value<int> periodS,
  Value<int> settleS,
  Value<int> fullUpdatesN,
  Value<DateTime?> windAt,
  Value<int> restMin,
  Value<String?> mountPhotoFile,
  Value<String> positionsOrder,
  Value<String> appVersion,
  Value<DateTime> createdAt,
  Value<String> stage,
  Value<int> currentIndex,
  Value<int?> linkedSessionId,
  Value<int> restGraceS,
  Value<int> restExpireS,
  Value<int> posGraceS,
  Value<int> posExpireS,
  Value<double?> restDelayS,
  Value<String> restStatus,
  Value<bool> invalid,
  Value<String> invalidReason,
  Value<int?> watchId,
  Value<String> kind,
  Value<String> diagnosis,
  Value<DateTime?> placeShownAt,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _linkedSessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('sessions__linked_session_id__sessions__id');

  $$SessionsTableProcessedTableManager? get linkedSessionId {
    final $_column = $_itemColumn<int>('linked_session_id');
    if ($_column == null) return null;
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedSessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WatchesTable _watchIdTable(_$AppDatabase db) =>
      db.watches.createAlias('sessions__watch_id__watches__id');

  $$WatchesTableProcessedTableManager? get watchId {
    final $_column = $_itemColumn<int>('watch_id');
    if ($_column == null) return null;
    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PositionRecordsTable, List<PositionRecord>>
  _positionRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.positionRecords,
    aliasName: 'sessions__id__position_records__session_id',
  );

  $$PositionRecordsTableProcessedTableManager get positionRecordsRefs {
    final manager = $$PositionRecordsTableTableManager(
      $_db,
      $_db.positionRecords,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _positionRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExtraPhotosTable, List<ExtraPhoto>>
  _extraPhotosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.extraPhotos,
    aliasName: 'sessions__id__extra_photos__session_id',
  );

  $$ExtraPhotosTableProcessedTableManager get extraPhotosRefs {
    final manager = $$ExtraPhotosTableTableManager(
      $_db,
      $_db.extraPhotos,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_extraPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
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

  ColumnFilters<String> get watchName => $composableBuilder(
    column: $table.watchName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demagnetized => $composableBuilder(
    column: $table.demagnetized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodS => $composableBuilder(
    column: $table.periodS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get settleS => $composableBuilder(
    column: $table.settleS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fullUpdatesN => $composableBuilder(
    column: $table.fullUpdatesN,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get windAt => $composableBuilder(
    column: $table.windAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restMin => $composableBuilder(
    column: $table.restMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mountPhotoFile => $composableBuilder(
    column: $table.mountPhotoFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positionsOrder => $composableBuilder(
    column: $table.positionsOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentIndex => $composableBuilder(
    column: $table.currentIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restGraceS => $composableBuilder(
    column: $table.restGraceS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restExpireS => $composableBuilder(
    column: $table.restExpireS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posGraceS => $composableBuilder(
    column: $table.posGraceS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posExpireS => $composableBuilder(
    column: $table.posExpireS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get restDelayS => $composableBuilder(
    column: $table.restDelayS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get restStatus => $composableBuilder(
    column: $table.restStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get invalid => $composableBuilder(
    column: $table.invalid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invalidReason => $composableBuilder(
    column: $table.invalidReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosis => $composableBuilder(
    column: $table.diagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get placeShownAt => $composableBuilder(
    column: $table.placeShownAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get linkedSessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedSessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableFilterComposer get watchId {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> positionRecordsRefs(
    Expression<bool> Function($$PositionRecordsTableFilterComposer f) f,
  ) {
    final $$PositionRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positionRecords,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionRecordsTableFilterComposer(
            $db: $db,
            $table: $db.positionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> extraPhotosRefs(
    Expression<bool> Function($$ExtraPhotosTableFilterComposer f) f,
  ) {
    final $$ExtraPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extraPhotos,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtraPhotosTableFilterComposer(
            $db: $db,
            $table: $db.extraPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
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

  ColumnOrderings<String> get watchName => $composableBuilder(
    column: $table.watchName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demagnetized => $composableBuilder(
    column: $table.demagnetized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodS => $composableBuilder(
    column: $table.periodS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get settleS => $composableBuilder(
    column: $table.settleS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fullUpdatesN => $composableBuilder(
    column: $table.fullUpdatesN,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get windAt => $composableBuilder(
    column: $table.windAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restMin => $composableBuilder(
    column: $table.restMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mountPhotoFile => $composableBuilder(
    column: $table.mountPhotoFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positionsOrder => $composableBuilder(
    column: $table.positionsOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentIndex => $composableBuilder(
    column: $table.currentIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restGraceS => $composableBuilder(
    column: $table.restGraceS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restExpireS => $composableBuilder(
    column: $table.restExpireS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posGraceS => $composableBuilder(
    column: $table.posGraceS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posExpireS => $composableBuilder(
    column: $table.posExpireS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get restDelayS => $composableBuilder(
    column: $table.restDelayS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get restStatus => $composableBuilder(
    column: $table.restStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get invalid => $composableBuilder(
    column: $table.invalid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invalidReason => $composableBuilder(
    column: $table.invalidReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosis => $composableBuilder(
    column: $table.diagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get placeShownAt => $composableBuilder(
    column: $table.placeShownAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get linkedSessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedSessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableOrderingComposer get watchId {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get watchName =>
      $composableBuilder(column: $table.watchName, builder: (column) => column);

  GeneratedColumn<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get demagnetized => $composableBuilder(
    column: $table.demagnetized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get periodS =>
      $composableBuilder(column: $table.periodS, builder: (column) => column);

  GeneratedColumn<int> get settleS =>
      $composableBuilder(column: $table.settleS, builder: (column) => column);

  GeneratedColumn<int> get fullUpdatesN => $composableBuilder(
    column: $table.fullUpdatesN,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get windAt =>
      $composableBuilder(column: $table.windAt, builder: (column) => column);

  GeneratedColumn<int> get restMin =>
      $composableBuilder(column: $table.restMin, builder: (column) => column);

  GeneratedColumn<String> get mountPhotoFile => $composableBuilder(
    column: $table.mountPhotoFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get positionsOrder => $composableBuilder(
    column: $table.positionsOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get currentIndex => $composableBuilder(
    column: $table.currentIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restGraceS => $composableBuilder(
    column: $table.restGraceS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restExpireS => $composableBuilder(
    column: $table.restExpireS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get posGraceS =>
      $composableBuilder(column: $table.posGraceS, builder: (column) => column);

  GeneratedColumn<int> get posExpireS => $composableBuilder(
    column: $table.posExpireS,
    builder: (column) => column,
  );

  GeneratedColumn<double> get restDelayS => $composableBuilder(
    column: $table.restDelayS,
    builder: (column) => column,
  );

  GeneratedColumn<String> get restStatus => $composableBuilder(
    column: $table.restStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get invalid =>
      $composableBuilder(column: $table.invalid, builder: (column) => column);

  GeneratedColumn<String> get invalidReason => $composableBuilder(
    column: $table.invalidReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get diagnosis =>
      $composableBuilder(column: $table.diagnosis, builder: (column) => column);

  GeneratedColumn<DateTime> get placeShownAt => $composableBuilder(
    column: $table.placeShownAt,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get linkedSessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedSessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableAnnotationComposer get watchId {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> positionRecordsRefs<T extends Object>(
    Expression<T> Function($$PositionRecordsTableAnnotationComposer a) f,
  ) {
    final $$PositionRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positionRecords,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.positionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> extraPhotosRefs<T extends Object>(
    Expression<T> Function($$ExtraPhotosTableAnnotationComposer a) f,
  ) {
    final $$ExtraPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extraPhotos,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtraPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.extraPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool linkedSessionId,
            bool watchId,
            bool positionRecordsRefs,
            bool extraPhotosRefs,
          })
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> watchName = const Value.absent(),
                Value<int?> beatRateBph = const Value.absent(),
                Value<double?> liftAngleDeg = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<bool> demagnetized = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> periodS = const Value.absent(),
                Value<int> settleS = const Value.absent(),
                Value<int> fullUpdatesN = const Value.absent(),
                Value<DateTime?> windAt = const Value.absent(),
                Value<int> restMin = const Value.absent(),
                Value<String?> mountPhotoFile = const Value.absent(),
                Value<String> positionsOrder = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<int> currentIndex = const Value.absent(),
                Value<int?> linkedSessionId = const Value.absent(),
                Value<int> restGraceS = const Value.absent(),
                Value<int> restExpireS = const Value.absent(),
                Value<int> posGraceS = const Value.absent(),
                Value<int> posExpireS = const Value.absent(),
                Value<double?> restDelayS = const Value.absent(),
                Value<String> restStatus = const Value.absent(),
                Value<bool> invalid = const Value.absent(),
                Value<String> invalidReason = const Value.absent(),
                Value<int?> watchId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> diagnosis = const Value.absent(),
                Value<DateTime?> placeShownAt = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                watchName: watchName,
                beatRateBph: beatRateBph,
                liftAngleDeg: liftAngleDeg,
                temperatureC: temperatureC,
                demagnetized: demagnetized,
                notes: notes,
                periodS: periodS,
                settleS: settleS,
                fullUpdatesN: fullUpdatesN,
                windAt: windAt,
                restMin: restMin,
                mountPhotoFile: mountPhotoFile,
                positionsOrder: positionsOrder,
                appVersion: appVersion,
                createdAt: createdAt,
                stage: stage,
                currentIndex: currentIndex,
                linkedSessionId: linkedSessionId,
                restGraceS: restGraceS,
                restExpireS: restExpireS,
                posGraceS: posGraceS,
                posExpireS: posExpireS,
                restDelayS: restDelayS,
                restStatus: restStatus,
                invalid: invalid,
                invalidReason: invalidReason,
                watchId: watchId,
                kind: kind,
                diagnosis: diagnosis,
                placeShownAt: placeShownAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> watchName = const Value.absent(),
                Value<int?> beatRateBph = const Value.absent(),
                Value<double?> liftAngleDeg = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<bool> demagnetized = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required int periodS,
                required int settleS,
                required int fullUpdatesN,
                Value<DateTime?> windAt = const Value.absent(),
                required int restMin,
                Value<String?> mountPhotoFile = const Value.absent(),
                required String positionsOrder,
                required String appVersion,
                required DateTime createdAt,
                Value<String> stage = const Value.absent(),
                Value<int> currentIndex = const Value.absent(),
                Value<int?> linkedSessionId = const Value.absent(),
                Value<int> restGraceS = const Value.absent(),
                Value<int> restExpireS = const Value.absent(),
                Value<int> posGraceS = const Value.absent(),
                Value<int> posExpireS = const Value.absent(),
                Value<double?> restDelayS = const Value.absent(),
                Value<String> restStatus = const Value.absent(),
                Value<bool> invalid = const Value.absent(),
                Value<String> invalidReason = const Value.absent(),
                Value<int?> watchId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> diagnosis = const Value.absent(),
                Value<DateTime?> placeShownAt = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                watchName: watchName,
                beatRateBph: beatRateBph,
                liftAngleDeg: liftAngleDeg,
                temperatureC: temperatureC,
                demagnetized: demagnetized,
                notes: notes,
                periodS: periodS,
                settleS: settleS,
                fullUpdatesN: fullUpdatesN,
                windAt: windAt,
                restMin: restMin,
                mountPhotoFile: mountPhotoFile,
                positionsOrder: positionsOrder,
                appVersion: appVersion,
                createdAt: createdAt,
                stage: stage,
                currentIndex: currentIndex,
                linkedSessionId: linkedSessionId,
                restGraceS: restGraceS,
                restExpireS: restExpireS,
                posGraceS: posGraceS,
                posExpireS: posExpireS,
                restDelayS: restDelayS,
                restStatus: restStatus,
                invalid: invalid,
                invalidReason: invalidReason,
                watchId: watchId,
                kind: kind,
                diagnosis: diagnosis,
                placeShownAt: placeShownAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                linkedSessionId = false,
                watchId = false,
                positionRecordsRefs = false,
                extraPhotosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (positionRecordsRefs) db.positionRecords,
                    if (extraPhotosRefs) db.extraPhotos,
                  ],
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
                        if (linkedSessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.linkedSessionId,
                            referencedTable: $$SessionsTableReferences
                                ._linkedSessionIdTable(db),
                            referencedColumn: $$SessionsTableReferences
                                ._linkedSessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (watchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.watchId,
                            referencedTable: $$SessionsTableReferences
                                ._watchIdTable(db),
                            referencedColumn: $$SessionsTableReferences
                                ._watchIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (positionRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          PositionRecord,
                          $PositionRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._positionRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).positionRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (extraPhotosRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          ExtraPhoto,
                          $ExtraPhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._extraPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).extraPhotosRefs,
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

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({
        bool linkedSessionId,
        bool watchId,
        bool positionRecordsRefs,
        bool extraPhotosRefs,
      })
    >;
typedef $$PositionRecordsTableCreateCompanionBuilder =
    PositionRecordsCompanion Function({
      Value<int> id,
      required int sessionId,
      required int positionIndex,
      required String positionCode,
      Value<DateTime?> placedAt,
      Value<DateTime?> settleEndAt,
      Value<DateTime?> resetAt,
      Value<DateTime?> photoAt,
      Value<double?> secondsSinceWindAtReset,
      Value<double?> secondsSinceResetAtPhoto,
      Value<int?> nFullUpdatesBeforePhoto,
      Value<bool?> photoInWindow,
      Value<double?> rateSd,
      Value<double?> amplitudeDeg,
      Value<double?> beatErrorMs,
      Value<String?> photoFile,
      Value<String?> originalPhotoFile,
      Value<String> note,
      Value<double?> placeDelayS,
      Value<String> delayStatus,
    });
typedef $$PositionRecordsTableUpdateCompanionBuilder =
    PositionRecordsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int> positionIndex,
      Value<String> positionCode,
      Value<DateTime?> placedAt,
      Value<DateTime?> settleEndAt,
      Value<DateTime?> resetAt,
      Value<DateTime?> photoAt,
      Value<double?> secondsSinceWindAtReset,
      Value<double?> secondsSinceResetAtPhoto,
      Value<int?> nFullUpdatesBeforePhoto,
      Value<bool?> photoInWindow,
      Value<double?> rateSd,
      Value<double?> amplitudeDeg,
      Value<double?> beatErrorMs,
      Value<String?> photoFile,
      Value<String?> originalPhotoFile,
      Value<String> note,
      Value<double?> placeDelayS,
      Value<String> delayStatus,
    });

final class $$PositionRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PositionRecordsTable, PositionRecord> {
  $$PositionRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('position_records__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PositionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PositionRecordsTable> {
  $$PositionRecordsTableFilterComposer({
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

  ColumnFilters<int> get positionIndex => $composableBuilder(
    column: $table.positionIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positionCode => $composableBuilder(
    column: $table.positionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get placedAt => $composableBuilder(
    column: $table.placedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get settleEndAt => $composableBuilder(
    column: $table.settleEndAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resetAt => $composableBuilder(
    column: $table.resetAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get photoAt => $composableBuilder(
    column: $table.photoAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get secondsSinceWindAtReset => $composableBuilder(
    column: $table.secondsSinceWindAtReset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get secondsSinceResetAtPhoto => $composableBuilder(
    column: $table.secondsSinceResetAtPhoto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nFullUpdatesBeforePhoto => $composableBuilder(
    column: $table.nFullUpdatesBeforePhoto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get photoInWindow => $composableBuilder(
    column: $table.photoInWindow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rateSd => $composableBuilder(
    column: $table.rateSd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amplitudeDeg => $composableBuilder(
    column: $table.amplitudeDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get beatErrorMs => $composableBuilder(
    column: $table.beatErrorMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoFile => $composableBuilder(
    column: $table.photoFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalPhotoFile => $composableBuilder(
    column: $table.originalPhotoFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get placeDelayS => $composableBuilder(
    column: $table.placeDelayS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get delayStatus => $composableBuilder(
    column: $table.delayStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionRecordsTable> {
  $$PositionRecordsTableOrderingComposer({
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

  ColumnOrderings<int> get positionIndex => $composableBuilder(
    column: $table.positionIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positionCode => $composableBuilder(
    column: $table.positionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get placedAt => $composableBuilder(
    column: $table.placedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get settleEndAt => $composableBuilder(
    column: $table.settleEndAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resetAt => $composableBuilder(
    column: $table.resetAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get photoAt => $composableBuilder(
    column: $table.photoAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get secondsSinceWindAtReset => $composableBuilder(
    column: $table.secondsSinceWindAtReset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get secondsSinceResetAtPhoto => $composableBuilder(
    column: $table.secondsSinceResetAtPhoto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nFullUpdatesBeforePhoto => $composableBuilder(
    column: $table.nFullUpdatesBeforePhoto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get photoInWindow => $composableBuilder(
    column: $table.photoInWindow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rateSd => $composableBuilder(
    column: $table.rateSd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amplitudeDeg => $composableBuilder(
    column: $table.amplitudeDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get beatErrorMs => $composableBuilder(
    column: $table.beatErrorMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoFile => $composableBuilder(
    column: $table.photoFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalPhotoFile => $composableBuilder(
    column: $table.originalPhotoFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get placeDelayS => $composableBuilder(
    column: $table.placeDelayS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get delayStatus => $composableBuilder(
    column: $table.delayStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionRecordsTable> {
  $$PositionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get positionIndex => $composableBuilder(
    column: $table.positionIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get positionCode => $composableBuilder(
    column: $table.positionCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get placedAt =>
      $composableBuilder(column: $table.placedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get settleEndAt => $composableBuilder(
    column: $table.settleEndAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get resetAt =>
      $composableBuilder(column: $table.resetAt, builder: (column) => column);

  GeneratedColumn<DateTime> get photoAt =>
      $composableBuilder(column: $table.photoAt, builder: (column) => column);

  GeneratedColumn<double> get secondsSinceWindAtReset => $composableBuilder(
    column: $table.secondsSinceWindAtReset,
    builder: (column) => column,
  );

  GeneratedColumn<double> get secondsSinceResetAtPhoto => $composableBuilder(
    column: $table.secondsSinceResetAtPhoto,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nFullUpdatesBeforePhoto => $composableBuilder(
    column: $table.nFullUpdatesBeforePhoto,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get photoInWindow => $composableBuilder(
    column: $table.photoInWindow,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rateSd =>
      $composableBuilder(column: $table.rateSd, builder: (column) => column);

  GeneratedColumn<double> get amplitudeDeg => $composableBuilder(
    column: $table.amplitudeDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get beatErrorMs => $composableBuilder(
    column: $table.beatErrorMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoFile =>
      $composableBuilder(column: $table.photoFile, builder: (column) => column);

  GeneratedColumn<String> get originalPhotoFile => $composableBuilder(
    column: $table.originalPhotoFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get placeDelayS => $composableBuilder(
    column: $table.placeDelayS,
    builder: (column) => column,
  );

  GeneratedColumn<String> get delayStatus => $composableBuilder(
    column: $table.delayStatus,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionRecordsTable,
          PositionRecord,
          $$PositionRecordsTableFilterComposer,
          $$PositionRecordsTableOrderingComposer,
          $$PositionRecordsTableAnnotationComposer,
          $$PositionRecordsTableCreateCompanionBuilder,
          $$PositionRecordsTableUpdateCompanionBuilder,
          (PositionRecord, $$PositionRecordsTableReferences),
          PositionRecord,
          PrefetchHooks Function({bool sessionId})
        > {
  $$PositionRecordsTableTableManager(
    _$AppDatabase db,
    $PositionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> positionIndex = const Value.absent(),
                Value<String> positionCode = const Value.absent(),
                Value<DateTime?> placedAt = const Value.absent(),
                Value<DateTime?> settleEndAt = const Value.absent(),
                Value<DateTime?> resetAt = const Value.absent(),
                Value<DateTime?> photoAt = const Value.absent(),
                Value<double?> secondsSinceWindAtReset = const Value.absent(),
                Value<double?> secondsSinceResetAtPhoto = const Value.absent(),
                Value<int?> nFullUpdatesBeforePhoto = const Value.absent(),
                Value<bool?> photoInWindow = const Value.absent(),
                Value<double?> rateSd = const Value.absent(),
                Value<double?> amplitudeDeg = const Value.absent(),
                Value<double?> beatErrorMs = const Value.absent(),
                Value<String?> photoFile = const Value.absent(),
                Value<String?> originalPhotoFile = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<double?> placeDelayS = const Value.absent(),
                Value<String> delayStatus = const Value.absent(),
              }) => PositionRecordsCompanion(
                id: id,
                sessionId: sessionId,
                positionIndex: positionIndex,
                positionCode: positionCode,
                placedAt: placedAt,
                settleEndAt: settleEndAt,
                resetAt: resetAt,
                photoAt: photoAt,
                secondsSinceWindAtReset: secondsSinceWindAtReset,
                secondsSinceResetAtPhoto: secondsSinceResetAtPhoto,
                nFullUpdatesBeforePhoto: nFullUpdatesBeforePhoto,
                photoInWindow: photoInWindow,
                rateSd: rateSd,
                amplitudeDeg: amplitudeDeg,
                beatErrorMs: beatErrorMs,
                photoFile: photoFile,
                originalPhotoFile: originalPhotoFile,
                note: note,
                placeDelayS: placeDelayS,
                delayStatus: delayStatus,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required int positionIndex,
                required String positionCode,
                Value<DateTime?> placedAt = const Value.absent(),
                Value<DateTime?> settleEndAt = const Value.absent(),
                Value<DateTime?> resetAt = const Value.absent(),
                Value<DateTime?> photoAt = const Value.absent(),
                Value<double?> secondsSinceWindAtReset = const Value.absent(),
                Value<double?> secondsSinceResetAtPhoto = const Value.absent(),
                Value<int?> nFullUpdatesBeforePhoto = const Value.absent(),
                Value<bool?> photoInWindow = const Value.absent(),
                Value<double?> rateSd = const Value.absent(),
                Value<double?> amplitudeDeg = const Value.absent(),
                Value<double?> beatErrorMs = const Value.absent(),
                Value<String?> photoFile = const Value.absent(),
                Value<String?> originalPhotoFile = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<double?> placeDelayS = const Value.absent(),
                Value<String> delayStatus = const Value.absent(),
              }) => PositionRecordsCompanion.insert(
                id: id,
                sessionId: sessionId,
                positionIndex: positionIndex,
                positionCode: positionCode,
                placedAt: placedAt,
                settleEndAt: settleEndAt,
                resetAt: resetAt,
                photoAt: photoAt,
                secondsSinceWindAtReset: secondsSinceWindAtReset,
                secondsSinceResetAtPhoto: secondsSinceResetAtPhoto,
                nFullUpdatesBeforePhoto: nFullUpdatesBeforePhoto,
                photoInWindow: photoInWindow,
                rateSd: rateSd,
                amplitudeDeg: amplitudeDeg,
                beatErrorMs: beatErrorMs,
                photoFile: photoFile,
                originalPhotoFile: originalPhotoFile,
                note: note,
                placeDelayS: placeDelayS,
                delayStatus: delayStatus,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PositionRecordsTable, PositionRecord>(table),
                  $$PositionRecordsTableReferences(db, table, e),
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
                        referencedTable: $$PositionRecordsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$PositionRecordsTableReferences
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

typedef $$PositionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionRecordsTable,
      PositionRecord,
      $$PositionRecordsTableFilterComposer,
      $$PositionRecordsTableOrderingComposer,
      $$PositionRecordsTableAnnotationComposer,
      $$PositionRecordsTableCreateCompanionBuilder,
      $$PositionRecordsTableUpdateCompanionBuilder,
      (PositionRecord, $$PositionRecordsTableReferences),
      PositionRecord,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$ExtraPhotosTableCreateCompanionBuilder =
    ExtraPhotosCompanion Function({
      Value<int> id,
      required int sessionId,
      Value<int?> positionIndex,
      required String kind,
      required String file,
      Value<String?> originalFile,
      required DateTime takenAt,
    });
typedef $$ExtraPhotosTableUpdateCompanionBuilder =
    ExtraPhotosCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<int?> positionIndex,
      Value<String> kind,
      Value<String> file,
      Value<String?> originalFile,
      Value<DateTime> takenAt,
    });

final class $$ExtraPhotosTableReferences
    extends BaseReferences<_$AppDatabase, $ExtraPhotosTable, ExtraPhoto> {
  $$ExtraPhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('extra_photos__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExtraPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ExtraPhotosTable> {
  $$ExtraPhotosTableFilterComposer({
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

  ColumnFilters<int> get positionIndex => $composableBuilder(
    column: $table.positionIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFile => $composableBuilder(
    column: $table.originalFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtraPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ExtraPhotosTable> {
  $$ExtraPhotosTableOrderingComposer({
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

  ColumnOrderings<int> get positionIndex => $composableBuilder(
    column: $table.positionIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFile => $composableBuilder(
    column: $table.originalFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtraPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExtraPhotosTable> {
  $$ExtraPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get positionIndex => $composableBuilder(
    column: $table.positionIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<String> get originalFile => $composableBuilder(
    column: $table.originalFile,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtraPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExtraPhotosTable,
          ExtraPhoto,
          $$ExtraPhotosTableFilterComposer,
          $$ExtraPhotosTableOrderingComposer,
          $$ExtraPhotosTableAnnotationComposer,
          $$ExtraPhotosTableCreateCompanionBuilder,
          $$ExtraPhotosTableUpdateCompanionBuilder,
          (ExtraPhoto, $$ExtraPhotosTableReferences),
          ExtraPhoto,
          PrefetchHooks Function({bool sessionId})
        > {
  $$ExtraPhotosTableTableManager(_$AppDatabase db, $ExtraPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtraPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtraPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtraPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int?> positionIndex = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<String?> originalFile = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
              }) => ExtraPhotosCompanion(
                id: id,
                sessionId: sessionId,
                positionIndex: positionIndex,
                kind: kind,
                file: file,
                originalFile: originalFile,
                takenAt: takenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                Value<int?> positionIndex = const Value.absent(),
                required String kind,
                required String file,
                Value<String?> originalFile = const Value.absent(),
                required DateTime takenAt,
              }) => ExtraPhotosCompanion.insert(
                id: id,
                sessionId: sessionId,
                positionIndex: positionIndex,
                kind: kind,
                file: file,
                originalFile: originalFile,
                takenAt: takenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExtraPhotosTable, ExtraPhoto>(table),
                  $$ExtraPhotosTableReferences(db, table, e),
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
                        referencedTable: $$ExtraPhotosTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$ExtraPhotosTableReferences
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

typedef $$ExtraPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExtraPhotosTable,
      ExtraPhoto,
      $$ExtraPhotosTableFilterComposer,
      $$ExtraPhotosTableOrderingComposer,
      $$ExtraPhotosTableAnnotationComposer,
      $$ExtraPhotosTableCreateCompanionBuilder,
      $$ExtraPhotosTableUpdateCompanionBuilder,
      (ExtraPhoto, $$ExtraPhotosTableReferences),
      ExtraPhoto,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$WatchDefaultsTableCreateCompanionBuilder =
    WatchDefaultsCompanion Function({
      required String watchName,
      Value<int?> beatRateBph,
      Value<double?> liftAngleDeg,
      Value<String?> positionsJson,
      Value<String> notes,
      Value<int> rowid,
    });
typedef $$WatchDefaultsTableUpdateCompanionBuilder =
    WatchDefaultsCompanion Function({
      Value<String> watchName,
      Value<int?> beatRateBph,
      Value<double?> liftAngleDeg,
      Value<String?> positionsJson,
      Value<String> notes,
      Value<int> rowid,
    });

class $$WatchDefaultsTableFilterComposer
    extends Composer<_$AppDatabase, $WatchDefaultsTable> {
  $$WatchDefaultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get watchName => $composableBuilder(
    column: $table.watchName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positionsJson => $composableBuilder(
    column: $table.positionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchDefaultsTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchDefaultsTable> {
  $$WatchDefaultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get watchName => $composableBuilder(
    column: $table.watchName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positionsJson => $composableBuilder(
    column: $table.positionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchDefaultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchDefaultsTable> {
  $$WatchDefaultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get watchName =>
      $composableBuilder(column: $table.watchName, builder: (column) => column);

  GeneratedColumn<int> get beatRateBph => $composableBuilder(
    column: $table.beatRateBph,
    builder: (column) => column,
  );

  GeneratedColumn<double> get liftAngleDeg => $composableBuilder(
    column: $table.liftAngleDeg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get positionsJson => $composableBuilder(
    column: $table.positionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$WatchDefaultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchDefaultsTable,
          WatchDefault,
          $$WatchDefaultsTableFilterComposer,
          $$WatchDefaultsTableOrderingComposer,
          $$WatchDefaultsTableAnnotationComposer,
          $$WatchDefaultsTableCreateCompanionBuilder,
          $$WatchDefaultsTableUpdateCompanionBuilder,
          (
            WatchDefault,
            BaseReferences<_$AppDatabase, $WatchDefaultsTable, WatchDefault>,
          ),
          WatchDefault,
          PrefetchHooks Function()
        > {
  $$WatchDefaultsTableTableManager(_$AppDatabase db, $WatchDefaultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchDefaultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchDefaultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchDefaultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> watchName = const Value.absent(),
                Value<int?> beatRateBph = const Value.absent(),
                Value<double?> liftAngleDeg = const Value.absent(),
                Value<String?> positionsJson = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchDefaultsCompanion(
                watchName: watchName,
                beatRateBph: beatRateBph,
                liftAngleDeg: liftAngleDeg,
                positionsJson: positionsJson,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String watchName,
                Value<int?> beatRateBph = const Value.absent(),
                Value<double?> liftAngleDeg = const Value.absent(),
                Value<String?> positionsJson = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchDefaultsCompanion.insert(
                watchName: watchName,
                beatRateBph: beatRateBph,
                liftAngleDeg: liftAngleDeg,
                positionsJson: positionsJson,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchDefaultsTable, WatchDefault>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WatchDefaultsTable,
                    WatchDefault
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchDefaultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchDefaultsTable,
      WatchDefault,
      $$WatchDefaultsTableFilterComposer,
      $$WatchDefaultsTableOrderingComposer,
      $$WatchDefaultsTableAnnotationComposer,
      $$WatchDefaultsTableCreateCompanionBuilder,
      $$WatchDefaultsTableUpdateCompanionBuilder,
      (
        WatchDefault,
        BaseReferences<_$AppDatabase, $WatchDefaultsTable, WatchDefault>,
      ),
      WatchDefault,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WatchesTableTableManager get watches =>
      $$WatchesTableTableManager(_db, _db.watches);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$PositionRecordsTableTableManager get positionRecords =>
      $$PositionRecordsTableTableManager(_db, _db.positionRecords);
  $$ExtraPhotosTableTableManager get extraPhotos =>
      $$ExtraPhotosTableTableManager(_db, _db.extraPhotos);
  $$WatchDefaultsTableTableManager get watchDefaults =>
      $$WatchDefaultsTableTableManager(_db, _db.watchDefaults);
}
