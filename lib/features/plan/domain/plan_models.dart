import 'package:equatable/equatable.dart';

const momentOrder = ['manana', 'dia', 'tarde', 'noche', 'dormir'];

const momentLabels = <String, String>{
  'manana': 'Mañana', 'dia': 'Todo el día', 'tarde': 'Tarde',
  'noche': 'Noche', 'dormir': 'Dormir',
};

const weekdayNames = [
  'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo',
];

String weekLabel(int week) => 'Semana $week';

class PeriodConfig extends Equatable {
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

  const PeriodConfig({
    required this.id, required this.name, required this.startDate, required this.endDate,
    this.weekCount = 3, this.laundryDays = '3,7', this.city = '',
    this.lat, this.lon, this.costPerKg = 18.0, this.isActive = false,
  });

  List<int> get parsedLaundryDays {
    final parsed = laundryDays
        .split(',')
        .map((s) => int.tryParse(s.trim()))
        .whereType<int>()
        .where((d) => d >= 1 && d <= 7)
        .toSet()
        .toList()
      ..sort();
    return parsed.isEmpty ? const [3, 7] : parsed;
  }

  @override
  List<Object?> get props => [id, name, startDate, endDate, weekCount, laundryDays, city, lat, lon, costPerKg, isActive];
}

class PlanSlot extends Equatable {
  final int id;
  final int periodId;
  final int week;
  final int weekday;
  final String moment;
  final int garmentId;
  final int sort;
  final int optional;

  const PlanSlot({
    required this.id, this.periodId = 1, required this.week, required this.weekday,
    required this.moment, required this.garmentId, this.sort = 0, this.optional = 0,
  });

  @override
  List<Object?> get props => [id, periodId, week, weekday, moment, garmentId, sort, optional];
}

class WearMark extends Equatable {
  final int id;
  final String date;
  final String moment;
  final List<int> garmentIds;

  const WearMark({
    required this.id, required this.date, required this.moment, required this.garmentIds,
  });

  @override
  List<Object?> get props => [id, date, moment, garmentIds];
}

class LaundryEvent extends Equatable {
  final int id;
  final int periodId;
  final String deliveryDate;
  final String returnDate;
  final List<int> garmentIds;
  final double? weightKg;
  final double? cost;
  final bool received;

  const LaundryEvent({
    required this.id, this.periodId = 1, required this.deliveryDate, required this.returnDate,
    required this.garmentIds, this.weightKg, this.cost, this.received = false,
  });

  @override
  List<Object?> get props => [id, periodId, deliveryDate, returnDate, garmentIds, weightKg, cost, received];
}
