import 'package:flutter_test/flutter_test.dart';
import 'package:wearwise/core/weather/weather_service.dart';
import 'package:wearwise/features/plan/domain/outfit_suggester.dart';
import 'package:wearwise/features/plan/domain/plan_models.dart';
import 'package:wearwise/features/wardrobe/domain/garment.dart';

void main() {
  test('suggestOutfit avoids dirty, laundry, and clashing planned garments', () {
    const garments = [
      Garment(id: 1, name: 'Playera limpia', kind: 'playera', category: 'casual', color: '#F7F7F2', maxUses: 2, uses: 0, status: GarmentStatus.disponible),
      Garment(id: 2, name: 'Playera sucia', kind: 'playera', category: 'casual', color: '#1E4A7A', maxUses: 2, uses: 2, status: GarmentStatus.paraLavar),
      Garment(id: 3, name: 'Playera lavandería', kind: 'playera', category: 'casual', color: '#14532D', maxUses: 2, uses: 0, status: GarmentStatus.enLavanderia),
      Garment(id: 4, name: 'Pantalón negro', kind: 'pantalon', category: 'casual', color: '#232326', maxUses: 4, uses: 0, status: GarmentStatus.disponible),
      Garment(id: 5, name: 'Suéter gris', kind: 'sueter', category: 'casual', color: '#C7CCD4', maxUses: 10, uses: 0, status: GarmentStatus.disponible),
      Garment(id: 6, name: 'Playera reservada', kind: 'playera', category: 'casual', color: '#111111', maxUses: 2, uses: 1, status: GarmentStatus.disponible),
    ];
    // Lunes 2027-01-11 -> reservada se usa el martes 12 antes del miercoles 13.
    const slots = [PlanSlot(id: 1, week: 0, weekday: 2, moment: 'dia', garmentId: 6)];

    final cold = suggestOutfit(
      garments: garments,
      slots: slots,
      today: DateTime(2027, 1, 11),
      startKey: '2027-01-10',
      weather: const DayWeather(dateKey: '2027-01-11', tempMin: 14, tempMax: 22, condition: 'Nublado'),
    );
    expect(cold.garments.map((g) => g.id), containsAll([1, 4, 5]));
    expect(cold.garments.any((g) => g.id == 2 || g.id == 3 || g.id == 6), isFalse);
    expect(cold.reason, contains('sin choques'));

    final warm = suggestOutfit(garments: garments, tempCelsius: 25);
    expect(warm.garments.map((g) => g.id), containsAll([1, 4]));
    expect(warm.garments.any((g) => g.kind == 'sueter'), isFalse);
  });
}
