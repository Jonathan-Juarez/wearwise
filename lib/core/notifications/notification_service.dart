import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../features/plan/domain/plan_logic.dart';
import '../../features/plan/domain/plan_models.dart';
import '../../features/wardrobe/domain/garment.dart';
import '../weather/weather_service.dart';

// Servicio de notificaciones locales programadas sin Firebase.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _morningChannel = AndroidNotificationDetails(
    'wearwise_morning',
    'Atuendo diario',
    channelDescription: 'Recordatorio matutino con el atuendo del día.',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const _laundryChannel = AndroidNotificationDetails(
    'wearwise_laundry',
    'Lavandería',
    channelDescription: 'Recordatorio de entrega de ropa los miércoles y domingos.',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    tz_data.initializeTimeZones();
    await refreshTimezone();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  Future<void> refreshTimezone() async {
    if (kIsWeb) return;
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Mantiene la zona local actual si no se puede resolver el identificador.
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return false;
  }

  Future<bool> canScheduleExact() async {
    if (kIsWeb) return true;
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.canScheduleExactNotifications() ?? false;
  }

  Future<bool> requestExactAlarmPermission() async {
    if (kIsWeb) return false;
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;
    return await android.requestExactAlarmsPermission() ?? false;
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return AndroidScheduleMode.exactAllowWhileIdle;
    final canExact = await android.canScheduleExactNotifications() ?? false;
    return canExact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static int notificationIdFor(DateTime d, int kind) => (d.year * 10000 + d.month * 100 + d.day) * 10 + kind;

  static List<DateTime> computeWindowDates({
    required DateTime today,
    required String winStartKey,
    required String winEndKey,
    int daysAhead = 14,
  }) {
    final base = DateTime(today.year, today.month, today.day);
    final result = <DateTime>[];
    for (var offset = 0; offset < daysAhead; offset++) {
      final day = addDays(base, offset);
      final key = toDateKey(day);
      if (key.compareTo(winStartKey) < 0 || key.compareTo(winEndKey) > 0) continue;
      result.add(day);
    }
    return result;
  }

  int _idFor(DateTime d, int kind) => notificationIdFor(d, kind);

  static const _testInstantId = 999999;
  static const _testScheduledId = 999998;
  static const backupReminderId = 2001;

  static const _backupChannel = AndroidNotificationDetails(
    'wearwise_backup',
    'Respaldo local',
    channelDescription: 'Recordatorio periódico para exportar un respaldo de tus datos.',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  // Calcula la proxima fecha del recordatorio de respaldo (referencia + 14 dias a las 10:00).
  static DateTime computeBackupReminderTime({
    required DateTime now,
    required DateTime? firstUsedAt,
    required DateTime? lastBackupAt,
    int intervalDays = 14,
    int hour = 10,
    int minute = 0,
  }) {
    final reference = lastBackupAt ?? firstUsedAt ?? now;
    final target = DateTime(reference.year, reference.month, reference.day + intervalDays, hour, minute);
    if (target.isAfter(now)) return target;
    return DateTime(now.year, now.month, now.day + 1, hour, minute);
  }

  Future<void> scheduleBackupReminder({
    required DateTime? firstUsedAt,
    required DateTime? lastBackupAt,
  }) async {
    if (kIsWeb || (firstUsedAt == null && lastBackupAt == null)) return;
    await init();
    await refreshTimezone();
    final now = DateTime.now();
    final when = computeBackupReminderTime(
      now: now,
      firstUsedAt: firstUsedAt,
      lastBackupAt: lastBackupAt,
    );
    final mode = await _resolveScheduleMode();
    await _plugin.zonedSchedule(
      id: backupReminderId,
      title: 'Respalda tus datos de Wearwise',
      body: 'Han pasado 14 días sin exportar un respaldo local de tu ropa y planes.',
      scheduledDate: tz.TZDateTime.from(when.toUtc(), tz.UTC),
      notificationDetails: const NotificationDetails(android: _backupChannel, iOS: DarwinNotificationDetails()),
      androidScheduleMode: mode,
    );
  }

  Future<int> getPendingCount() async {
    if (kIsWeb) return 0;
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  Future<void> _cancelScheduledWindowIds() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final req in pending) {
      if (req.id != _testInstantId && req.id != _testScheduledId && req.id != backupReminderId) {
        await _plugin.cancel(id: req.id);
      }
    }
  }

  Future<void> showTestNotification({String? title, String? body}) async {
    if (kIsWeb) return;
    await init();
    await requestPermission();
    await _plugin.show(
      id: _testInstantId,
      title: title ?? 'Wearwise · Prueba',
      body: body ?? 'Las notificaciones locales están funcionando correctamente.',
      notificationDetails: const NotificationDetails(android: _morningChannel, iOS: DarwinNotificationDetails()),
    );
  }

  Future<void> scheduleTestIn15Seconds({String? title, String? body}) async {
    if (kIsWeb) return;
    await init();
    await refreshTimezone();
    await requestPermission();
    final canExact = await canScheduleExact();
    if (!canExact) {
      await requestExactAlarmPermission();
    }
    final mode = await _resolveScheduleMode();
    final when = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15));
    await _plugin.zonedSchedule(
      id: _testScheduledId,
      title: title ?? 'Wearwise · Prueba programada',
      body: body ?? 'Si ves esto con la app cerrada, las notificaciones funcionan.',
      scheduledDate: when,
      notificationDetails: const NotificationDetails(android: _morningChannel, iOS: DarwinNotificationDetails()),
      androidScheduleMode: mode,
    );
  }

  Future<void> rescheduleWindow({
    required List<Garment> garments,
    required List<PlanSlot> slots,
    required String startKey,
    required String endKey,
    String? notifStartKey,
    String? notifEndKey,
    int notifStartHour = 0,
    int notifStartMinute = 0,
    int notifEndHour = 23,
    int notifEndMinute = 59,
    int weekCount = 3,
    List<int> laundryDays = const [3, 7],
    required int morningHour,
    required int morningMinute,
    required int laundryHour,
    required int laundryMinute,
    Map<String, DayWeather> weatherByDate = const {},
  }) async {
    if (kIsWeb) return;
    await init();
    await refreshTimezone();
    await _cancelScheduledWindowIds();

    final winStartKey = notifStartKey ?? startKey;
    final winEndKey = notifEndKey ?? endKey;
    final now = tz.TZDateTime.now(tz.local);
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = toDateKey(today);
    final startD = parseDateKey(winStartKey);
    final endD = parseDateKey(winEndKey);
    final windowStart = tz.TZDateTime(tz.local, startD.year, startD.month, startD.day, notifStartHour, notifStartMinute);
    final windowEnd = tz.TZDateTime(tz.local, endD.year, endD.month, endD.day, notifEndHour, notifEndMinute);
    if (now.isAfter(windowEnd)) return;

    final sim = simulateLaundry(
      garments, slots, startKey, endKey,
      weekCount: weekCount, laundryDays: laundryDays,
      useCurrentState: true, fromKey: todayKey,
    );
    final mode = await _resolveScheduleMode();
    final dirtyNow = garments.where((g) => g.status == GarmentStatus.paraLavar).toList();

    final windowDates = computeWindowDates(today: today, winStartKey: winStartKey, winEndKey: winEndKey);
    for (final day in windowDates) {
      final isToday = day.year == today.year && day.month == today.month && day.day == today.day;
      final key = toDateKey(day);

      final morningTime = tz.TZDateTime(tz.local, day.year, day.month, day.day, morningHour, morningMinute);
      if (morningTime.isAfter(now) && !morningTime.isBefore(windowStart) && !morningTime.isAfter(windowEnd)) {
        final week = cycleWeek(day, startKey, weekCount: weekCount);
        final groups = outfitFor(garments, slots, weekdayMon(day), week)
            .where((g) => g.moment != 'dormir')
            .toList();
        final dayGarments = groups.isEmpty ? const <Garment>[] : groups.first.garments;
        final availableNames = dayGarments
            .where((g) => g.status != GarmentStatus.enLavanderia)
            .take(4)
            .map((g) => g.name)
            .join(', ');
        final inLaundryToday = dayGarments
            .where((g) => g.status == GarmentStatus.enLavanderia)
            .map((g) => g.name)
            .toList();
        final w = weatherByDate[key];
        final weatherSuffix = w != null ? ' · ${w.shortLabel}' : '';
        final body = dayGarments.isEmpty
            ? 'Hoy: día libre$weatherSuffix'
            : inLaundryToday.isEmpty
                ? 'Hoy: $availableNames$weatherSuffix'
                : 'Hoy: $availableNames (en lavandería: ${inLaundryToday.join(', ')})$weatherSuffix';
        await _plugin.zonedSchedule(
          id: _idFor(day, 1),
          title: 'Wearwise · Semana $week',
          body: body,
          scheduledDate: morningTime,
          notificationDetails: const NotificationDetails(android: _morningChannel, iOS: DarwinNotificationDetails()),
          androidScheduleMode: mode,
        );
      }

      if (laundryDays.contains(day.weekday)) {
        final laundryTime = tz.TZDateTime(tz.local, day.year, day.month, day.day, laundryHour, laundryMinute);
        if (laundryTime.isAfter(now) && !laundryTime.isBefore(windowStart) && !laundryTime.isAfter(windowEnd)) {
          final planned = sim.deliveries.where((d) => d.dateKey == key).firstOrNull?.garments ?? const <Garment>[];
          final names = <String>{
            ...planned.where((g) => g.status != GarmentStatus.enLavanderia).map((g) => g.name),
            if (isToday) ...dirtyNow.map((g) => g.name),
          };
          await _plugin.zonedSchedule(
            id: _idFor(day, 2),
            title: names.isEmpty ? 'Lavandería hoy' : 'Entregar lavandería (${names.length})',
            body: names.isEmpty
                ? 'Hoy no hay prendas para llevar a lavandería.'
                : names.join(', '),
            scheduledDate: laundryTime,
            notificationDetails: const NotificationDetails(android: _laundryChannel, iOS: DarwinNotificationDetails()),
            androidScheduleMode: mode,
          );
        }
      }
    }
  }
}
