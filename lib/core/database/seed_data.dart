// Semilla vacia para el repositorio publico; los datos personales van en seed_data.local.dart.
typedef SeedGarmentDef = ({
  String key, String name, String kind, String category,
  String color, String? color2, String pattern, int maxUses, String note,
});

const seedGarments = <SeedGarmentDef>[];

typedef SeedSlotDef = ({int week, int weekday, String moment, String key});

List<SeedSlotDef> buildSeedSlots() => const [];

const defaultSettings = <String, String>{
  'seeded': '1',
  'start_date': '2027-01-10',
  'end_date': '2027-03-22',
  'notification_hour': '5',
  'notification_minute': '30',
  'laundry_hour': '16',
  'laundry_minute': '0',
  'theme_mode': 'system',
};
