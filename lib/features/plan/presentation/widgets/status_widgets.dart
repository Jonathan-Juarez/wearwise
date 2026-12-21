import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../wardrobe/domain/garment.dart';

// Punto semantico discreto para estados operativos.
class StatusDot extends StatelessWidget {
  final GarmentStatus status;
  final bool showLabel;

  const StatusDot({super.key, required this.status, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      GarmentStatus.enLavanderia => (AppColor.primary(context), 'En lavandería'),
      GarmentStatus.paraLavar => (AppColor.warn(context), 'Para lavar'),
      GarmentStatus.disponible => (AppColor.ok(context), 'Disponible'),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

// Contador compacto de usos en texto o puntos para prendas con maxUses > 0.
class UsesBadge extends StatelessWidget {
  final Garment garment;

  const UsesBadge({super.key, required this.garment});

  @override
  Widget build(BuildContext context) {
    if (garment.maxUses <= 0) {
      return Text('Sin contador', style: Theme.of(context).textTheme.bodySmall);
    }
    final scheme = Theme.of(context).colorScheme;
    final full = garment.uses >= garment.maxUses;
    final fill = garment.status == GarmentStatus.enLavanderia
        ? AppColor.primary(context)
        : full
            ? AppColor.warn(context)
            : scheme.onSurface;
    if (garment.maxUses > 6) {
      return Text(
        '${garment.uses}/${garment.maxUses}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: full ? AppColor.warn(context) : scheme.onSurfaceVariant),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < garment.maxUses; i++) ...[
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < garment.uses ? fill : Colors.transparent,
              border: Border.all(color: i < garment.uses ? fill : scheme.onSurface.withValues(alpha: 0.28)),
            ),
          ),
          if (i < garment.maxUses - 1) const SizedBox(width: 3),
        ],
      ],
    );
  }
}
