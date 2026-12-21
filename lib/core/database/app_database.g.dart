// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PeriodsTableTable extends PeriodsTable
    with TableInfo<$PeriodsTableTable, PeriodsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _weekCountMeta = const VerificationMeta(
    'weekCount',
  );
  @override
  late final GeneratedColumn<int> weekCount = GeneratedColumn<int>(
    'week_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _laundryDaysMeta = const VerificationMeta(
    'laundryDays',
  );
  @override
  late final GeneratedColumn<String> laundryDays = GeneratedColumn<String>(
    'laundry_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('3,7'),
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costPerKgMeta = const VerificationMeta(
    'costPerKg',
  );
  @override
  late final GeneratedColumn<double> costPerKg = GeneratedColumn<double>(
    'cost_per_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(18.0),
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
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startDate,
    endDate,
    weekCount,
    laundryDays,
    city,
    lat,
    lon,
    costPerKg,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeriodsTableData> instance, {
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
    if (data.containsKey('week_count')) {
      context.handle(
        _weekCountMeta,
        weekCount.isAcceptableOrUnknown(data['week_count']!, _weekCountMeta),
      );
    }
    if (data.containsKey('laundry_days')) {
      context.handle(
        _laundryDaysMeta,
        laundryDays.isAcceptableOrUnknown(
          data['laundry_days']!,
          _laundryDaysMeta,
        ),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('cost_per_kg')) {
      context.handle(
        _costPerKgMeta,
        costPerKg.isAcceptableOrUnknown(data['cost_per_kg']!, _costPerKgMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeriodsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      weekCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_count'],
      )!,
      laundryDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}laundry_days'],
      )!,
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      costPerKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost_per_kg'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $PeriodsTableTable createAlias(String alias) {
    return $PeriodsTableTable(attachedDatabase, alias);
  }
}

class PeriodsTableData extends DataClass
    implements Insertable<PeriodsTableData> {
  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final int weekCount;
  final String laundryDays;
  final String city;
  final double? lat;
  final double? lon;
  final double costPerKg;
  final bool isActive;
  const PeriodsTableData({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.weekCount,
    required this.laundryDays,
    required this.city,
    this.lat,
    this.lon,
    required this.costPerKg,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['week_count'] = Variable<int>(weekCount);
    map['laundry_days'] = Variable<String>(laundryDays);
    map['city'] = Variable<String>(city);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    map['cost_per_kg'] = Variable<double>(costPerKg);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  PeriodsTableCompanion toCompanion(bool nullToAbsent) {
    return PeriodsTableCompanion(
      id: Value(id),
      name: Value(name),
      startDate: Value(startDate),
      endDate: Value(endDate),
      weekCount: Value(weekCount),
      laundryDays: Value(laundryDays),
      city: Value(city),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      costPerKg: Value(costPerKg),
      isActive: Value(isActive),
    );
  }

  factory PeriodsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodsTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      weekCount: serializer.fromJson<int>(json['weekCount']),
      laundryDays: serializer.fromJson<String>(json['laundryDays']),
      city: serializer.fromJson<String>(json['city']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      costPerKg: serializer.fromJson<double>(json['costPerKg']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'weekCount': serializer.toJson<int>(weekCount),
      'laundryDays': serializer.toJson<String>(laundryDays),
      'city': serializer.toJson<String>(city),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'costPerKg': serializer.toJson<double>(costPerKg),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  PeriodsTableData copyWith({
    int? id,
    String? name,
    String? startDate,
    String? endDate,
    int? weekCount,
    String? laundryDays,
    String? city,
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    double? costPerKg,
    bool? isActive,
  }) => PeriodsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    weekCount: weekCount ?? this.weekCount,
    laundryDays: laundryDays ?? this.laundryDays,
    city: city ?? this.city,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    costPerKg: costPerKg ?? this.costPerKg,
    isActive: isActive ?? this.isActive,
  );
  PeriodsTableData copyWithCompanion(PeriodsTableCompanion data) {
    return PeriodsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      weekCount: data.weekCount.present ? data.weekCount.value : this.weekCount,
      laundryDays: data.laundryDays.present
          ? data.laundryDays.value
          : this.laundryDays,
      city: data.city.present ? data.city.value : this.city,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      costPerKg: data.costPerKg.present ? data.costPerKg.value : this.costPerKg,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('weekCount: $weekCount, ')
          ..write('laundryDays: $laundryDays, ')
          ..write('city: $city, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('costPerKg: $costPerKg, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    startDate,
    endDate,
    weekCount,
    laundryDays,
    city,
    lat,
    lon,
    costPerKg,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.weekCount == this.weekCount &&
          other.laundryDays == this.laundryDays &&
          other.city == this.city &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.costPerKg == this.costPerKg &&
          other.isActive == this.isActive);
}

class PeriodsTableCompanion extends UpdateCompanion<PeriodsTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<int> weekCount;
  final Value<String> laundryDays;
  final Value<String> city;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<double> costPerKg;
  final Value<bool> isActive;
  const PeriodsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.weekCount = const Value.absent(),
    this.laundryDays = const Value.absent(),
    this.city = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.costPerKg = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  PeriodsTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String startDate,
    required String endDate,
    this.weekCount = const Value.absent(),
    this.laundryDays = const Value.absent(),
    this.city = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.costPerKg = const Value.absent(),
    this.isActive = const Value.absent(),
  }) : name = Value(name),
       startDate = Value(startDate),
       endDate = Value(endDate);
  static Insertable<PeriodsTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<int>? weekCount,
    Expression<String>? laundryDays,
    Expression<String>? city,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<double>? costPerKg,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (weekCount != null) 'week_count': weekCount,
      if (laundryDays != null) 'laundry_days': laundryDays,
      if (city != null) 'city': city,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (costPerKg != null) 'cost_per_kg': costPerKg,
      if (isActive != null) 'is_active': isActive,
    });
  }

  PeriodsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<int>? weekCount,
    Value<String>? laundryDays,
    Value<String>? city,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<double>? costPerKg,
    Value<bool>? isActive,
  }) {
    return PeriodsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      weekCount: weekCount ?? this.weekCount,
      laundryDays: laundryDays ?? this.laundryDays,
      city: city ?? this.city,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      costPerKg: costPerKg ?? this.costPerKg,
      isActive: isActive ?? this.isActive,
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
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (weekCount.present) {
      map['week_count'] = Variable<int>(weekCount.value);
    }
    if (laundryDays.present) {
      map['laundry_days'] = Variable<String>(laundryDays.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (costPerKg.present) {
      map['cost_per_kg'] = Variable<double>(costPerKg.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('weekCount: $weekCount, ')
          ..write('laundryDays: $laundryDays, ')
          ..write('city: $city, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('costPerKg: $costPerKg, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $GarmentsTableTable extends GarmentsTable
    with TableInfo<$GarmentsTableTable, GarmentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GarmentsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _color2Meta = const VerificationMeta('color2');
  @override
  late final GeneratedColumn<String> color2 = GeneratedColumn<String>(
    'color2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('solido'),
  );
  static const VerificationMeta _maxUsesMeta = const VerificationMeta(
    'maxUses',
  );
  @override
  late final GeneratedColumn<int> maxUses = GeneratedColumn<int>(
    'max_uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('disponible'),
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
  static const VerificationMeta _deliveredOnMeta = const VerificationMeta(
    'deliveredOn',
  );
  @override
  late final GeneratedColumn<String> deliveredOn = GeneratedColumn<String>(
    'delivered_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _returnOnMeta = const VerificationMeta(
    'returnOn',
  );
  @override
  late final GeneratedColumn<String> returnOn = GeneratedColumn<String>(
    'return_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _designMapMeta = const VerificationMeta(
    'designMap',
  );
  @override
  late final GeneratedColumn<String> designMap = GeneratedColumn<String>(
    'design_map',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    category,
    color,
    color2,
    pattern,
    maxUses,
    uses,
    status,
    note,
    deliveredOn,
    returnOn,
    photoPath,
    designMap,
    isActive,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'garments';
  @override
  VerificationContext validateIntegrity(
    Insertable<GarmentsTableData> instance, {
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
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('color2')) {
      context.handle(
        _color2Meta,
        color2.isAcceptableOrUnknown(data['color2']!, _color2Meta),
      );
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    }
    if (data.containsKey('max_uses')) {
      context.handle(
        _maxUsesMeta,
        maxUses.isAcceptableOrUnknown(data['max_uses']!, _maxUsesMeta),
      );
    }
    if (data.containsKey('uses')) {
      context.handle(
        _usesMeta,
        uses.isAcceptableOrUnknown(data['uses']!, _usesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('delivered_on')) {
      context.handle(
        _deliveredOnMeta,
        deliveredOn.isAcceptableOrUnknown(
          data['delivered_on']!,
          _deliveredOnMeta,
        ),
      );
    }
    if (data.containsKey('return_on')) {
      context.handle(
        _returnOnMeta,
        returnOn.isAcceptableOrUnknown(data['return_on']!, _returnOnMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('design_map')) {
      context.handle(
        _designMapMeta,
        designMap.isAcceptableOrUnknown(data['design_map']!, _designMapMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GarmentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GarmentsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      color2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color2'],
      ),
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      maxUses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_uses'],
      )!,
      uses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uses'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      deliveredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivered_on'],
      ),
      returnOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_on'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      designMap: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}design_map'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $GarmentsTableTable createAlias(String alias) {
    return $GarmentsTableTable(attachedDatabase, alias);
  }
}

class GarmentsTableData extends DataClass
    implements Insertable<GarmentsTableData> {
  final int id;
  final String name;
  final String kind;
  final String category;
  final String color;
  final String? color2;
  final String pattern;
  final int maxUses;
  final int uses;
  final String status;
  final String note;
  final String? deliveredOn;
  final String? returnOn;
  final String? photoPath;
  final String? designMap;
  final bool isActive;
  final int sort;
  const GarmentsTableData({
    required this.id,
    required this.name,
    required this.kind,
    required this.category,
    required this.color,
    this.color2,
    required this.pattern,
    required this.maxUses,
    required this.uses,
    required this.status,
    required this.note,
    this.deliveredOn,
    this.returnOn,
    this.photoPath,
    this.designMap,
    required this.isActive,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['category'] = Variable<String>(category);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || color2 != null) {
      map['color2'] = Variable<String>(color2);
    }
    map['pattern'] = Variable<String>(pattern);
    map['max_uses'] = Variable<int>(maxUses);
    map['uses'] = Variable<int>(uses);
    map['status'] = Variable<String>(status);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || deliveredOn != null) {
      map['delivered_on'] = Variable<String>(deliveredOn);
    }
    if (!nullToAbsent || returnOn != null) {
      map['return_on'] = Variable<String>(returnOn);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || designMap != null) {
      map['design_map'] = Variable<String>(designMap);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  GarmentsTableCompanion toCompanion(bool nullToAbsent) {
    return GarmentsTableCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      category: Value(category),
      color: Value(color),
      color2: color2 == null && nullToAbsent
          ? const Value.absent()
          : Value(color2),
      pattern: Value(pattern),
      maxUses: Value(maxUses),
      uses: Value(uses),
      status: Value(status),
      note: Value(note),
      deliveredOn: deliveredOn == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredOn),
      returnOn: returnOn == null && nullToAbsent
          ? const Value.absent()
          : Value(returnOn),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      designMap: designMap == null && nullToAbsent
          ? const Value.absent()
          : Value(designMap),
      isActive: Value(isActive),
      sort: Value(sort),
    );
  }

  factory GarmentsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GarmentsTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      category: serializer.fromJson<String>(json['category']),
      color: serializer.fromJson<String>(json['color']),
      color2: serializer.fromJson<String?>(json['color2']),
      pattern: serializer.fromJson<String>(json['pattern']),
      maxUses: serializer.fromJson<int>(json['maxUses']),
      uses: serializer.fromJson<int>(json['uses']),
      status: serializer.fromJson<String>(json['status']),
      note: serializer.fromJson<String>(json['note']),
      deliveredOn: serializer.fromJson<String?>(json['deliveredOn']),
      returnOn: serializer.fromJson<String?>(json['returnOn']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      designMap: serializer.fromJson<String?>(json['designMap']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'category': serializer.toJson<String>(category),
      'color': serializer.toJson<String>(color),
      'color2': serializer.toJson<String?>(color2),
      'pattern': serializer.toJson<String>(pattern),
      'maxUses': serializer.toJson<int>(maxUses),
      'uses': serializer.toJson<int>(uses),
      'status': serializer.toJson<String>(status),
      'note': serializer.toJson<String>(note),
      'deliveredOn': serializer.toJson<String?>(deliveredOn),
      'returnOn': serializer.toJson<String?>(returnOn),
      'photoPath': serializer.toJson<String?>(photoPath),
      'designMap': serializer.toJson<String?>(designMap),
      'isActive': serializer.toJson<bool>(isActive),
      'sort': serializer.toJson<int>(sort),
    };
  }

  GarmentsTableData copyWith({
    int? id,
    String? name,
    String? kind,
    String? category,
    String? color,
    Value<String?> color2 = const Value.absent(),
    String? pattern,
    int? maxUses,
    int? uses,
    String? status,
    String? note,
    Value<String?> deliveredOn = const Value.absent(),
    Value<String?> returnOn = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> designMap = const Value.absent(),
    bool? isActive,
    int? sort,
  }) => GarmentsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    category: category ?? this.category,
    color: color ?? this.color,
    color2: color2.present ? color2.value : this.color2,
    pattern: pattern ?? this.pattern,
    maxUses: maxUses ?? this.maxUses,
    uses: uses ?? this.uses,
    status: status ?? this.status,
    note: note ?? this.note,
    deliveredOn: deliveredOn.present ? deliveredOn.value : this.deliveredOn,
    returnOn: returnOn.present ? returnOn.value : this.returnOn,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    designMap: designMap.present ? designMap.value : this.designMap,
    isActive: isActive ?? this.isActive,
    sort: sort ?? this.sort,
  );
  GarmentsTableData copyWithCompanion(GarmentsTableCompanion data) {
    return GarmentsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      category: data.category.present ? data.category.value : this.category,
      color: data.color.present ? data.color.value : this.color,
      color2: data.color2.present ? data.color2.value : this.color2,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      maxUses: data.maxUses.present ? data.maxUses.value : this.maxUses,
      uses: data.uses.present ? data.uses.value : this.uses,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      deliveredOn: data.deliveredOn.present
          ? data.deliveredOn.value
          : this.deliveredOn,
      returnOn: data.returnOn.present ? data.returnOn.value : this.returnOn,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      designMap: data.designMap.present ? data.designMap.value : this.designMap,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GarmentsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('category: $category, ')
          ..write('color: $color, ')
          ..write('color2: $color2, ')
          ..write('pattern: $pattern, ')
          ..write('maxUses: $maxUses, ')
          ..write('uses: $uses, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('deliveredOn: $deliveredOn, ')
          ..write('returnOn: $returnOn, ')
          ..write('photoPath: $photoPath, ')
          ..write('designMap: $designMap, ')
          ..write('isActive: $isActive, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    category,
    color,
    color2,
    pattern,
    maxUses,
    uses,
    status,
    note,
    deliveredOn,
    returnOn,
    photoPath,
    designMap,
    isActive,
    sort,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GarmentsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.category == this.category &&
          other.color == this.color &&
          other.color2 == this.color2 &&
          other.pattern == this.pattern &&
          other.maxUses == this.maxUses &&
          other.uses == this.uses &&
          other.status == this.status &&
          other.note == this.note &&
          other.deliveredOn == this.deliveredOn &&
          other.returnOn == this.returnOn &&
          other.photoPath == this.photoPath &&
          other.designMap == this.designMap &&
          other.isActive == this.isActive &&
          other.sort == this.sort);
}

class GarmentsTableCompanion extends UpdateCompanion<GarmentsTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> category;
  final Value<String> color;
  final Value<String?> color2;
  final Value<String> pattern;
  final Value<int> maxUses;
  final Value<int> uses;
  final Value<String> status;
  final Value<String> note;
  final Value<String?> deliveredOn;
  final Value<String?> returnOn;
  final Value<String?> photoPath;
  final Value<String?> designMap;
  final Value<bool> isActive;
  final Value<int> sort;
  const GarmentsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.category = const Value.absent(),
    this.color = const Value.absent(),
    this.color2 = const Value.absent(),
    this.pattern = const Value.absent(),
    this.maxUses = const Value.absent(),
    this.uses = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.deliveredOn = const Value.absent(),
    this.returnOn = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.designMap = const Value.absent(),
    this.isActive = const Value.absent(),
    this.sort = const Value.absent(),
  });
  GarmentsTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String kind,
    required String category,
    required String color,
    this.color2 = const Value.absent(),
    this.pattern = const Value.absent(),
    this.maxUses = const Value.absent(),
    this.uses = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.deliveredOn = const Value.absent(),
    this.returnOn = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.designMap = const Value.absent(),
    this.isActive = const Value.absent(),
    this.sort = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind),
       category = Value(category),
       color = Value(color);
  static Insertable<GarmentsTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? category,
    Expression<String>? color,
    Expression<String>? color2,
    Expression<String>? pattern,
    Expression<int>? maxUses,
    Expression<int>? uses,
    Expression<String>? status,
    Expression<String>? note,
    Expression<String>? deliveredOn,
    Expression<String>? returnOn,
    Expression<String>? photoPath,
    Expression<String>? designMap,
    Expression<bool>? isActive,
    Expression<int>? sort,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (category != null) 'category': category,
      if (color != null) 'color': color,
      if (color2 != null) 'color2': color2,
      if (pattern != null) 'pattern': pattern,
      if (maxUses != null) 'max_uses': maxUses,
      if (uses != null) 'uses': uses,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (deliveredOn != null) 'delivered_on': deliveredOn,
      if (returnOn != null) 'return_on': returnOn,
      if (photoPath != null) 'photo_path': photoPath,
      if (designMap != null) 'design_map': designMap,
      if (isActive != null) 'is_active': isActive,
      if (sort != null) 'sort': sort,
    });
  }

  GarmentsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? category,
    Value<String>? color,
    Value<String?>? color2,
    Value<String>? pattern,
    Value<int>? maxUses,
    Value<int>? uses,
    Value<String>? status,
    Value<String>? note,
    Value<String?>? deliveredOn,
    Value<String?>? returnOn,
    Value<String?>? photoPath,
    Value<String?>? designMap,
    Value<bool>? isActive,
    Value<int>? sort,
  }) {
    return GarmentsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      category: category ?? this.category,
      color: color ?? this.color,
      color2: color2 ?? this.color2,
      pattern: pattern ?? this.pattern,
      maxUses: maxUses ?? this.maxUses,
      uses: uses ?? this.uses,
      status: status ?? this.status,
      note: note ?? this.note,
      deliveredOn: deliveredOn ?? this.deliveredOn,
      returnOn: returnOn ?? this.returnOn,
      photoPath: photoPath ?? this.photoPath,
      designMap: designMap ?? this.designMap,
      isActive: isActive ?? this.isActive,
      sort: sort ?? this.sort,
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
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (color2.present) {
      map['color2'] = Variable<String>(color2.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (maxUses.present) {
      map['max_uses'] = Variable<int>(maxUses.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (deliveredOn.present) {
      map['delivered_on'] = Variable<String>(deliveredOn.value);
    }
    if (returnOn.present) {
      map['return_on'] = Variable<String>(returnOn.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (designMap.present) {
      map['design_map'] = Variable<String>(designMap.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GarmentsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('category: $category, ')
          ..write('color: $color, ')
          ..write('color2: $color2, ')
          ..write('pattern: $pattern, ')
          ..write('maxUses: $maxUses, ')
          ..write('uses: $uses, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('deliveredOn: $deliveredOn, ')
          ..write('returnOn: $returnOn, ')
          ..write('photoPath: $photoPath, ')
          ..write('designMap: $designMap, ')
          ..write('isActive: $isActive, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }
}

class $PlanSlotsTableTable extends PlanSlotsTable
    with TableInfo<$PlanSlotsTableTable, PlanSlotsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanSlotsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<int> periodId = GeneratedColumn<int>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weekMeta = const VerificationMeta('week');
  @override
  late final GeneratedColumn<int> week = GeneratedColumn<int>(
    'week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _momentMeta = const VerificationMeta('moment');
  @override
  late final GeneratedColumn<String> moment = GeneratedColumn<String>(
    'moment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<int> garmentId = GeneratedColumn<int>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _optionalMeta = const VerificationMeta(
    'optional',
  );
  @override
  late final GeneratedColumn<int> optional = GeneratedColumn<int>(
    'optional',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodId,
    week,
    weekday,
    moment,
    garmentId,
    sort,
    optional,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanSlotsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    }
    if (data.containsKey('week')) {
      context.handle(
        _weekMeta,
        week.isAcceptableOrUnknown(data['week']!, _weekMeta),
      );
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('moment')) {
      context.handle(
        _momentMeta,
        moment.isAcceptableOrUnknown(data['moment']!, _momentMeta),
      );
    } else if (isInserting) {
      context.missing(_momentMeta);
    }
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('optional')) {
      context.handle(
        _optionalMeta,
        optional.isAcceptableOrUnknown(data['optional']!, _optionalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanSlotsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanSlotsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_id'],
      )!,
      week: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      moment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moment'],
      )!,
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}garment_id'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      optional: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}optional'],
      )!,
    );
  }

  @override
  $PlanSlotsTableTable createAlias(String alias) {
    return $PlanSlotsTableTable(attachedDatabase, alias);
  }
}

class PlanSlotsTableData extends DataClass
    implements Insertable<PlanSlotsTableData> {
  final int id;
  final int periodId;
  final int week;
  final int weekday;
  final String moment;
  final int garmentId;
  final int sort;
  final int optional;
  const PlanSlotsTableData({
    required this.id,
    required this.periodId,
    required this.week,
    required this.weekday,
    required this.moment,
    required this.garmentId,
    required this.sort,
    required this.optional,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['period_id'] = Variable<int>(periodId);
    map['week'] = Variable<int>(week);
    map['weekday'] = Variable<int>(weekday);
    map['moment'] = Variable<String>(moment);
    map['garment_id'] = Variable<int>(garmentId);
    map['sort'] = Variable<int>(sort);
    map['optional'] = Variable<int>(optional);
    return map;
  }

  PlanSlotsTableCompanion toCompanion(bool nullToAbsent) {
    return PlanSlotsTableCompanion(
      id: Value(id),
      periodId: Value(periodId),
      week: Value(week),
      weekday: Value(weekday),
      moment: Value(moment),
      garmentId: Value(garmentId),
      sort: Value(sort),
      optional: Value(optional),
    );
  }

  factory PlanSlotsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanSlotsTableData(
      id: serializer.fromJson<int>(json['id']),
      periodId: serializer.fromJson<int>(json['periodId']),
      week: serializer.fromJson<int>(json['week']),
      weekday: serializer.fromJson<int>(json['weekday']),
      moment: serializer.fromJson<String>(json['moment']),
      garmentId: serializer.fromJson<int>(json['garmentId']),
      sort: serializer.fromJson<int>(json['sort']),
      optional: serializer.fromJson<int>(json['optional']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'periodId': serializer.toJson<int>(periodId),
      'week': serializer.toJson<int>(week),
      'weekday': serializer.toJson<int>(weekday),
      'moment': serializer.toJson<String>(moment),
      'garmentId': serializer.toJson<int>(garmentId),
      'sort': serializer.toJson<int>(sort),
      'optional': serializer.toJson<int>(optional),
    };
  }

  PlanSlotsTableData copyWith({
    int? id,
    int? periodId,
    int? week,
    int? weekday,
    String? moment,
    int? garmentId,
    int? sort,
    int? optional,
  }) => PlanSlotsTableData(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    week: week ?? this.week,
    weekday: weekday ?? this.weekday,
    moment: moment ?? this.moment,
    garmentId: garmentId ?? this.garmentId,
    sort: sort ?? this.sort,
    optional: optional ?? this.optional,
  );
  PlanSlotsTableData copyWithCompanion(PlanSlotsTableCompanion data) {
    return PlanSlotsTableData(
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      week: data.week.present ? data.week.value : this.week,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      moment: data.moment.present ? data.moment.value : this.moment,
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      sort: data.sort.present ? data.sort.value : this.sort,
      optional: data.optional.present ? data.optional.value : this.optional,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanSlotsTableData(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('week: $week, ')
          ..write('weekday: $weekday, ')
          ..write('moment: $moment, ')
          ..write('garmentId: $garmentId, ')
          ..write('sort: $sort, ')
          ..write('optional: $optional')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodId,
    week,
    weekday,
    moment,
    garmentId,
    sort,
    optional,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanSlotsTableData &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.week == this.week &&
          other.weekday == this.weekday &&
          other.moment == this.moment &&
          other.garmentId == this.garmentId &&
          other.sort == this.sort &&
          other.optional == this.optional);
}

class PlanSlotsTableCompanion extends UpdateCompanion<PlanSlotsTableData> {
  final Value<int> id;
  final Value<int> periodId;
  final Value<int> week;
  final Value<int> weekday;
  final Value<String> moment;
  final Value<int> garmentId;
  final Value<int> sort;
  final Value<int> optional;
  const PlanSlotsTableCompanion({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.week = const Value.absent(),
    this.weekday = const Value.absent(),
    this.moment = const Value.absent(),
    this.garmentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.optional = const Value.absent(),
  });
  PlanSlotsTableCompanion.insert({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.week = const Value.absent(),
    required int weekday,
    required String moment,
    required int garmentId,
    this.sort = const Value.absent(),
    this.optional = const Value.absent(),
  }) : weekday = Value(weekday),
       moment = Value(moment),
       garmentId = Value(garmentId);
  static Insertable<PlanSlotsTableData> custom({
    Expression<int>? id,
    Expression<int>? periodId,
    Expression<int>? week,
    Expression<int>? weekday,
    Expression<String>? moment,
    Expression<int>? garmentId,
    Expression<int>? sort,
    Expression<int>? optional,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (week != null) 'week': week,
      if (weekday != null) 'weekday': weekday,
      if (moment != null) 'moment': moment,
      if (garmentId != null) 'garment_id': garmentId,
      if (sort != null) 'sort': sort,
      if (optional != null) 'optional': optional,
    });
  }

  PlanSlotsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? periodId,
    Value<int>? week,
    Value<int>? weekday,
    Value<String>? moment,
    Value<int>? garmentId,
    Value<int>? sort,
    Value<int>? optional,
  }) {
    return PlanSlotsTableCompanion(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      week: week ?? this.week,
      weekday: weekday ?? this.weekday,
      moment: moment ?? this.moment,
      garmentId: garmentId ?? this.garmentId,
      sort: sort ?? this.sort,
      optional: optional ?? this.optional,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<int>(periodId.value);
    }
    if (week.present) {
      map['week'] = Variable<int>(week.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (moment.present) {
      map['moment'] = Variable<String>(moment.value);
    }
    if (garmentId.present) {
      map['garment_id'] = Variable<int>(garmentId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (optional.present) {
      map['optional'] = Variable<int>(optional.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanSlotsTableCompanion(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('week: $week, ')
          ..write('weekday: $weekday, ')
          ..write('moment: $moment, ')
          ..write('garmentId: $garmentId, ')
          ..write('sort: $sort, ')
          ..write('optional: $optional')
          ..write(')'))
        .toString();
  }
}

class $WearMarksTableTable extends WearMarksTable
    with TableInfo<$WearMarksTableTable, WearMarksTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WearMarksTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _momentMeta = const VerificationMeta('moment');
  @override
  late final GeneratedColumn<String> moment = GeneratedColumn<String>(
    'moment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _garmentIdsMeta = const VerificationMeta(
    'garmentIds',
  );
  @override
  late final GeneratedColumn<String> garmentIds = GeneratedColumn<String>(
    'garment_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, moment, garmentIds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wear_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<WearMarksTableData> instance, {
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
    if (data.containsKey('moment')) {
      context.handle(
        _momentMeta,
        moment.isAcceptableOrUnknown(data['moment']!, _momentMeta),
      );
    } else if (isInserting) {
      context.missing(_momentMeta);
    }
    if (data.containsKey('garment_ids')) {
      context.handle(
        _garmentIdsMeta,
        garmentIds.isAcceptableOrUnknown(data['garment_ids']!, _garmentIdsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WearMarksTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WearMarksTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      moment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moment'],
      )!,
      garmentIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_ids'],
      )!,
    );
  }

  @override
  $WearMarksTableTable createAlias(String alias) {
    return $WearMarksTableTable(attachedDatabase, alias);
  }
}

class WearMarksTableData extends DataClass
    implements Insertable<WearMarksTableData> {
  final int id;
  final String date;
  final String moment;
  final String garmentIds;
  const WearMarksTableData({
    required this.id,
    required this.date,
    required this.moment,
    required this.garmentIds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['moment'] = Variable<String>(moment);
    map['garment_ids'] = Variable<String>(garmentIds);
    return map;
  }

  WearMarksTableCompanion toCompanion(bool nullToAbsent) {
    return WearMarksTableCompanion(
      id: Value(id),
      date: Value(date),
      moment: Value(moment),
      garmentIds: Value(garmentIds),
    );
  }

  factory WearMarksTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WearMarksTableData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      moment: serializer.fromJson<String>(json['moment']),
      garmentIds: serializer.fromJson<String>(json['garmentIds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'moment': serializer.toJson<String>(moment),
      'garmentIds': serializer.toJson<String>(garmentIds),
    };
  }

  WearMarksTableData copyWith({
    int? id,
    String? date,
    String? moment,
    String? garmentIds,
  }) => WearMarksTableData(
    id: id ?? this.id,
    date: date ?? this.date,
    moment: moment ?? this.moment,
    garmentIds: garmentIds ?? this.garmentIds,
  );
  WearMarksTableData copyWithCompanion(WearMarksTableCompanion data) {
    return WearMarksTableData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      moment: data.moment.present ? data.moment.value : this.moment,
      garmentIds: data.garmentIds.present
          ? data.garmentIds.value
          : this.garmentIds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WearMarksTableData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('moment: $moment, ')
          ..write('garmentIds: $garmentIds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, moment, garmentIds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WearMarksTableData &&
          other.id == this.id &&
          other.date == this.date &&
          other.moment == this.moment &&
          other.garmentIds == this.garmentIds);
}

class WearMarksTableCompanion extends UpdateCompanion<WearMarksTableData> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> moment;
  final Value<String> garmentIds;
  const WearMarksTableCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.moment = const Value.absent(),
    this.garmentIds = const Value.absent(),
  });
  WearMarksTableCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String moment,
    this.garmentIds = const Value.absent(),
  }) : date = Value(date),
       moment = Value(moment);
  static Insertable<WearMarksTableData> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? moment,
    Expression<String>? garmentIds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (moment != null) 'moment': moment,
      if (garmentIds != null) 'garment_ids': garmentIds,
    });
  }

  WearMarksTableCompanion copyWith({
    Value<int>? id,
    Value<String>? date,
    Value<String>? moment,
    Value<String>? garmentIds,
  }) {
    return WearMarksTableCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      moment: moment ?? this.moment,
      garmentIds: garmentIds ?? this.garmentIds,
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
    if (moment.present) {
      map['moment'] = Variable<String>(moment.value);
    }
    if (garmentIds.present) {
      map['garment_ids'] = Variable<String>(garmentIds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WearMarksTableCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('moment: $moment, ')
          ..write('garmentIds: $garmentIds')
          ..write(')'))
        .toString();
  }
}

class $LaundryEventsTableTable extends LaundryEventsTable
    with TableInfo<$LaundryEventsTableTable, LaundryEventsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LaundryEventsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<int> periodId = GeneratedColumn<int>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deliveryDateMeta = const VerificationMeta(
    'deliveryDate',
  );
  @override
  late final GeneratedColumn<String> deliveryDate = GeneratedColumn<String>(
    'delivery_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _returnDateMeta = const VerificationMeta(
    'returnDate',
  );
  @override
  late final GeneratedColumn<String> returnDate = GeneratedColumn<String>(
    'return_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _garmentIdsMeta = const VerificationMeta(
    'garmentIds',
  );
  @override
  late final GeneratedColumn<String> garmentIds = GeneratedColumn<String>(
    'garment_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receivedMeta = const VerificationMeta(
    'received',
  );
  @override
  late final GeneratedColumn<bool> received = GeneratedColumn<bool>(
    'received',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("received" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodId,
    deliveryDate,
    returnDate,
    garmentIds,
    weightKg,
    cost,
    received,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laundry_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LaundryEventsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    }
    if (data.containsKey('delivery_date')) {
      context.handle(
        _deliveryDateMeta,
        deliveryDate.isAcceptableOrUnknown(
          data['delivery_date']!,
          _deliveryDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryDateMeta);
    }
    if (data.containsKey('return_date')) {
      context.handle(
        _returnDateMeta,
        returnDate.isAcceptableOrUnknown(data['return_date']!, _returnDateMeta),
      );
    } else if (isInserting) {
      context.missing(_returnDateMeta);
    }
    if (data.containsKey('garment_ids')) {
      context.handle(
        _garmentIdsMeta,
        garmentIds.isAcceptableOrUnknown(data['garment_ids']!, _garmentIdsMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('received')) {
      context.handle(
        _receivedMeta,
        received.isAcceptableOrUnknown(data['received']!, _receivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LaundryEventsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LaundryEventsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_id'],
      )!,
      deliveryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_date'],
      )!,
      returnDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_date'],
      )!,
      garmentIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_ids'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      received: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}received'],
      )!,
    );
  }

  @override
  $LaundryEventsTableTable createAlias(String alias) {
    return $LaundryEventsTableTable(attachedDatabase, alias);
  }
}

class LaundryEventsTableData extends DataClass
    implements Insertable<LaundryEventsTableData> {
  final int id;
  final int periodId;
  final String deliveryDate;
  final String returnDate;
  final String garmentIds;
  final double? weightKg;
  final double? cost;
  final bool received;
  const LaundryEventsTableData({
    required this.id,
    required this.periodId,
    required this.deliveryDate,
    required this.returnDate,
    required this.garmentIds,
    this.weightKg,
    this.cost,
    required this.received,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['period_id'] = Variable<int>(periodId);
    map['delivery_date'] = Variable<String>(deliveryDate);
    map['return_date'] = Variable<String>(returnDate);
    map['garment_ids'] = Variable<String>(garmentIds);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    map['received'] = Variable<bool>(received);
    return map;
  }

  LaundryEventsTableCompanion toCompanion(bool nullToAbsent) {
    return LaundryEventsTableCompanion(
      id: Value(id),
      periodId: Value(periodId),
      deliveryDate: Value(deliveryDate),
      returnDate: Value(returnDate),
      garmentIds: Value(garmentIds),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      received: Value(received),
    );
  }

  factory LaundryEventsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LaundryEventsTableData(
      id: serializer.fromJson<int>(json['id']),
      periodId: serializer.fromJson<int>(json['periodId']),
      deliveryDate: serializer.fromJson<String>(json['deliveryDate']),
      returnDate: serializer.fromJson<String>(json['returnDate']),
      garmentIds: serializer.fromJson<String>(json['garmentIds']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      cost: serializer.fromJson<double?>(json['cost']),
      received: serializer.fromJson<bool>(json['received']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'periodId': serializer.toJson<int>(periodId),
      'deliveryDate': serializer.toJson<String>(deliveryDate),
      'returnDate': serializer.toJson<String>(returnDate),
      'garmentIds': serializer.toJson<String>(garmentIds),
      'weightKg': serializer.toJson<double?>(weightKg),
      'cost': serializer.toJson<double?>(cost),
      'received': serializer.toJson<bool>(received),
    };
  }

  LaundryEventsTableData copyWith({
    int? id,
    int? periodId,
    String? deliveryDate,
    String? returnDate,
    String? garmentIds,
    Value<double?> weightKg = const Value.absent(),
    Value<double?> cost = const Value.absent(),
    bool? received,
  }) => LaundryEventsTableData(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    deliveryDate: deliveryDate ?? this.deliveryDate,
    returnDate: returnDate ?? this.returnDate,
    garmentIds: garmentIds ?? this.garmentIds,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    cost: cost.present ? cost.value : this.cost,
    received: received ?? this.received,
  );
  LaundryEventsTableData copyWithCompanion(LaundryEventsTableCompanion data) {
    return LaundryEventsTableData(
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      deliveryDate: data.deliveryDate.present
          ? data.deliveryDate.value
          : this.deliveryDate,
      returnDate: data.returnDate.present
          ? data.returnDate.value
          : this.returnDate,
      garmentIds: data.garmentIds.present
          ? data.garmentIds.value
          : this.garmentIds,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      cost: data.cost.present ? data.cost.value : this.cost,
      received: data.received.present ? data.received.value : this.received,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LaundryEventsTableData(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('deliveryDate: $deliveryDate, ')
          ..write('returnDate: $returnDate, ')
          ..write('garmentIds: $garmentIds, ')
          ..write('weightKg: $weightKg, ')
          ..write('cost: $cost, ')
          ..write('received: $received')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodId,
    deliveryDate,
    returnDate,
    garmentIds,
    weightKg,
    cost,
    received,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LaundryEventsTableData &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.deliveryDate == this.deliveryDate &&
          other.returnDate == this.returnDate &&
          other.garmentIds == this.garmentIds &&
          other.weightKg == this.weightKg &&
          other.cost == this.cost &&
          other.received == this.received);
}

class LaundryEventsTableCompanion
    extends UpdateCompanion<LaundryEventsTableData> {
  final Value<int> id;
  final Value<int> periodId;
  final Value<String> deliveryDate;
  final Value<String> returnDate;
  final Value<String> garmentIds;
  final Value<double?> weightKg;
  final Value<double?> cost;
  final Value<bool> received;
  const LaundryEventsTableCompanion({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.deliveryDate = const Value.absent(),
    this.returnDate = const Value.absent(),
    this.garmentIds = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.cost = const Value.absent(),
    this.received = const Value.absent(),
  });
  LaundryEventsTableCompanion.insert({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    required String deliveryDate,
    required String returnDate,
    this.garmentIds = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.cost = const Value.absent(),
    this.received = const Value.absent(),
  }) : deliveryDate = Value(deliveryDate),
       returnDate = Value(returnDate);
  static Insertable<LaundryEventsTableData> custom({
    Expression<int>? id,
    Expression<int>? periodId,
    Expression<String>? deliveryDate,
    Expression<String>? returnDate,
    Expression<String>? garmentIds,
    Expression<double>? weightKg,
    Expression<double>? cost,
    Expression<bool>? received,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (deliveryDate != null) 'delivery_date': deliveryDate,
      if (returnDate != null) 'return_date': returnDate,
      if (garmentIds != null) 'garment_ids': garmentIds,
      if (weightKg != null) 'weight_kg': weightKg,
      if (cost != null) 'cost': cost,
      if (received != null) 'received': received,
    });
  }

  LaundryEventsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? periodId,
    Value<String>? deliveryDate,
    Value<String>? returnDate,
    Value<String>? garmentIds,
    Value<double?>? weightKg,
    Value<double?>? cost,
    Value<bool>? received,
  }) {
    return LaundryEventsTableCompanion(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      returnDate: returnDate ?? this.returnDate,
      garmentIds: garmentIds ?? this.garmentIds,
      weightKg: weightKg ?? this.weightKg,
      cost: cost ?? this.cost,
      received: received ?? this.received,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<int>(periodId.value);
    }
    if (deliveryDate.present) {
      map['delivery_date'] = Variable<String>(deliveryDate.value);
    }
    if (returnDate.present) {
      map['return_date'] = Variable<String>(returnDate.value);
    }
    if (garmentIds.present) {
      map['garment_ids'] = Variable<String>(garmentIds.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (received.present) {
      map['received'] = Variable<bool>(received.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LaundryEventsTableCompanion(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('deliveryDate: $deliveryDate, ')
          ..write('returnDate: $returnDate, ')
          ..write('garmentIds: $garmentIds, ')
          ..write('weightKg: $weightKg, ')
          ..write('cost: $cost, ')
          ..write('received: $received')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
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
    Insertable<SettingsTableData> instance, {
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
  SettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsTableData(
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
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }
}

class SettingsTableData extends DataClass
    implements Insertable<SettingsTableData> {
  final String key;
  final String value;
  const SettingsTableData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(key: Value(key), value: Value(value));
  }

  factory SettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsTableData(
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

  SettingsTableData copyWith({String? key, String? value}) =>
      SettingsTableData(key: key ?? this.key, value: value ?? this.value);
  SettingsTableData copyWithCompanion(SettingsTableCompanion data) {
    return SettingsTableData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableData(')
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
      (other is SettingsTableData &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsTableData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingsTableData> custom({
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

  SettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsTableCompanion(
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
    return (StringBuffer('SettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PeriodsTableTable periodsTable = $PeriodsTableTable(this);
  late final $GarmentsTableTable garmentsTable = $GarmentsTableTable(this);
  late final $PlanSlotsTableTable planSlotsTable = $PlanSlotsTableTable(this);
  late final $WearMarksTableTable wearMarksTable = $WearMarksTableTable(this);
  late final $LaundryEventsTableTable laundryEventsTable =
      $LaundryEventsTableTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    periodsTable,
    garmentsTable,
    planSlotsTable,
    wearMarksTable,
    laundryEventsTable,
    settingsTable,
  ];
}

typedef $$PeriodsTableTableCreateCompanionBuilder =
    PeriodsTableCompanion Function({
      Value<int> id,
      required String name,
      required String startDate,
      required String endDate,
      Value<int> weekCount,
      Value<String> laundryDays,
      Value<String> city,
      Value<double?> lat,
      Value<double?> lon,
      Value<double> costPerKg,
      Value<bool> isActive,
    });
typedef $$PeriodsTableTableUpdateCompanionBuilder =
    PeriodsTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> startDate,
      Value<String> endDate,
      Value<int> weekCount,
      Value<String> laundryDays,
      Value<String> city,
      Value<double?> lat,
      Value<double?> lon,
      Value<double> costPerKg,
      Value<bool> isActive,
    });

class $$PeriodsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodsTableTable> {
  $$PeriodsTableTableFilterComposer({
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

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekCount => $composableBuilder(
    column: $table.weekCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get laundryDays => $composableBuilder(
    column: $table.laundryDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costPerKg => $composableBuilder(
    column: $table.costPerKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeriodsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodsTableTable> {
  $$PeriodsTableTableOrderingComposer({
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

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekCount => $composableBuilder(
    column: $table.weekCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get laundryDays => $composableBuilder(
    column: $table.laundryDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costPerKg => $composableBuilder(
    column: $table.costPerKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeriodsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodsTableTable> {
  $$PeriodsTableTableAnnotationComposer({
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

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get weekCount =>
      $composableBuilder(column: $table.weekCount, builder: (column) => column);

  GeneratedColumn<String> get laundryDays => $composableBuilder(
    column: $table.laundryDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<double> get costPerKg =>
      $composableBuilder(column: $table.costPerKg, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$PeriodsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeriodsTableTable,
          PeriodsTableData,
          $$PeriodsTableTableFilterComposer,
          $$PeriodsTableTableOrderingComposer,
          $$PeriodsTableTableAnnotationComposer,
          $$PeriodsTableTableCreateCompanionBuilder,
          $$PeriodsTableTableUpdateCompanionBuilder,
          (
            PeriodsTableData,
            BaseReferences<_$AppDatabase, $PeriodsTableTable, PeriodsTableData>,
          ),
          PeriodsTableData,
          PrefetchHooks Function()
        > {
  $$PeriodsTableTableTableManager(_$AppDatabase db, $PeriodsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<int> weekCount = const Value.absent(),
                Value<String> laundryDays = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<double> costPerKg = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => PeriodsTableCompanion(
                id: id,
                name: name,
                startDate: startDate,
                endDate: endDate,
                weekCount: weekCount,
                laundryDays: laundryDays,
                city: city,
                lat: lat,
                lon: lon,
                costPerKg: costPerKg,
                isActive: isActive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String startDate,
                required String endDate,
                Value<int> weekCount = const Value.absent(),
                Value<String> laundryDays = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<double> costPerKg = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
              }) => PeriodsTableCompanion.insert(
                id: id,
                name: name,
                startDate: startDate,
                endDate: endDate,
                weekCount: weekCount,
                laundryDays: laundryDays,
                city: city,
                lat: lat,
                lon: lon,
                costPerKg: costPerKg,
                isActive: isActive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeriodsTableTable, PeriodsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PeriodsTableTable,
                    PeriodsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PeriodsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeriodsTableTable,
      PeriodsTableData,
      $$PeriodsTableTableFilterComposer,
      $$PeriodsTableTableOrderingComposer,
      $$PeriodsTableTableAnnotationComposer,
      $$PeriodsTableTableCreateCompanionBuilder,
      $$PeriodsTableTableUpdateCompanionBuilder,
      (
        PeriodsTableData,
        BaseReferences<_$AppDatabase, $PeriodsTableTable, PeriodsTableData>,
      ),
      PeriodsTableData,
      PrefetchHooks Function()
    >;
typedef $$GarmentsTableTableCreateCompanionBuilder =
    GarmentsTableCompanion Function({
      Value<int> id,
      required String name,
      required String kind,
      required String category,
      required String color,
      Value<String?> color2,
      Value<String> pattern,
      Value<int> maxUses,
      Value<int> uses,
      Value<String> status,
      Value<String> note,
      Value<String?> deliveredOn,
      Value<String?> returnOn,
      Value<String?> photoPath,
      Value<String?> designMap,
      Value<bool> isActive,
      Value<int> sort,
    });
typedef $$GarmentsTableTableUpdateCompanionBuilder =
    GarmentsTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> kind,
      Value<String> category,
      Value<String> color,
      Value<String?> color2,
      Value<String> pattern,
      Value<int> maxUses,
      Value<int> uses,
      Value<String> status,
      Value<String> note,
      Value<String?> deliveredOn,
      Value<String?> returnOn,
      Value<String?> photoPath,
      Value<String?> designMap,
      Value<bool> isActive,
      Value<int> sort,
    });

class $$GarmentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $GarmentsTableTable> {
  $$GarmentsTableTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color2 => $composableBuilder(
    column: $table.color2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxUses => $composableBuilder(
    column: $table.maxUses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveredOn => $composableBuilder(
    column: $table.deliveredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get returnOn => $composableBuilder(
    column: $table.returnOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get designMap => $composableBuilder(
    column: $table.designMap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GarmentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $GarmentsTableTable> {
  $$GarmentsTableTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color2 => $composableBuilder(
    column: $table.color2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxUses => $composableBuilder(
    column: $table.maxUses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveredOn => $composableBuilder(
    column: $table.deliveredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get returnOn => $composableBuilder(
    column: $table.returnOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get designMap => $composableBuilder(
    column: $table.designMap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GarmentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $GarmentsTableTable> {
  $$GarmentsTableTableAnnotationComposer({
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

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get color2 =>
      $composableBuilder(column: $table.color2, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<int> get maxUses =>
      $composableBuilder(column: $table.maxUses, builder: (column) => column);

  GeneratedColumn<int> get uses =>
      $composableBuilder(column: $table.uses, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get deliveredOn => $composableBuilder(
    column: $table.deliveredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get returnOn =>
      $composableBuilder(column: $table.returnOn, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get designMap =>
      $composableBuilder(column: $table.designMap, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$GarmentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GarmentsTableTable,
          GarmentsTableData,
          $$GarmentsTableTableFilterComposer,
          $$GarmentsTableTableOrderingComposer,
          $$GarmentsTableTableAnnotationComposer,
          $$GarmentsTableTableCreateCompanionBuilder,
          $$GarmentsTableTableUpdateCompanionBuilder,
          (
            GarmentsTableData,
            BaseReferences<
              _$AppDatabase,
              $GarmentsTableTable,
              GarmentsTableData
            >,
          ),
          GarmentsTableData,
          PrefetchHooks Function()
        > {
  $$GarmentsTableTableTableManager(_$AppDatabase db, $GarmentsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GarmentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GarmentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GarmentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String?> color2 = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<int> maxUses = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> deliveredOn = const Value.absent(),
                Value<String?> returnOn = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> designMap = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> sort = const Value.absent(),
              }) => GarmentsTableCompanion(
                id: id,
                name: name,
                kind: kind,
                category: category,
                color: color,
                color2: color2,
                pattern: pattern,
                maxUses: maxUses,
                uses: uses,
                status: status,
                note: note,
                deliveredOn: deliveredOn,
                returnOn: returnOn,
                photoPath: photoPath,
                designMap: designMap,
                isActive: isActive,
                sort: sort,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String kind,
                required String category,
                required String color,
                Value<String?> color2 = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<int> maxUses = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> deliveredOn = const Value.absent(),
                Value<String?> returnOn = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> designMap = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> sort = const Value.absent(),
              }) => GarmentsTableCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                category: category,
                color: color,
                color2: color2,
                pattern: pattern,
                maxUses: maxUses,
                uses: uses,
                status: status,
                note: note,
                deliveredOn: deliveredOn,
                returnOn: returnOn,
                photoPath: photoPath,
                designMap: designMap,
                isActive: isActive,
                sort: sort,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GarmentsTableTable, GarmentsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GarmentsTableTable,
                    GarmentsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GarmentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GarmentsTableTable,
      GarmentsTableData,
      $$GarmentsTableTableFilterComposer,
      $$GarmentsTableTableOrderingComposer,
      $$GarmentsTableTableAnnotationComposer,
      $$GarmentsTableTableCreateCompanionBuilder,
      $$GarmentsTableTableUpdateCompanionBuilder,
      (
        GarmentsTableData,
        BaseReferences<_$AppDatabase, $GarmentsTableTable, GarmentsTableData>,
      ),
      GarmentsTableData,
      PrefetchHooks Function()
    >;
typedef $$PlanSlotsTableTableCreateCompanionBuilder =
    PlanSlotsTableCompanion Function({
      Value<int> id,
      Value<int> periodId,
      Value<int> week,
      required int weekday,
      required String moment,
      required int garmentId,
      Value<int> sort,
      Value<int> optional,
    });
typedef $$PlanSlotsTableTableUpdateCompanionBuilder =
    PlanSlotsTableCompanion Function({
      Value<int> id,
      Value<int> periodId,
      Value<int> week,
      Value<int> weekday,
      Value<String> moment,
      Value<int> garmentId,
      Value<int> sort,
      Value<int> optional,
    });

class $$PlanSlotsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlanSlotsTableTable> {
  $$PlanSlotsTableTableFilterComposer({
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

  ColumnFilters<int> get periodId => $composableBuilder(
    column: $table.periodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get garmentId => $composableBuilder(
    column: $table.garmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get optional => $composableBuilder(
    column: $table.optional,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanSlotsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanSlotsTableTable> {
  $$PlanSlotsTableTableOrderingComposer({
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

  ColumnOrderings<int> get periodId => $composableBuilder(
    column: $table.periodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get garmentId => $composableBuilder(
    column: $table.garmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get optional => $composableBuilder(
    column: $table.optional,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanSlotsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanSlotsTableTable> {
  $$PlanSlotsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get periodId =>
      $composableBuilder(column: $table.periodId, builder: (column) => column);

  GeneratedColumn<int> get week =>
      $composableBuilder(column: $table.week, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<String> get moment =>
      $composableBuilder(column: $table.moment, builder: (column) => column);

  GeneratedColumn<int> get garmentId =>
      $composableBuilder(column: $table.garmentId, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<int> get optional =>
      $composableBuilder(column: $table.optional, builder: (column) => column);
}

class $$PlanSlotsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanSlotsTableTable,
          PlanSlotsTableData,
          $$PlanSlotsTableTableFilterComposer,
          $$PlanSlotsTableTableOrderingComposer,
          $$PlanSlotsTableTableAnnotationComposer,
          $$PlanSlotsTableTableCreateCompanionBuilder,
          $$PlanSlotsTableTableUpdateCompanionBuilder,
          (
            PlanSlotsTableData,
            BaseReferences<
              _$AppDatabase,
              $PlanSlotsTableTable,
              PlanSlotsTableData
            >,
          ),
          PlanSlotsTableData,
          PrefetchHooks Function()
        > {
  $$PlanSlotsTableTableTableManager(
    _$AppDatabase db,
    $PlanSlotsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanSlotsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanSlotsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanSlotsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> periodId = const Value.absent(),
                Value<int> week = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<String> moment = const Value.absent(),
                Value<int> garmentId = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> optional = const Value.absent(),
              }) => PlanSlotsTableCompanion(
                id: id,
                periodId: periodId,
                week: week,
                weekday: weekday,
                moment: moment,
                garmentId: garmentId,
                sort: sort,
                optional: optional,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> periodId = const Value.absent(),
                Value<int> week = const Value.absent(),
                required int weekday,
                required String moment,
                required int garmentId,
                Value<int> sort = const Value.absent(),
                Value<int> optional = const Value.absent(),
              }) => PlanSlotsTableCompanion.insert(
                id: id,
                periodId: periodId,
                week: week,
                weekday: weekday,
                moment: moment,
                garmentId: garmentId,
                sort: sort,
                optional: optional,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanSlotsTableTable, PlanSlotsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlanSlotsTableTable,
                    PlanSlotsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanSlotsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanSlotsTableTable,
      PlanSlotsTableData,
      $$PlanSlotsTableTableFilterComposer,
      $$PlanSlotsTableTableOrderingComposer,
      $$PlanSlotsTableTableAnnotationComposer,
      $$PlanSlotsTableTableCreateCompanionBuilder,
      $$PlanSlotsTableTableUpdateCompanionBuilder,
      (
        PlanSlotsTableData,
        BaseReferences<_$AppDatabase, $PlanSlotsTableTable, PlanSlotsTableData>,
      ),
      PlanSlotsTableData,
      PrefetchHooks Function()
    >;
typedef $$WearMarksTableTableCreateCompanionBuilder =
    WearMarksTableCompanion Function({
      Value<int> id,
      required String date,
      required String moment,
      Value<String> garmentIds,
    });
typedef $$WearMarksTableTableUpdateCompanionBuilder =
    WearMarksTableCompanion Function({
      Value<int> id,
      Value<String> date,
      Value<String> moment,
      Value<String> garmentIds,
    });

class $$WearMarksTableTableFilterComposer
    extends Composer<_$AppDatabase, $WearMarksTableTable> {
  $$WearMarksTableTableFilterComposer({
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

  ColumnFilters<String> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get garmentIds => $composableBuilder(
    column: $table.garmentIds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WearMarksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WearMarksTableTable> {
  $$WearMarksTableTableOrderingComposer({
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

  ColumnOrderings<String> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get garmentIds => $composableBuilder(
    column: $table.garmentIds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WearMarksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WearMarksTableTable> {
  $$WearMarksTableTableAnnotationComposer({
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

  GeneratedColumn<String> get moment =>
      $composableBuilder(column: $table.moment, builder: (column) => column);

  GeneratedColumn<String> get garmentIds => $composableBuilder(
    column: $table.garmentIds,
    builder: (column) => column,
  );
}

class $$WearMarksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WearMarksTableTable,
          WearMarksTableData,
          $$WearMarksTableTableFilterComposer,
          $$WearMarksTableTableOrderingComposer,
          $$WearMarksTableTableAnnotationComposer,
          $$WearMarksTableTableCreateCompanionBuilder,
          $$WearMarksTableTableUpdateCompanionBuilder,
          (
            WearMarksTableData,
            BaseReferences<
              _$AppDatabase,
              $WearMarksTableTable,
              WearMarksTableData
            >,
          ),
          WearMarksTableData,
          PrefetchHooks Function()
        > {
  $$WearMarksTableTableTableManager(
    _$AppDatabase db,
    $WearMarksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WearMarksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WearMarksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WearMarksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> moment = const Value.absent(),
                Value<String> garmentIds = const Value.absent(),
              }) => WearMarksTableCompanion(
                id: id,
                date: date,
                moment: moment,
                garmentIds: garmentIds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String date,
                required String moment,
                Value<String> garmentIds = const Value.absent(),
              }) => WearMarksTableCompanion.insert(
                id: id,
                date: date,
                moment: moment,
                garmentIds: garmentIds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WearMarksTableTable, WearMarksTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WearMarksTableTable,
                    WearMarksTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WearMarksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WearMarksTableTable,
      WearMarksTableData,
      $$WearMarksTableTableFilterComposer,
      $$WearMarksTableTableOrderingComposer,
      $$WearMarksTableTableAnnotationComposer,
      $$WearMarksTableTableCreateCompanionBuilder,
      $$WearMarksTableTableUpdateCompanionBuilder,
      (
        WearMarksTableData,
        BaseReferences<_$AppDatabase, $WearMarksTableTable, WearMarksTableData>,
      ),
      WearMarksTableData,
      PrefetchHooks Function()
    >;
typedef $$LaundryEventsTableTableCreateCompanionBuilder =
    LaundryEventsTableCompanion Function({
      Value<int> id,
      Value<int> periodId,
      required String deliveryDate,
      required String returnDate,
      Value<String> garmentIds,
      Value<double?> weightKg,
      Value<double?> cost,
      Value<bool> received,
    });
typedef $$LaundryEventsTableTableUpdateCompanionBuilder =
    LaundryEventsTableCompanion Function({
      Value<int> id,
      Value<int> periodId,
      Value<String> deliveryDate,
      Value<String> returnDate,
      Value<String> garmentIds,
      Value<double?> weightKg,
      Value<double?> cost,
      Value<bool> received,
    });

class $$LaundryEventsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LaundryEventsTableTable> {
  $$LaundryEventsTableTableFilterComposer({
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

  ColumnFilters<int> get periodId => $composableBuilder(
    column: $table.periodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryDate => $composableBuilder(
    column: $table.deliveryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get returnDate => $composableBuilder(
    column: $table.returnDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get garmentIds => $composableBuilder(
    column: $table.garmentIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get received => $composableBuilder(
    column: $table.received,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LaundryEventsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LaundryEventsTableTable> {
  $$LaundryEventsTableTableOrderingComposer({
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

  ColumnOrderings<int> get periodId => $composableBuilder(
    column: $table.periodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryDate => $composableBuilder(
    column: $table.deliveryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get returnDate => $composableBuilder(
    column: $table.returnDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get garmentIds => $composableBuilder(
    column: $table.garmentIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get received => $composableBuilder(
    column: $table.received,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LaundryEventsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LaundryEventsTableTable> {
  $$LaundryEventsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get periodId =>
      $composableBuilder(column: $table.periodId, builder: (column) => column);

  GeneratedColumn<String> get deliveryDate => $composableBuilder(
    column: $table.deliveryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get returnDate => $composableBuilder(
    column: $table.returnDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get garmentIds => $composableBuilder(
    column: $table.garmentIds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<bool> get received =>
      $composableBuilder(column: $table.received, builder: (column) => column);
}

class $$LaundryEventsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LaundryEventsTableTable,
          LaundryEventsTableData,
          $$LaundryEventsTableTableFilterComposer,
          $$LaundryEventsTableTableOrderingComposer,
          $$LaundryEventsTableTableAnnotationComposer,
          $$LaundryEventsTableTableCreateCompanionBuilder,
          $$LaundryEventsTableTableUpdateCompanionBuilder,
          (
            LaundryEventsTableData,
            BaseReferences<
              _$AppDatabase,
              $LaundryEventsTableTable,
              LaundryEventsTableData
            >,
          ),
          LaundryEventsTableData,
          PrefetchHooks Function()
        > {
  $$LaundryEventsTableTableTableManager(
    _$AppDatabase db,
    $LaundryEventsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LaundryEventsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LaundryEventsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LaundryEventsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> periodId = const Value.absent(),
                Value<String> deliveryDate = const Value.absent(),
                Value<String> returnDate = const Value.absent(),
                Value<String> garmentIds = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<bool> received = const Value.absent(),
              }) => LaundryEventsTableCompanion(
                id: id,
                periodId: periodId,
                deliveryDate: deliveryDate,
                returnDate: returnDate,
                garmentIds: garmentIds,
                weightKg: weightKg,
                cost: cost,
                received: received,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> periodId = const Value.absent(),
                required String deliveryDate,
                required String returnDate,
                Value<String> garmentIds = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<bool> received = const Value.absent(),
              }) => LaundryEventsTableCompanion.insert(
                id: id,
                periodId: periodId,
                deliveryDate: deliveryDate,
                returnDate: returnDate,
                garmentIds: garmentIds,
                weightKg: weightKg,
                cost: cost,
                received: received,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LaundryEventsTableTable, LaundryEventsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LaundryEventsTableTable,
                    LaundryEventsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LaundryEventsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LaundryEventsTableTable,
      LaundryEventsTableData,
      $$LaundryEventsTableTableFilterComposer,
      $$LaundryEventsTableTableOrderingComposer,
      $$LaundryEventsTableTableAnnotationComposer,
      $$LaundryEventsTableTableCreateCompanionBuilder,
      $$LaundryEventsTableTableUpdateCompanionBuilder,
      (
        LaundryEventsTableData,
        BaseReferences<
          _$AppDatabase,
          $LaundryEventsTableTable,
          LaundryEventsTableData
        >,
      ),
      LaundryEventsTableData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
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

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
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

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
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

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTableTable,
          SettingsTableData,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $SettingsTableTable,
              SettingsTableData
            >,
          ),
          SettingsTableData,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTableTable, SettingsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsTableTable,
                    SettingsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTableTable,
      SettingsTableData,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingsTableData,
        BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsTableData>,
      ),
      SettingsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PeriodsTableTableTableManager get periodsTable =>
      $$PeriodsTableTableTableManager(_db, _db.periodsTable);
  $$GarmentsTableTableTableManager get garmentsTable =>
      $$GarmentsTableTableTableManager(_db, _db.garmentsTable);
  $$PlanSlotsTableTableTableManager get planSlotsTable =>
      $$PlanSlotsTableTableTableManager(_db, _db.planSlotsTable);
  $$WearMarksTableTableTableManager get wearMarksTable =>
      $$WearMarksTableTableTableManager(_db, _db.wearMarksTable);
  $$LaundryEventsTableTableTableManager get laundryEventsTable =>
      $$LaundryEventsTableTableTableManager(_db, _db.laundryEventsTable);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
}
