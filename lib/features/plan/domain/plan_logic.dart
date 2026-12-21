import '../../wardrobe/domain/garment.dart';
import 'plan_models.dart';

// Convierte una fecha local a llave YYYY-MM-DD.
String toDateKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

// Parsea una llave YYYY-MM-DD como fecha local sin hora.
DateTime parseDateKey(String key) {
  final parts = key.split('-');
  final y = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 2027 : 2027;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
  final d = parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1;
  return DateTime(y, m, d);
}

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

// Retorna 1 para lunes hasta 7 para domingo.
int weekdayMon(DateTime d) => d.weekday;

// Primer lunes en o despues de la fecha de inicio; ahi arranca la semana A.
DateTime cycleAnchor(String startKey) {
  final start = parseDateKey(startKey);
  final wd = weekdayMon(start);
  return wd == 1 ? start : addDays(start, 8 - wd);
}

// Retorna 1..weekCount segun el ancla del ciclo.
int cycleWeek(DateTime date, String startKey, {int weekCount = 3}) {
  final count = weekCount < 1 ? 1 : weekCount;
  final anchor = cycleAnchor(startKey);
  final diff = DateTime(date.year, date.month, date.day).difference(anchor).inDays;
  if (diff < 0) return 1;
  return ((diff ~/ 7) % count) + 1;
}

class OutfitGroup {
  final String moment;
  final List<Garment> garments;
  final bool fixed;
  final Set<int> optionalIds;

  const OutfitGroup({
    required this.moment, required this.garments,
    required this.fixed, required this.optionalIds,
  });
}

List<OutfitGroup> outfitFor(List<Garment> garments, List<PlanSlot> slots, int weekday, int week) {
  final byId = {for (final g in garments) g.id: g};
  final groups = <String, ({List<Garment> garments, bool fixed, Set<int> optionalIds})>{};
  for (final s in slots) {
    if (s.weekday != weekday || (s.week != 0 && s.week != week)) continue;
    final g = byId[s.garmentId];
    if (g == null) continue;
    final grp = groups.putIfAbsent(
      s.moment,
      () => (garments: <Garment>[], fixed: s.week == 0, optionalIds: <int>{}),
    );
    if (!grp.garments.any((x) => x.id == g.id)) grp.garments.add(g);
    if (s.optional != 0) grp.optionalIds.add(g.id);
  }
  return [
    for (final m in momentOrder)
      if (groups.containsKey(m))
        OutfitGroup(
          moment: m,
          garments: groups[m]!.garments,
          fixed: groups[m]!.fixed,
          optionalIds: groups[m]!.optionalIds,
        ),
  ];
}

class DeliveryPlan {
  final String dateKey;
  final String returnKey;
  final List<Garment> garments;
  final List<int> earlyIds;

  const DeliveryPlan({
    required this.dateKey, required this.returnKey,
    required this.garments, required this.earlyIds,
  });
}

class SimClash {
  final int garmentId;
  final String dateKey;
  final String kind;
  final String message;

  const SimClash({
    required this.garmentId, required this.dateKey,
    required this.kind, required this.message,
  });
}

class SimulationResult {
  final List<DeliveryPlan> deliveries;
  final List<SimClash> clashes;
  final List<String> shortsNights;

  const SimulationResult({
    required this.deliveries, required this.clashes, required this.shortsNights,
  });
}

