import 'package:flutter/material.dart';
import '../../core/weather/weather_service.dart';
import '../plan/domain/plan_models.dart';
import '../wardrobe/domain/garment.dart';

class AppDataState {
  final bool loading;
  final String? error;
  final List<PeriodConfig> periods;
  final List<Garment> garments;
  final List<PlanSlot> slots;
  final List<WearMark> wearMarks;
  final List<LaundryEvent> laundryEvents;
  final Map<String, String> settings;
  final Map<String, DayWeather> weatherByDate;

  const AppDataState({
    this.loading = true,
    this.error,
    this.periods = const [],
    this.garments = const [],
    this.slots = const [],
    this.wearMarks = const [],
    this.laundryEvents = const [],
    this.settings = const {},
    this.weatherByDate = const {},
  });

  PeriodConfig get activePeriod {
    final active = periods.where((p) => p.isActive).firstOrNull;
    if (active != null) return active;
    if (periods.isNotEmpty) return periods.first;
    return PeriodConfig(
      id: 1,
      name: 'Universidad',
      startDate: settings['start_date'] ?? '2027-01-10',
      endDate: settings['end_date'] ?? '2027-03-22',
      weekCount: (int.tryParse(settings['week_count'] ?? '3') ?? 3).clamp(1, 12),
      laundryDays: settings['laundry_days'] ?? '3,7',
    );
  }

  String get startDate => activePeriod.startDate;
  String get endDate => activePeriod.endDate;
  int get weekCount => activePeriod.weekCount.clamp(1, 12);
  List<int> get laundryDays => activePeriod.parsedLaundryDays;
  double get costPerKg => activePeriod.costPerKg;
  double get totalLaundryCost => laundryEvents.fold(0.0, (sum, e) => sum + (e.cost ?? 0.0));
  List<Garment> get activeGarments => garments.where((g) => g.isActive).toList();

  String get notifStartDate => settings['notif_start_date'] ?? startDate;
  String get notifEndDate => settings['notif_end_date'] ?? endDate;
  int get notifStartHour => int.tryParse(settings['notif_start_hour'] ?? '0') ?? 0;
  int get notifStartMinute => int.tryParse(settings['notif_start_minute'] ?? '0') ?? 0;
  int get notifEndHour => int.tryParse(settings['notif_end_hour'] ?? '23') ?? 23;
  int get notifEndMinute => int.tryParse(settings['notif_end_minute'] ?? '59') ?? 59;
  int get notificationHour => int.tryParse(settings['notification_hour'] ?? '5') ?? 5;
  int get notificationMinute => int.tryParse(settings['notification_minute'] ?? '30') ?? 30;
  int get laundryHour => int.tryParse(settings['laundry_hour'] ?? '16') ?? 16;
  int get laundryMinute => int.tryParse(settings['laundry_minute'] ?? '0') ?? 0;

  ThemeMode get themeMode => switch (settings['theme_mode']) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  bool get glassEnabled => settings['glass_effect'] == 'true';

  DateTime? get firstUsedAt => DateTime.tryParse(settings['first_used_at'] ?? '');
  DateTime? get lastBackupAt => DateTime.tryParse(settings['last_backup_at'] ?? '');

  AppDataState copyWith({
    bool? loading, String? error, bool clearError = false,
    List<PeriodConfig>? periods, List<Garment>? garments,
    List<PlanSlot>? slots, List<WearMark>? wearMarks,
    List<LaundryEvent>? laundryEvents, Map<String, String>? settings,
    Map<String, DayWeather>? weatherByDate,
  }) => AppDataState(
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    periods: periods ?? this.periods,
    garments: garments ?? this.garments,
    slots: slots ?? this.slots,
    wearMarks: wearMarks ?? this.wearMarks,
    laundryEvents: laundryEvents ?? this.laundryEvents,
    settings: settings ?? this.settings,
    weatherByDate: weatherByDate ?? this.weatherByDate,
  );
}
