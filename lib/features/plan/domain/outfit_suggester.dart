import '../../../core/weather/weather_service.dart';
import '../../wardrobe/domain/garment.dart';
import 'plan_logic.dart';
import 'plan_models.dart';

class OutfitSuggestion {
  final List<Garment> garments;
  final String reason;

  const OutfitSuggestion({required this.garments, required this.reason});
}

double _luminance(String hex) {
  final clean = hex.replaceFirst('#', '');
  final n = int.tryParse(clean, radix: 16);
  if (n == null) return 0.5;
  final r = (n >> 16) & 255;
  final g = (n >> 8) & 255;
  final b = n & 255;
  return (0.299 * r + 0.587 * g + 0.114 * b) / 255;
}

bool _isNeutral(String hex) {
  final clean = hex.replaceFirst('#', '');
  final n = int.tryParse(clean, radix: 16);
  if (n == null) return true;
  final r = (n >> 16) & 255;
  final g = (n >> 8) & 255;
  final b = n & 255;
  final maxC = [r, g, b].reduce((a, c) => a > c ? a : c);
  final minC = [r, g, b].reduce((a, c) => a < c ? a : c);
  return (maxC - minC) < 38 || maxC < 55 || minC > 215;
}

bool _colorsMatch(String hexA, String hexB) {
  if (_isNeutral(hexA) || _isNeutral(hexB)) return true;
  return hexA.toUpperCase() == hexB.toUpperCase();
}

int _remainingUses(Garment g) => g.maxUses <= 0 ? 10 : (g.maxUses - g.uses).clamp(0, g.maxUses);

// Calcula cuantas veces se usara cada prenda en el plan antes del siguiente dia de lavanderia.
Map<int, int> _upcomingPlannedUses({
  required List<PlanSlot> slots,
  required DateTime fromDate,
  required String startKey,
  required int weekCount,
  required List<int> laundryDays,
}) {
  final counts = <int, int>{};
  final daysAhead = daysUntilNextLaundryDay(weekdayMon(fromDate), laundryDays);
  for (var offset = 1; offset <= daysAhead; offset++) {
    final day = addDays(fromDate, offset);
    final week = cycleWeek(day, startKey, weekCount: weekCount);
    final wd = weekdayMon(day);
    for (final s in slots) {
      if (s.optional != 0 || s.weekday != wd || s.moment == 'dormir') continue;
      if (s.week != 0 && s.week != week) continue;
      counts[s.garmentId] = (counts[s.garmentId] ?? 0) + 1;
    }
  }
  return counts;
}

// Sugiere un atuendo alternativo evitando choques con el plan proximo y considerando clima.
OutfitSuggestion suggestOutfit({
  required List<Garment> garments,
  List<PlanSlot> slots = const [],
  DateTime? today,
  String? startKey,
  int weekCount = 3,
  List<int> laundryDays = const [3, 7],
  DayWeather? weather,
  double? tempCelsius,
  String? preferredCategory,
  int seed = 0,
}) {
  final available = garments
      .where((g) => g.status == GarmentStatus.disponible && (g.maxUses == 0 || g.uses < g.maxUses))
      .where((g) => g.category != 'dormir' && g.category != 'casa')
      .toList();

  final plannedNext = (slots.isNotEmpty && today != null && startKey != null)
      ? _upcomingPlannedUses(
          slots: slots, fromDate: today, startKey: startKey,
          weekCount: weekCount, laundryDays: laundryDays,
        )
      : const <int, int>{};

  bool hasClash(Garment g) {
    if (g.maxUses <= 0) return false;
    final needed = plannedNext[g.id] ?? 0;
    return needed > 0 && (_remainingUses(g) - 1) < needed;
  }

  final tMin = weather?.tempMin ?? tempCelsius;
  final tMax = weather?.tempMax ?? tempCelsius;
  final isRainy = weather != null &&
      (weather.condition.toLowerCase().contains('lluvia') ||
          weather.condition.toLowerCase().contains('chubasco') ||
          weather.condition.toLowerCase().contains('tormenta'));
  final isHot = tMax != null && tMax >= 27;

  List<Garment> rankPool(List<String> kinds) {
    var list = available.where((g) => kinds.contains(g.kind)).toList();
    if (preferredCategory != null) {
      final pref = list.where((g) => g.category == preferredCategory).toList();
      if (pref.isNotEmpty) list = pref;
    }
    final clashFree = list.where((g) => !hasClash(g)).toList();
    final pool = clashFree.isNotEmpty ? clashFree : list;
    pool.sort((a, b) {
      if (isHot) {
        final lumDiff = _luminance(b.color).compareTo(_luminance(a.color));
        if (lumDiff != 0) return lumDiff;
      }
      return _remainingUses(b).compareTo(_remainingUses(a));
    });
    return pool;
  }

  final tops = rankPool(const ['playera', 'camisa']);
  final bottoms = rankPool(const ['pantalon']);
  if (tops.isEmpty || bottoms.isEmpty) {
    return const OutfitSuggestion(garments: [], reason: 'Sin prendas limpias suficientes.');
  }

  final chosenTop = tops[seed % tops.length];
  final matchingBottoms = bottoms.where((b) => _colorsMatch(chosenTop.color, b.color)).toList();
  final bottomPool = matchingBottoms.isNotEmpty ? matchingBottoms : bottoms;
  final chosenBottom = bottomPool[seed % bottomPool.length];
  final outfit = <Garment>[chosenTop, chosenBottom];
  final reasons = <String>[
    if (!hasClash(chosenTop) && !hasClash(chosenBottom)) 'sin choques con el plan' else 'usos ajustados',
    if (isHot) 'tonos claros por calor',
  ];

  if (isRainy || (tMin != null && tMin < 12)) {
    final jackets = available.where((g) => g.kind == 'chamarra').toList();
    if (jackets.isNotEmpty) {
      outfit.add(jackets[seed % jackets.length]);
      reasons.add(isRainy ? 'chamarra por lluvia' : 'chamarra por frío (${tMin!.round()}°C)');
    }
  } else if (tMin != null && tMin < 18) {
    final sweaters = available.where((g) => g.kind == 'sueter').toList();
    if (sweaters.isNotEmpty) {
      outfit.add(sweaters[seed % sweaters.length]);
      reasons.add('suéter por fresco (${tMin.round()}°C)');
    }
  }

  return OutfitSuggestion(garments: outfit, reason: reasons.join(' · '));
}
