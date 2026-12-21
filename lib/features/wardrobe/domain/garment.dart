import 'package:equatable/equatable.dart';

enum GarmentStatus { disponible, paraLavar, enLavanderia }

GarmentStatus parseGarmentStatus(String raw) => switch (raw) {
  'para_lavar' => GarmentStatus.paraLavar,
  'en_lavanderia' => GarmentStatus.enLavanderia,
  _ => GarmentStatus.disponible,
};

String garmentStatusToDb(GarmentStatus status) => switch (status) {
  GarmentStatus.paraLavar => 'para_lavar',
  GarmentStatus.enLavanderia => 'en_lavanderia',
  GarmentStatus.disponible => 'disponible',
};

// Calcula el estado operativo conservando si la prenda esta en lavanderia.
GarmentStatus statusFor({required int uses, required int maxUses, required GarmentStatus current}) {
  if (current == GarmentStatus.enLavanderia) return current;
  if (maxUses > 0 && uses >= maxUses) return GarmentStatus.paraLavar;
  return GarmentStatus.disponible;
}

const garmentKinds = [
  'playera', 'manga_larga', 'camisa', 'pantalon', 'shorts', 'sueter',
  'chamarra', 'saco', 'corbata', 'zapatos', 'toalla', 'otro',
];

const garmentCategories = ['casual', 'iglesia', 'escuela', 'dormir', 'casa'];

const garmentPatterns = [
  'solido', 'diseno', 'mezclilla', 'dos_tonos', 'logo', 'linea', 'cuadritos', 'rombos',
];

const kindLabels = <String, String>{
  'playera': 'Playera', 'manga_larga': 'Manga larga', 'camisa': 'Camisa',
  'pantalon': 'Pantalón', 'shorts': 'Shorts', 'sueter': 'Suéter',
  'chamarra': 'Chamarra', 'saco': 'Saco', 'corbata': 'Corbata',
  'zapatos': 'Zapatos', 'toalla': 'Toalla', 'otro': 'Otro',
};

const categoryLabels = <String, String>{
  'casual': 'Casual', 'iglesia': 'Iglesia / formal', 'escuela': 'Escuela',
  'dormir': 'Dormir', 'casa': 'Casa',
};

const patternLabels = <String, String>{
  'solido': 'Color sólido', 'diseno': 'Con diseño', 'mezclilla': 'Mezclilla',
  'dos_tonos': 'Dos tonos', 'logo': 'Logo pequeño', 'linea': 'Línea de color',
  'cuadritos': 'Cuadritos al frente', 'rombos': 'Rombos al frente',
};

class Garment extends Equatable {
  final int id;
  final String name;
  final String kind;
  final String category;
  final String color;
  final String? color2;
  final String pattern;
  final int maxUses;
  final int uses;
  final GarmentStatus status;
  final String note;
  final String? deliveredOn;
  final String? returnOn;
  final String? photoPath;
  final String? designMap;
  final bool isActive;
  final int sort;

  const Garment({
    required this.id, required this.name, required this.kind, required this.category,
    required this.color, this.color2, this.pattern = 'solido', required this.maxUses,
    this.uses = 0, this.status = GarmentStatus.disponible, this.note = '',
    this.deliveredOn, this.returnOn, this.photoPath, this.designMap,
    this.isActive = true, this.sort = 0,
  });

  @override
  List<Object?> get props => [
    id, name, kind, category, color, color2, pattern, maxUses, uses,
    status, note, deliveredOn, returnOn, photoPath, designMap, isActive, sort,
  ];
}