const _monthShortEs = [
  '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];
const _monthLongEs = [
  '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
  'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

String formatDayMonth(DateTime d) => '${d.day} ${_monthShortEs[d.month]}';

String formatShortEs(String key) {
  final d = parseDateKey(key);
  final wd = weekdayNames[d.weekday - 1].toLowerCase();
  return '$wd ${d.day} ${_monthShortEs[d.month]}';
}

String formatDateEs(DateTime d) {
  final wd = weekdayNames[d.weekday - 1].toLowerCase();
  return '$wd ${d.day} de ${_monthLongEs[d.month]}';
}

String formatLongEs(String key) {
  final d = parseDateKey(key);
  final wd = weekdayNames[d.weekday - 1];
  return '$wd ${d.day} de ${_monthLongEs[d.month]} de ${d.year}';
}

String formatRangeEs(DateTime a, DateTime b) {
  if (toDateKey(a) == toDateKey(b)) return '${formatDayMonth(a)} ${a.year}';
  if (a.month == b.month && a.year == b.year) {
    return '${a.day}–${formatDayMonth(b)} ${b.year}';
  }
  return '${formatDayMonth(a)}–${formatDayMonth(b)} ${b.year}';
}

// Rangos lunes–domingo que cubre cada semana del ciclo dentro del periodo.
Map<int, List<String>> weekRanges(String startKey, String endKey, {int weekCount = 3}) {
  final count = weekCount < 1 ? 1 : weekCount;
  final ranges = <int, List<String>>{for (var w = 1; w <= count; w++) w: []};
  final anchor = cycleAnchor(startKey);
  final end = parseDateKey(endKey);
  var k = 0;
  for (var block = anchor; !block.isAfter(end); block = addDays(block, 7), k++) {
    final week = (k % count) + 1;
    final blockEnd = addDays(block, 6);
    ranges[week]!.add(formatRangeEs(block, !blockEnd.isAfter(end) ? blockEnd : end));
  }
  return ranges;
}

// Calcula dias hasta el siguiente dia de entrega en la lista configurada.
int daysUntilNextLaundryDay(int wd, List<int> laundryDays) {
  final sorted = (laundryDays.isEmpty ? [3, 7] : laundryDays.toSet().toList())..sort();
  final next = sorted.where((d) => d > wd).firstOrNull;
  if (next != null) return next - wd;
  return 7 - wd + sorted.first;
}

// Simula entregas en los dias configurados resolviendo choques con entregas anticipadas.
SimulationResult simulateLaundry(
  List<Garment> garments,
  List<PlanSlot> slots,
  String startKey,
  String endKey, {
  int weekCount = 3,
  List<int> laundryDays = const [3, 7],
  bool useCurrentState = false,
  String? fromKey,
}) {
  final deliveryDays = laundryDays.isEmpty ? const [3, 7] : laundryDays;
  final simStartKey = (fromKey != null && fromKey.compareTo(startKey) > 0) ? fromKey : startKey;
  if (simStartKey.compareTo(endKey) > 0) {
    return const SimulationResult(deliveries: [], clashes: [], shortsNights: []);
  }
  final byId = {for (final g in garments) g.id: g};
  final pans = garments.where((g) => g.kind == 'pantalon' && g.category == 'dormir').firstOrNull;
  final shorts = garments.where((g) => g.kind == 'shorts' && g.category == 'dormir').firstOrNull;
  final sleepTees = garments.where((g) => g.kind == 'playera' && g.category == 'dormir').toList();
  final teeWithPans = sleepTees.isNotEmpty ? sleepTees[0] : null;
  final teeWithShorts = sleepTees.length > 1 ? sleepTees[1] : null;
  final hasDormirSlot = slots.any((s) => s.moment == 'dormir');
  final sleepPairs = (hasDormirSlot && pans != null && teeWithPans != null && shorts != null && teeWithShorts != null)
      ? [[pans, teeWithPans], [shorts, teeWithShorts]]
      : <List<Garment>>[];

  final occurrencesByDate = <String, List<({String moment, Garment garment})>>{};
  for (var date = parseDateKey(simStartKey); toDateKey(date).compareTo(endKey) <= 0; date = addDays(date, 1)) {
    final week = cycleWeek(date, startKey, weekCount: weekCount);
    final wd = weekdayMon(date);
    final list = <({String moment, Garment garment})>[];
    for (final sl in slots) {
      if (sl.optional != 0 || sl.weekday != wd) continue;
      if (sl.week != 0 && sl.week != week) continue;
      if (sl.moment == 'dormir' && sleepPairs.isNotEmpty) continue;
      final g = byId[sl.garmentId];
      if (g != null && g.maxUses > 0) list.add((moment: sl.moment, garment: g));
    }
    occurrencesByDate[toDateKey(date)] = list;
  }

  ({
    List<DeliveryPlan> deliveries,
    List<SimClash> clashes,
    List<String> shortsNights,
    List<({String dateKey, String returnKey, Map<int, int> uses, Set<int> inLaundry})> opportunities,
  }) run(Map<String, Set<int>> early) {
    final uses = <int, int>{
      if (useCurrentState)
        for (final g in garments)
          if (g.uses > 0) g.id: g.uses,
    };
    final inLaundry = <int, String>{
      if (useCurrentState)
        for (final g in garments)
          if (g.status == GarmentStatus.enLavanderia) g.id: g.returnOn ?? endKey,
    };
    final deliveries = <DeliveryPlan>[];
    final clashes = <SimClash>[];
    final shortsNights = <String>[];
    final opportunities = <({String dateKey, String returnKey, Map<int, int> uses, Set<int> inLaundry})>[];
    var lastSleepPair = 0;

    for (var date = parseDateKey(simStartKey); toDateKey(date).compareTo(endKey) <= 0; date = addDays(date, 1)) {
      final key = toDateKey(date);
      final occurrences = occurrencesByDate[key] ?? const [];
      for (final entry in inLaundry.entries.toList()) {
        if (entry.value.compareTo(key) <= 0) {
          final g = byId[entry.key];
          if (entry.value == key && g != null &&
              occurrences.any((o) => o.garment.id == entry.key && o.moment == 'manana')) {
            clashes.add(SimClash(
              garmentId: entry.key, dateKey: key, kind: 'return-morning',
              message: '${g.name} regresa el ${formatShortEs(key)} y se necesita esa misma mañana.',
            ));
          }
          inLaundry.remove(entry.key);
          uses[entry.key] = 0;
        }
      }

      void process(Iterable<({String moment, Garment garment})> list) {
        for (final item in list) {
          final g = item.garment;
          if (inLaundry.containsKey(g.id)) {
            if (g.kind != 'chamarra' && g.kind != 'sueter') {
              final ret = inLaundry[g.id] ?? key;
              clashes.add(SimClash(
                garmentId: g.id, dateKey: key, kind: 'laundry',
                message: '${g.name} se necesita el ${formatShortEs(key)} pero está en lavandería hasta el ${formatShortEs(ret)}.',
              ));
            }
          } else if ((uses[g.id] ?? 0) >= g.maxUses) {
            clashes.add(SimClash(
              garmentId: g.id, dateKey: key, kind: 'exceeds',
              message: '${g.name} se necesita el ${formatShortEs(key)} pero ya cumplió sus ${g.maxUses} usos sin lavar.',
            ));
          }
          uses[g.id] = (uses[g.id] ?? 0) + 1;
        }
      }

      process(occurrences.where((o) => o.moment != 'noche' && o.moment != 'dormir'));
      final wd = weekdayMon(date);
      if (deliveryDays.contains(wd)) {
        final returnKey = toDateKey(addDays(date, daysUntilNextLaundryDay(wd, deliveryDays)));
        if (returnKey.compareTo(endKey) <= 0) {
          opportunities.add((
            dateKey: key, returnKey: returnKey,
            uses: Map<int, int>.from(uses), inLaundry: Set<int>.from(inLaundry.keys),
          ));
          final batch = garments.where((g) =>
            g.maxUses > 0 && !inLaundry.containsKey(g.id) && (uses[g.id] ?? 0) >= g.maxUses &&
            !(wd == 3 && occurrences.any((o) => o.garment.id == g.id && o.moment == 'noche'))
          ).toList();
          final earlyIds = <int>[];
          for (final id in early[key] ?? const <int>{}) {
            final g = byId[id];
            if (g == null || inLaundry.containsKey(id) || (uses[id] ?? 0) <= 0) continue;
            if ((uses[id] ?? 0) < g.maxUses) earlyIds.add(id);
            if (!batch.any((b) => b.id == id)) batch.add(g);
          }
          if (wd == 7) {
            // Escalonado de camisas: deja al menos una camisa de respaldo.
            final nextKey = toDateKey(addDays(date, 7));
            if (nextKey.compareTo(endKey) <= 0) {
              final inBatch = {for (final g in batch) g.id};
              final camisas = garments.where((g) =>
                g.kind == 'camisa' && g.maxUses > 0 &&
                !inLaundry.containsKey(g.id) && !inBatch.contains(g.id));
              final projected = camisas.map((g) {
                var count = uses[g.id] ?? 0;
                for (final occEntry in occurrencesByDate.entries) {
                  if (occEntry.key.compareTo(key) <= 0 || occEntry.key.compareTo(nextKey) >= 0) continue;
                  count += occEntry.value.where((o) => o.garment.id == g.id).length;
                }
                return (g: g, count: count);
              }).toList();
              if (projected.where((p) => p.count >= p.g.maxUses).length >= 3) {
                final candidates = projected
                    .where((p) => (uses[p.g.id] ?? 0) > 0 && (uses[p.g.id] ?? 0) < p.g.maxUses)
                    .toList()
                  ..sort((a, b) => (uses[b.g.id] ?? 0).compareTo(uses[a.g.id] ?? 0));
                final candidate = candidates.firstOrNull?.g;
                if (candidate != null) {
                  batch.add(candidate);
                  earlyIds.add(candidate.id);
                }
              }
            }
          }
          if (batch.isNotEmpty) {
            deliveries.add(DeliveryPlan(
              dateKey: key, returnKey: returnKey, garments: batch, earlyIds: earlyIds,
            ));
            for (final g in batch) {
              inLaundry[g.id] = returnKey;
            }
          }
        }
      }

      process(occurrences.where((o) => o.moment == 'noche' || o.moment == 'dormir'));
      if (sleepPairs.length == 2) {
        bool available(List<Garment> pair) =>
            pair.every((g) => !inLaundry.containsKey(g.id) && (uses[g.id] ?? 0) < g.maxUses);
        int? chosen;
        for (final i in [lastSleepPair, 1 - lastSleepPair]) {
          if (available(sleepPairs[i])) {
            chosen = i;
            break;
          }
        }
        if (chosen == null) {
          chosen = lastSleepPair;
          final head = sleepPairs[chosen].first;
          clashes.add(SimClash(
            garmentId: head.id, dateKey: key, kind: 'laundry',
            message: 'Sin par de dormir disponible el ${formatShortEs(key)}: un par está en lavandería y el otro ya cumplió sus usos.',
          ));
        }
        for (final g in sleepPairs[chosen]) {
          uses[g.id] = (uses[g.id] ?? 0) + 1;
        }
        if (chosen == 1) shortsNights.add(key);
        lastSleepPair = chosen;
      }
    }
    return (deliveries: deliveries, clashes: clashes, shortsNights: shortsNights, opportunities: opportunities);
  }

  final early = <String, Set<int>>{};
  final unfixable = <int>{};
  for (var attempt = 0; attempt < 24; attempt++) {
    final result = run(early);
    final clash = result.clashes.where((c) => c.kind == 'exceeds' && !unfixable.contains(c.garmentId)).firstOrNull;
    if (clash == null) {
      return SimulationResult(
        deliveries: result.deliveries, clashes: result.clashes, shortsNights: result.shortsNights,
      );
    }
    final garment = byId[clash.garmentId];
    if (garment == null) {
      unfixable.add(clash.garmentId);
      continue;
    }
    bool neededBetween(String fromKey, String toKey2) {
      for (final occEntry in occurrencesByDate.entries) {
        if (occEntry.key.compareTo(fromKey) <= 0 || occEntry.key.compareTo(toKey2) >= 0) continue;
        if (occEntry.value.any((o) => o.garment.id == garment.id)) return true;
      }
      return false;
    }
    final candidate = result.opportunities.reversed.where((op) {
      final used = op.uses[garment.id] ?? 0;
      if (op.dateKey.compareTo(clash.dateKey) >= 0 || op.returnKey.compareTo(clash.dateKey) > 0) return false;
      if (op.inLaundry.contains(garment.id) || used <= 0 || used >= garment.maxUses) return false;
      if (early[op.dateKey]?.contains(garment.id) ?? false) return false;
      if ((occurrencesByDate[op.dateKey] ?? const [])
          .any((o) => o.garment.id == garment.id && o.moment == 'noche')) {
        return false;
      }
      if (neededBetween(op.dateKey, op.returnKey)) {
        return false;
      }
      if ((occurrencesByDate[op.returnKey] ?? const [])
          .any((o) => o.garment.id == garment.id && o.moment == 'manana')) {
        return false;
      }
      if (((shorts != null && garment.id == shorts.id) ||
              (teeWithShorts != null && garment.id == teeWithShorts.id)) &&
          result.shortsNights.any((n) => n.compareTo(op.dateKey) >= 0 && n.compareTo(op.returnKey) < 0)) {
        return false;
      }
      return true;
    }).firstOrNull;
    if (candidate == null) {
      unfixable.add(clash.garmentId);
      continue;
    }
    early.putIfAbsent(candidate.dateKey, () => <int>{}).add(garment.id);
  }
  final finalResult = run(early);
  return SimulationResult(
    deliveries: finalResult.deliveries, clashes: finalResult.clashes, shortsNights: finalResult.shortsNights,
  );
}
