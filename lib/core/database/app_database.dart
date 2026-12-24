import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../../features/plan/domain/plan_models.dart';
import '../../features/wardrobe/domain/garment.dart';
import 'seed_data.dart';

part 'app_database.g.dart';

class PeriodsTable extends Table {
  @override
  String get tableName => 'periods';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  IntColumn get weekCount => integer().withDefault(const Constant(3))();
  TextColumn get laundryDays => text().withDefault(const Constant('3,7'))();
  TextColumn get city => text().withDefault(const Constant(''))();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();
  RealColumn get costPerKg => real().withDefault(const Constant(18.0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
}

class GarmentsTable extends Table {
  @override
  String get tableName => 'garments';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  TextColumn get category => text()();
  TextColumn get color => text()();
  TextColumn get color2 => text().nullable()();
  TextColumn get pattern => text().withDefault(const Constant('solido'))();
  IntColumn get maxUses => integer().withDefault(const Constant(2))();
  IntColumn get uses => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('disponible'))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get deliveredOn => text().nullable()();
  TextColumn get returnOn => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get designMap => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
}

class PlanSlotsTable extends Table {
  @override
  String get tableName => 'plan_slots';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get periodId => integer().withDefault(const Constant(1))();
  IntColumn get week => integer().withDefault(const Constant(0))();
  IntColumn get weekday => integer()();
  TextColumn get moment => text()();
  IntColumn get garmentId => integer()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  IntColumn get optional => integer().withDefault(const Constant(0))();
}

class WearMarksTable extends Table {
  @override
  String get tableName => 'wear_marks';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get moment => text()();
  TextColumn get garmentIds => text().withDefault(const Constant('[]'))();
}

class LaundryEventsTable extends Table {
  @override
  String get tableName => 'laundry_events';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get periodId => integer().withDefault(const Constant(1))();
  TextColumn get deliveryDate => text()();
  TextColumn get returnDate => text()();
  TextColumn get garmentIds => text().withDefault(const Constant('[]'))();
  RealColumn get weightKg => real().nullable()();
  RealColumn get cost => real().nullable()();
  BoolColumn get received => boolean().withDefault(const Constant(false))();
}

class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  PeriodsTable,
  GarmentsTable,
  PlanSlotsTable,
  WearMarksTable,
  LaundryEventsTable,
  SettingsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'wearwise'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(periodsTable);
        await m.addColumn(garmentsTable, garmentsTable.photoPath);
        await m.addColumn(planSlotsTable, planSlotsTable.periodId);
        await m.addColumn(laundryEventsTable, laundryEventsTable.periodId);
        await m.addColumn(laundryEventsTable, laundryEventsTable.weightKg);
        await m.addColumn(laundryEventsTable, laundryEventsTable.cost);

