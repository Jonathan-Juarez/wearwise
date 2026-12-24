import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path/path.dart' as p;
import '../../core/backup/backup_service.dart';
import '../../core/database/app_database.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/result/result.dart';
import '../../core/weather/weather_service.dart';
import '../plan/domain/plan_logic.dart';
import '../plan/domain/plan_models.dart';
import 'app_state.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final appStateProvider = NotifierProvider<AppStateNotifier, AppDataState>(AppStateNotifier.new);

class AppStateNotifier extends Notifier<AppDataState> {
  AppDatabase get _db => ref.read(appDatabaseProvider);

  @override
  AppDataState build() {
    Future.microtask(load);
    return const AppDataState(loading: true);
  }

  Map<String, DayWeather> _decodeWeather(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, DayWeather.fromJson(v as Map<String, dynamic>)));
    } catch (_) {
      return const {};
    }
  }

  Future<void> load({bool reschedule = true}) async {
    try {
      final periods = await _db.getAllPeriods();
      final active = periods.where((p) => p.isActive).firstOrNull ?? periods.firstOrNull;
      final activeId = active?.id;
      final garments = await _db.getAllGarments();
      final slots = await _db.getAllPlanSlots(periodId: activeId);
      final wearMarks = await _db.getAllWearMarks();
      final laundryEvents = await _db.getAllLaundryEvents(periodId: activeId);
      var settings = await _db.getAllSettings();
      // Registrar first_used_at solo cuando ya existen datos reales.
      if (garments.isNotEmpty && (settings['first_used_at'] ?? '').isEmpty) {
        final nowIso = DateTime.now().toIso8601String();
        await _db.setSetting('first_used_at', nowIso);
        settings = {...settings, 'first_used_at': nowIso};
      }
      final cachedWeather = _decodeWeather(settings['weather_cache']);

      state = AppDataState(
        loading: false,
        periods: periods,
        garments: garments,
        slots: slots,
        wearMarks: wearMarks,
        laundryEvents: laundryEvents,
        settings: settings,
        weatherByDate: cachedWeather,
      );
      if (reschedule) {
        await refreshWeatherAndReschedule();
      }
    } catch (_) {
      state = state.copyWith(loading: false, error: 'No se pudo cargar tu plan local.');
    }
  }

  Future<bool> useGpsForWeather() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(error: 'Activa la ubicación del teléfono para obtener el clima.');
        return false;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        state = state.copyWith(error: 'Permiso de ubicación denegado. Puedes activarlo en Ajustes.');
        return false;
      }
      Position pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 8)),
        );
      } catch (_) {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 8)),
        );
      }
      final cityName = await WeatherService.reverseGeocodeCity(pos.latitude, pos.longitude) ?? 'Ubicación GPS';
      final p = state.activePeriod;
      await _db.updatePeriodRow(PeriodConfig(
        id: p.id, name: p.name, startDate: p.startDate, endDate: p.endDate,
        weekCount: p.weekCount, laundryDays: p.laundryDays, city: cityName,
        lat: pos.latitude, lon: pos.longitude, costPerKg: p.costPerKg, isActive: p.isActive,
      ));
      await load();
      return true;
    } catch (_) {
      state = state.copyWith(error: 'No se pudo obtener tu ubicación actual.');
      return false;
    }
  }

  Future<void> refreshWeatherAndReschedule() async {
    final p = state.activePeriod;
    var weather = state.weatherByDate;
    if (p.lat != null && p.lon != null) {
      final fresh = await WeatherService.fetchForecast(lat: p.lat!, lon: p.lon!);
      if (fresh.isNotEmpty) {
        weather = fresh;
        final encoded = jsonEncode(fresh.map((k, v) => MapEntry(k, v.toJson())));
        await _db.setSetting('weather_cache', encoded);
        state = state.copyWith(weatherByDate: fresh);
      }
    }
    await rescheduleNotifications(weatherOverride: weather);
  }

  Future<void> rescheduleNotifications({Map<String, DayWeather>? weatherOverride}) async {
    try {
      await NotificationService.instance.rescheduleWindow(
        garments: state.activeGarments,
        slots: state.slots,
        startKey: state.startDate,
        endKey: state.endDate,
        notifStartKey: state.notifStartDate,
        notifEndKey: state.notifEndDate,
        notifStartHour: state.notifStartHour,
        notifStartMinute: state.notifStartMinute,
        notifEndHour: state.notifEndHour,
        notifEndMinute: state.notifEndMinute,
        weekCount: state.weekCount,
        laundryDays: state.laundryDays,
        morningHour: state.notificationHour,
        morningMinute: state.notificationMinute,
        laundryHour: state.laundryHour,
        laundryMinute: state.laundryMinute,
        weatherByDate: weatherOverride ?? state.weatherByDate,
      );
      await NotificationService.instance.scheduleBackupReminder(
        firstUsedAt: state.firstUsedAt,
        lastBackupAt: state.lastBackupAt,
      );
    } catch (_) {
      // Fallos de alarma exacta no deben bloquear el flujo principal.
    }
  }

  Future<Result<String?>> exportBackup() async {
    final res = await BackupService.instance.exportBackup(_db);
    if (res is Ok<String?> && res.value != null) {
      final nowIso = DateTime.now().toIso8601String();
      await _db.setSetting('last_backup_at', nowIso);
      final nextSettings = {...state.settings, 'last_backup_at': nowIso};
      state = state.copyWith(settings: nextSettings);
      await NotificationService.instance.scheduleBackupReminder(
        firstUsedAt: state.firstUsedAt,
        lastBackupAt: state.lastBackupAt,
      );
    }
    return res;
  }

  Future<Result<bool?>> importBackup() async {
    final res = await BackupService.instance.importBackup(
      closeActiveDb: () async {
        await _db.close();
      },
      onDatabaseReplaced: (photosDir) async {
        ref.invalidate(appDatabaseProvider);
        final reopened = ref.read(appDatabaseProvider);
        await reopened.relinkPhotoPaths(
          photosDir,
          p.basename,
          (path) => File(path).existsSync(),
        );
      },
    );
    if (res is Ok<bool?> && res.value == true) {
      await load();
    }
    return res;
  }

  void clearError() => state = state.copyWith(clearError: true);

  Future<void> markMomentWorn({
    required String date, required String moment,
    required List<int> garmentIds, required bool worn,
  }) async {
    final now = DateTime.now();
    final todayKey = toDateKey(DateTime(now.year, now.month, now.day));
    if (date != todayKey || date.compareTo(state.startDate) < 0 || date.compareTo(state.endDate) > 0) {
      state = state.copyWith(error: 'Solo puedes marcar prendas usadas el día de hoy dentro del periodo.');
      return;
    }
    try {
      await _db.markMomentWorn(date: date, moment: moment, garmentIds: garmentIds, worn: worn);
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo actualizar el registro de uso.');
    }
  }

  // Reemplaza la seleccion de un momento hoy deshaciendo las prendas previas.
  Future<void> replaceMomentWorn({
    required String date, required String moment,
    required List<int> newGarmentIds,
  }) async {
    final now = DateTime.now();
    final todayKey = toDateKey(DateTime(now.year, now.month, now.day));
    if (date != todayKey || date.compareTo(state.startDate) < 0 || date.compareTo(state.endDate) > 0) {
      state = state.copyWith(error: 'Solo puedes marcar prendas usadas el día de hoy dentro del periodo.');
      return;
    }
    try {
      final existing = state.wearMarks
          .where((m) => m.date == date && m.moment == moment)
          .firstOrNull;
      if (existing != null && existing.garmentIds.isNotEmpty) {
        await _db.markMomentWorn(
          date: date, moment: moment, garmentIds: existing.garmentIds, worn: false,
        );
      }
      if (newGarmentIds.isNotEmpty) {
        await _db.markMomentWorn(
          date: date, moment: moment, garmentIds: newGarmentIds, worn: true,
        );
      }
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo reemplazar el atuendo de hoy.');
    }
  }

  Future<void> sendToLaundry({
    required List<int> ids, required String deliveredOn, required String returnOn,
    double? weightKg,
  }) async {
    final cost = weightKg != null ? weightKg * state.costPerKg : null;
    try {
      await _db.sendToLaundry(
        periodId: state.activePeriod.id,
        ids: ids, deliveredOn: deliveredOn, returnOn: returnOn,
        weightKg: weightKg, cost: cost,
      );
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo registrar la entrega a lavandería.');
    }
  }

  Future<void> receiveFromLaundry(List<int> ids) async {
    try {
      await _db.receiveFromLaundry(ids);
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo registrar el regreso de lavandería.');
    }
  }

  Future<void> addGarment({
    required String name, required String kind, required String category,
    required String color, String? color2, required String pattern,
    required int maxUses, String note = '', String? photoPath,
    String? designMap, bool isActive = true,
  }) async {
    try {
      await _db.insertGarment(
        name: name, kind: kind, category: category, color: color,
        color2: color2, pattern: pattern, maxUses: maxUses, note: note,
        photoPath: photoPath, designMap: designMap, isActive: isActive,
      );
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo agregar la prenda.');
    }
  }

  Future<void> updateGarment({
    required int id, required String name, required String kind, required String category,
    required String color, String? color2, required String pattern,
    required int maxUses, String note = '', String? photoPath, bool updatePhoto = false,
    String? designMap, bool updateDesign = false, bool? isActive,
  }) async {
    try {
      await _db.updateGarmentRow(
        id: id, name: name, kind: kind, category: category, color: color,
        color2: color2, pattern: pattern, maxUses: maxUses, note: note,
        photoPath: photoPath, updatePhoto: updatePhoto,
        designMap: designMap, updateDesign: updateDesign, isActive: isActive,
      );
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo guardar la prenda.');
    }
  }

  Future<void> deleteGarment(int id, {String? photoPath}) async {
    try {
      await _db.deleteGarmentWithSlots(id);
      if (photoPath != null && photoPath.isNotEmpty) {
        final f = File(photoPath);
        if (await f.exists()) await f.delete();
      }
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo eliminar la prenda.');
    }
  }

  Future<void> updatePeriod(String startDate, String endDate) async {
    final p = state.activePeriod;
    try {
      await _db.updatePeriodRow(PeriodConfig(
        id: p.id, name: p.name, startDate: startDate, endDate: endDate,
        weekCount: p.weekCount, laundryDays: p.laundryDays, city: p.city,
        lat: p.lat, lon: p.lon, costPerKg: p.costPerKg, isActive: p.isActive,
      ));
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudieron guardar las fechas del periodo.');
    }
  }

  Future<void> updateActivePeriodMeta({String? city, double? costPerKg}) async {
    final p = state.activePeriod;
    final cityChanged = city != null && city.trim() != p.city.trim();
    try {
      await _db.updatePeriodRow(PeriodConfig(
        id: p.id, name: p.name, startDate: p.startDate, endDate: p.endDate,
        weekCount: p.weekCount, laundryDays: p.laundryDays,
        city: city?.trim() ?? p.city,
        lat: cityChanged ? null : p.lat,
        lon: cityChanged ? null : p.lon,
        costPerKg: costPerKg ?? p.costPerKg,
        isActive: p.isActive,
      ));
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo actualizar el periodo activo.');
    }
  }

  Future<void> createPeriod({
    required String name, required String startDate, required String endDate,
    String city = '', double costPerKg = 18.0, bool setActive = true,
  }) async {
    try {
      await _db.insertPeriod(
        name: name, startDate: startDate, endDate: endDate,
        city: city, costPerKg: costPerKg, setActive: setActive,
      );
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo crear el periodo.');
    }
  }

  Future<void> activatePeriod(int periodId) async {
    try {
      await _db.activatePeriod(periodId);
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo cambiar de periodo.');
    }
  }

  Future<void> deletePeriod(int periodId) async {
    if (state.periods.length <= 1) return;
    try {
      await _db.deletePeriod(periodId);
      final remaining = await _db.getAllPeriods();
      if (remaining.isNotEmpty && !remaining.any((p) => p.isActive)) {
        await _db.activatePeriod(remaining.first.id);
      }
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo eliminar el periodo.');
    }
  }

  Future<void> updateNotificationWindow({
    required String startDate, required String endDate,
    required int startHour, required int startMinute,
    required int endHour, required int endMinute,
  }) async {
    try {
      await _db.setSettings({
        'notif_start_date': startDate, 'notif_end_date': endDate,
        'notif_start_hour': '$startHour', 'notif_start_minute': '$startMinute',
        'notif_end_hour': '$endHour', 'notif_end_minute': '$endMinute',
      });
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo guardar el rango de notificaciones.');
    }
  }

  Future<void> updateLaundryDays(List<int> days) async {
    final cleaned = days.toSet().where((d) => d >= 1 && d <= 7).toList()..sort();
    if (cleaned.isEmpty) return;
    final p = state.activePeriod;
    try {
      await _db.updatePeriodRow(PeriodConfig(
        id: p.id, name: p.name, startDate: p.startDate, endDate: p.endDate,
        weekCount: p.weekCount, laundryDays: cleaned.join(','), city: p.city,
        lat: p.lat, lon: p.lon, costPerKg: p.costPerKg, isActive: p.isActive,
      ));
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudieron guardar los días de lavandería.');
    }
  }

  Future<void> addWeek() async {
    final p = state.activePeriod;
    final next = (p.weekCount + 1).clamp(1, 12);
    if (next == p.weekCount) return;
    try {
      await _db.updatePeriodRow(PeriodConfig(
        id: p.id, name: p.name, startDate: p.startDate, endDate: p.endDate,
        weekCount: next, laundryDays: p.laundryDays, city: p.city,
        lat: p.lat, lon: p.lon, costPerKg: p.costPerKg, isActive: p.isActive,
      ));
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo agregar la semana.');
    }
  }

  Future<void> removeLastWeek() async {
    final p = state.activePeriod;
    if (p.weekCount <= 1) return;
    final removed = p.weekCount;
    try {
      await _db.deleteWeekSlots(p.id, removed);
      await _db.updatePeriodRow(PeriodConfig(
        id: p.id, name: p.name, startDate: p.startDate, endDate: p.endDate,
        weekCount: removed - 1, laundryDays: p.laundryDays, city: p.city,
        lat: p.lat, lon: p.lon, costPerKg: p.costPerKg, isActive: p.isActive,
      ));
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo quitar la semana.');
    }
  }

  Future<void> updateNotificationTime({required int hour, required int minute, bool isLaundry = false}) async {
    try {
      await _db.setSettings(isLaundry
          ? {'laundry_hour': '$hour', 'laundry_minute': '$minute'}
          : {'notification_hour': '$hour', 'notification_minute': '$minute'});
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo guardar la hora de notificación.');
    }
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    state = state.copyWith(settings: {...state.settings, 'theme_mode': raw});
    try {
      await _db.setSetting('theme_mode', raw);
    } catch (_) {
      state = state.copyWith(error: 'No se pudo cambiar el tema.');
    }
  }

  Future<void> updateGlassEnabled(bool enabled) async {
    final raw = enabled ? 'true' : 'false';
    state = state.copyWith(settings: {...state.settings, 'glass_effect': raw});
    try {
      await _db.setSetting('glass_effect', raw);
    } catch (_) {
      state = state.copyWith(error: 'No se pudo cambiar el efecto vidrio.');
    }
  }

  Future<void> resetCounters() async {
    try {
      await _db.resetCounters();
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudieron reiniciar los contadores.');
    }
  }

  Future<void> replaceMomentPlan({
    required int week, required int weekday,
    required String moment, required List<int> garmentIds,
  }) async {
    try {
      await _db.replaceMomentPlan(
        periodId: state.activePeriod.id,
        week: week, weekday: weekday, moment: moment, garmentIds: garmentIds,
      );
      await load();
    } catch (_) {
      state = state.copyWith(error: 'No se pudo actualizar el atuendo del plan.');
    }
  }
}
