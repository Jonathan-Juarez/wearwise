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
    if (android == null) return AndroidScheduleMode.alarmClock;
    final canExact = await android.canScheduleExactNotifications() ?? false;
    return canExact ? AndroidScheduleMode.alarmClock : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  int _idFor(DateTime d, int kind) => (d.year * 10000 + d.month * 100 + d.day) * 10 + kind;

  static const _testInstantId = 999999;
  static const _testScheduledId = 999998;

  Future<int> getPendingCount() async {
    if (kIsWeb) return 0;
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  Future<void> _cancelScheduledWindowIds() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final req in pending) {
      if (req.id != _testInstantId && req.id != _testScheduledId) {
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

    for (var offset = 0; offset < 14; offset++) {
      final day = addDays(today, offset);
      final key = toDateKey(day);
      if (key.compareTo(winStartKey) < 0 || key.compareTo(winEndKey) > 0) continue;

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
            if (offset == 0) ...dirtyNow.map((g) => g.name),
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