        final settingsMap = await getAllSettings();
        final start = settingsMap['start_date'] ?? '2027-01-10';
        final end = settingsMap['end_date'] ?? '2027-03-22';
        final weekCount = int.tryParse(settingsMap['week_count'] ?? '3') ?? 3;
        final laundryDays = settingsMap['laundry_days'] ?? '3,7';
        final pid = await into(periodsTable).insert(PeriodsTableCompanion.insert(
          name: 'Universidad',
          startDate: start,
          endDate: end,
          weekCount: Value(weekCount),
          laundryDays: Value(laundryDays),
          isActive: const Value(true),
        ));
        await update(planSlotsTable).write(PlanSlotsTableCompanion(periodId: Value(pid)));
        await update(laundryEventsTable).write(LaundryEventsTableCompanion(periodId: Value(pid)));
      }
      if (from < 3) {
        await m.addColumn(garmentsTable, garmentsTable.designMap);
        await m.addColumn(garmentsTable, garmentsTable.isActive);
      }
    },
  );

  Future<void> _seedDefaults() async {
    await transaction(() async {
      final periodId = await into(periodsTable).insert(PeriodsTableCompanion.insert(
        name: 'Universidad',
        startDate: defaultSettings['start_date']!,
        endDate: defaultSettings['end_date']!,
        weekCount: const Value(3),
        laundryDays: const Value('3,7'),
        costPerKg: const Value(18.0),
        isActive: const Value(true),
      ));
      final idByKey = <String, int>{};
      for (var i = 0; i < seedGarments.length; i++) {
        final g = seedGarments[i];
        final id = await into(garmentsTable).insert(GarmentsTableCompanion.insert(
          name: g.name,
          kind: g.kind,
          category: g.category,
          color: g.color,
          color2: Value(g.color2),
          pattern: Value(g.pattern),
          maxUses: Value(g.maxUses),
          note: Value(g.note),
          sort: Value(i),
        ));
        idByKey[g.key] = id;
      }
      final slots = buildSeedSlots();
      for (var i = 0; i < slots.length; i++) {
        final s = slots[i];
        final gid = idByKey[s.key];
        if (gid == null) continue;
        await into(planSlotsTable).insert(PlanSlotsTableCompanion.insert(
          periodId: Value(periodId),
          week: Value(s.week),
          weekday: s.weekday,
          moment: s.moment,
          garmentId: gid,
          sort: Value(i),
        ));
      }
      for (final entry in defaultSettings.entries) {
        await into(settingsTable).insert(
          SettingsTableCompanion.insert(key: entry.key, value: entry.value),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  List<int> _decodeIds(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<num>().map((n) => n.toInt()).toList();
    } catch (_) {}
    return const [];
  }

  PeriodConfig _toPeriod(PeriodsTableData r) => PeriodConfig(
    id: r.id, name: r.name, startDate: r.startDate, endDate: r.endDate,
    weekCount: r.weekCount, laundryDays: r.laundryDays, city: r.city,
    lat: r.lat, lon: r.lon, costPerKg: r.costPerKg, isActive: r.isActive,
  );

  Future<List<PeriodConfig>> getAllPeriods() async {
    final rows = await (select(periodsTable)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return rows.map(_toPeriod).toList();
  }

  Future<int> insertPeriod({
    required String name, required String startDate, required String endDate,
    int weekCount = 3, String laundryDays = '3,7', String city = '',
    double? lat, double? lon, double costPerKg = 18.0, bool setActive = false,
  }) async {
    return transaction(() async {
      if (setActive) {
        await update(periodsTable).write(const PeriodsTableCompanion(isActive: Value(false)));
      }
      return into(periodsTable).insert(PeriodsTableCompanion.insert(
        name: name, startDate: startDate, endDate: endDate,
        weekCount: Value(weekCount), laundryDays: Value(laundryDays),
        city: Value(city), lat: Value(lat), lon: Value(lon),
        costPerKg: Value(costPerKg), isActive: Value(setActive),
      ));
    });
  }

  Future<void> updatePeriodRow(PeriodConfig p) async {
    await (update(periodsTable)..where((t) => t.id.equals(p.id))).write(PeriodsTableCompanion(
      name: Value(p.name), startDate: Value(p.startDate), endDate: Value(p.endDate),
      weekCount: Value(p.weekCount), laundryDays: Value(p.laundryDays),
      city: Value(p.city), lat: Value(p.lat), lon: Value(p.lon),
      costPerKg: Value(p.costPerKg),
    ));
  }

  Future<void> activatePeriod(int periodId) async {
    await transaction(() async {
      await update(periodsTable).write(const PeriodsTableCompanion(isActive: Value(false)));
      await (update(periodsTable)..where((t) => t.id.equals(periodId))).write(
        const PeriodsTableCompanion(isActive: Value(true)),
      );
    });
  }

  Future<void> deletePeriod(int periodId) async {
    await transaction(() async {
      await (delete(planSlotsTable)..where((t) => t.periodId.equals(periodId))).go();
      await (delete(laundryEventsTable)..where((t) => t.periodId.equals(periodId))).go();
      await (delete(periodsTable)..where((t) => t.id.equals(periodId))).go();
    });
  }

  Future<List<Garment>> getAllGarments() async {
    final rows = await (select(garmentsTable)
          ..orderBy([(t) => OrderingTerm.asc(t.sort), (t) => OrderingTerm.asc(t.id)]))
        .get();
    return rows.map((r) => Garment(
      id: r.id, name: r.name, kind: r.kind, category: r.category,
      color: r.color, color2: r.color2, pattern: r.pattern, maxUses: r.maxUses,
      uses: r.uses, status: parseGarmentStatus(r.status), note: r.note,
      deliveredOn: r.deliveredOn, returnOn: r.returnOn, photoPath: r.photoPath,
      designMap: r.designMap, isActive: r.isActive, sort: r.sort,
    )).toList();
  }

  Future<List<PlanSlot>> getAllPlanSlots({int? periodId}) async {
    final query = select(planSlotsTable)
      ..orderBy([(t) => OrderingTerm.asc(t.sort), (t) => OrderingTerm.asc(t.id)]);
    if (periodId != null) query.where((t) => t.periodId.equals(periodId));
    final rows = await query.get();
    return rows.map((r) => PlanSlot(
      id: r.id, periodId: r.periodId, week: r.week, weekday: r.weekday,
      moment: r.moment, garmentId: r.garmentId, sort: r.sort, optional: r.optional,
    )).toList();
  }

  Future<List<WearMark>> getAllWearMarks() async {
    final rows = await (select(wearMarksTable)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return rows.map((r) => WearMark(
      id: r.id, date: r.date, moment: r.moment, garmentIds: _decodeIds(r.garmentIds),
    )).toList();
  }

  Future<List<LaundryEvent>> getAllLaundryEvents({int? periodId}) async {
    final query = select(laundryEventsTable)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    if (periodId != null) query.where((t) => t.periodId.equals(periodId));
    final rows = await query.get();
    return rows.map((r) => LaundryEvent(
      id: r.id, periodId: r.periodId, deliveryDate: r.deliveryDate, returnDate: r.returnDate,
      garmentIds: _decodeIds(r.garmentIds), weightKg: r.weightKg, cost: r.cost, received: r.received,
    )).toList();
  }

  Future<Map<String, String>> getAllSettings() async {
    final rows = await select(settingsTable).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> setSetting(String key, String value) async {
    await into(settingsTable).insertOnConflictUpdate(
      SettingsTableCompanion.insert(key: key, value: value),
    );
  }

  Future<void> setSettings(Map<String, String> values) async {
    await transaction(() async {
      for (final e in values.entries) {
        await setSetting(e.key, e.value);
      }
    });
  }

  Future<int> insertGarment({
    required String name, required String kind, required String category,
    required String color, String? color2, required String pattern,
    required int maxUses, String note = '', String? photoPath,
    String? designMap, bool isActive = true,
  }) async {
    final existing = await select(garmentsTable).get();
    return into(garmentsTable).insert(GarmentsTableCompanion.insert(
      name: name, kind: kind, category: category, color: color,
      color2: Value(color2), pattern: Value(pattern), maxUses: Value(maxUses),
      note: Value(note), photoPath: Value(photoPath), designMap: Value(designMap),
      isActive: Value(isActive), sort: Value(existing.length),
    ));
  }

  Future<void> updateGarmentRow({
    required int id, required String name, required String kind, required String category,
    required String color, String? color2, required String pattern,
    required int maxUses, String note = '', String? photoPath, bool updatePhoto = false,
    String? designMap, bool updateDesign = false, bool? isActive,
  }) async {
    await transaction(() async {
      final current = await (select(garmentsTable)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (current == null) return;
      final nextStatus = statusFor(
        uses: current.uses, maxUses: maxUses, current: parseGarmentStatus(current.status),
      );
      await (update(garmentsTable)..where((t) => t.id.equals(id))).write(
        GarmentsTableCompanion(
          name: Value(name), kind: Value(kind), category: Value(category),
          color: Value(color), color2: Value(color2), pattern: Value(pattern),
          maxUses: Value(maxUses), note: Value(note),
          photoPath: updatePhoto ? Value(photoPath) : const Value.absent(),
          designMap: updateDesign ? Value(designMap) : const Value.absent(),
          isActive: isActive != null ? Value(isActive) : const Value.absent(),
          status: Value(garmentStatusToDb(nextStatus)),
        ),
      );
    });
  }

  Future<void> deleteGarmentWithSlots(int id) async {
    await transaction(() async {
      await (delete(planSlotsTable)..where((t) => t.garmentId.equals(id))).go();
      await (delete(garmentsTable)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<void> markMomentWorn({
    required String date, required String moment,
    required List<int> garmentIds, required bool worn,
  }) async {
    await transaction(() async {
      final marks = await (select(wearMarksTable)..where((t) => t.date.equals(date))).get();
      final existing = marks.where((m) => m.moment == moment).firstOrNull;
      final marked = existing != null ? _decodeIds(existing.garmentIds).toSet() : <int>{};
      final target = garmentIds.toSet().where((id) => worn ? !marked.contains(id) : marked.contains(id)).toList();
      if (target.isEmpty) return;

      final rows = await (select(garmentsTable)..where((t) => t.id.isIn(target))).get();
      final delta = worn ? 1 : -1;
      for (final g in rows) {
        final curStatus = parseGarmentStatus(g.status);
        if (g.maxUses <= 0 || (worn && curStatus == GarmentStatus.enLavanderia)) continue;
        final nextUses = (g.uses + delta).clamp(0, 999);
        final nextStatus = statusFor(uses: nextUses, maxUses: g.maxUses, current: curStatus);
        await (update(garmentsTable)..where((t) => t.id.equals(g.id))).write(
          GarmentsTableCompanion(
            uses: Value(nextUses),
            status: Value(garmentStatusToDb(nextStatus)),
          ),
        );
        if (worn) {
          marked.add(g.id);
        } else {
          marked.remove(g.id);
        }
      }

      if (existing != null && marked.isEmpty) {
        await (delete(wearMarksTable)..where((t) => t.id.equals(existing.id))).go();
      } else if (existing != null) {
        await (update(wearMarksTable)..where((t) => t.id.equals(existing.id))).write(
          WearMarksTableCompanion(garmentIds: Value(jsonEncode(marked.toList()))),
        );
      } else if (marked.isNotEmpty) {
        await into(wearMarksTable).insert(WearMarksTableCompanion.insert(
          date: date, moment: moment, garmentIds: Value(jsonEncode(marked.toList())),
        ));
      }
    });
  }

  Future<void> sendToLaundry({
    required int periodId,
    required List<int> ids, required String deliveredOn, required String returnOn,
    double? weightKg, double? cost,
  }) async {
    if (ids.isEmpty) return;
    await transaction(() async {
      await (update(garmentsTable)..where((t) => t.id.isIn(ids))).write(
        GarmentsTableCompanion(
          status: Value(garmentStatusToDb(GarmentStatus.enLavanderia)),
          deliveredOn: Value(deliveredOn),
          returnOn: Value(returnOn),
        ),
      );
      await into(laundryEventsTable).insert(LaundryEventsTableCompanion.insert(
        periodId: Value(periodId),
        deliveryDate: deliveredOn,
        returnDate: returnOn,
        garmentIds: Value(jsonEncode(ids)),
        weightKg: Value(weightKg),
        cost: Value(cost),
      ));
    });
  }

  Future<void> receiveFromLaundry(List<int> ids) async {
    if (ids.isEmpty) return;
    await transaction(() async {
      await (update(garmentsTable)..where((t) => t.id.isIn(ids))).write(
        const GarmentsTableCompanion(
          status: Value('disponible'),
          uses: Value(0),
          deliveredOn: Value(null),
          returnOn: Value(null),
        ),
      );
    });
  }

  Future<void> replaceMomentPlan({
    required int periodId, required int week, required int weekday,
    required String moment, required List<int> garmentIds,
  }) async {
    await transaction(() async {
      final old = await (select(planSlotsTable)
            ..where((t) => t.periodId.equals(periodId) & t.week.equals(week) & t.weekday.equals(weekday) & t.moment.equals(moment)))
          .get();
      final wasOptional = old.where((s) => s.optional != 0).map((s) => s.garmentId).toSet();
      await (delete(planSlotsTable)
            ..where((t) => t.periodId.equals(periodId) & t.week.equals(week) & t.weekday.equals(weekday) & t.moment.equals(moment)))
          .go();
      for (var i = 0; i < garmentIds.length; i++) {
        final gid = garmentIds[i];
        await into(planSlotsTable).insert(PlanSlotsTableCompanion.insert(
          periodId: Value(periodId), week: Value(week), weekday: weekday,
          moment: moment, garmentId: gid,
          sort: Value(1000 + i), optional: Value(wasOptional.contains(gid) ? 1 : 0),
        ));
      }
    });
  }

  Future<void> resetCounters() async {
    await transaction(() async {
      await update(garmentsTable).write(const GarmentsTableCompanion(
        uses: Value(0),
        status: Value('disponible'),
        deliveredOn: Value(null),
        returnOn: Value(null),
      ));
      await delete(wearMarksTable).go();
    });
  }

  Future<void> deleteWeekSlots(int periodId, int week) async {
    await (delete(planSlotsTable)..where((t) => t.periodId.equals(periodId) & t.week.equals(week))).go();
  }

  Future<void> checkpointWal() async {
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  }

  Future<Set<String>> readTableNames() async {
    final rows = await customSelect("SELECT name FROM sqlite_master WHERE type='table'").get();
    return rows.map((r) => r.read<String>('name')).toSet();
  }

  // Re-enlaza rutas locales de fotos tras restaurar en otro dispositivo o reinstalar.
  Future<void> relinkPhotoPaths(String photosDir, String Function(String) basenameFn, bool Function(String) existsFn) async {
    final rows = await select(garmentsTable).get();
    await transaction(() async {
      for (final row in rows) {
        final oldPath = row.photoPath;
        if (oldPath == null || oldPath.isEmpty) continue;
        final name = basenameFn(oldPath);
        if (name.isEmpty || name == '.' || name == '..') continue;
        final nextPath = '$photosDir${photosDir.endsWith('/') || photosDir.endsWith('\\') ? '' : '/'}$name';
        if (nextPath != oldPath && existsFn(nextPath)) {
          await (update(garmentsTable)..where((t) => t.id.equals(row.id)))
              .write(GarmentsTableCompanion(photoPath: Value(nextPath)));
        }
      }
    });
  }
}
