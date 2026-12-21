import 'package:flutter_test/flutter_test.dart';
import 'package:wearwise/features/plan/domain/plan_logic.dart';
import 'package:wearwise/features/plan/domain/plan_models.dart';
import 'package:wearwise/features/wardrobe/domain/garment.dart';

void main() {
  test('cycleWeek maps Sunday before anchor and repeats 1-2-3', () {
    expect(cycleWeek(parseDateKey('2027-01-10'), '2027-01-10'), 1);
    expect(cycleWeek(parseDateKey('2027-01-11'), '2027-01-10'), 1);
    expect(cycleWeek(parseDateKey('2027-01-18'), '2027-01-10'), 2);
    expect(cycleWeek(parseDateKey('2027-01-25'), '2027-01-10'), 3);
    expect(cycleWeek(parseDateKey('2027-02-01'), '2027-01-10'), 1);
  });

  test('simulateLaundry schedules deliveries with 0 clashes on generic fixture', () {
    const garments = [
      Garment(id: 1, name: 'Playera A', kind: 'playera', category: 'casual', color: '#1E4A7A', maxUses: 2),
      Garment(id: 2, name: 'Pantalón A', kind: 'pantalon', category: 'casual', color: '#232326', maxUses: 4),
    ];
    const slots = [
      PlanSlot(id: 1, week: 0, weekday: 1, moment: 'dia', garmentId: 1),
      PlanSlot(id: 2, week: 0, weekday: 3, moment: 'dia', garmentId: 1),
      PlanSlot(id: 3, week: 0, weekday: 1, moment: 'dia', garmentId: 2),
      PlanSlot(id: 4, week: 0, weekday: 3, moment: 'dia', garmentId: 2),
    ];
    final result = simulateLaundry(garments, slots, '2027-01-10', '2027-02-10');
    expect(result.clashes, isEmpty);
    expect(result.deliveries, isNotEmpty);
  });

  test('empty period with no slots produces 0 deliveries', () {
    const garments = [
      Garment(id: 1, name: 'Pans dormir', kind: 'pantalon', category: 'dormir', color: '#3E4A5A', maxUses: 6),
      Garment(id: 2, name: 'Shorts dormir', kind: 'shorts', category: 'dormir', color: '#2E7D4F', maxUses: 6),
    ];
    final result = simulateLaundry(garments, const [], '2027-01-10', '2027-03-22', useCurrentState: true);
    expect(result.deliveries, isEmpty);
    expect(result.clashes, isEmpty);
  });
}
