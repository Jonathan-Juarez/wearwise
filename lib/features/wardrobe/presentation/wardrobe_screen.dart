import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/widgets/button_format.dart';
import '../../../core/widgets/container_format.dart';
import '../../app_state/app_state.dart';
import '../../plan/presentation/widgets/garment_figure.dart';
import '../../plan/presentation/widgets/status_widgets.dart';
import '../domain/garment.dart';
import 'widgets/garment_sheet.dart';
import 'widgets/stats_sheet.dart';

class WardrobeScreen extends ConsumerWidget {
  final AppDataState data;
  const WardrobeScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = data.activeGarments;
    final inactive = data.garments.where((g) => !g.isActive).toList();
    final grouped = <String, List<Garment>>{};
    for (final g in active) {
      grouped.putIfAbsent(g.category, () => <Garment>[]).add(g);
    }
    // Ordenar dentro de cada categoria por tipo de prenda y luego por orden de creacion.
    for (final list in grouped.values) {
      list.sort((a, b) {
        final ka = garmentKinds.indexOf(a.kind);
        final kb = garmentKinds.indexOf(b.kind);
        final kindCmp = (ka < 0 ? 99 : ka).compareTo(kb < 0 ? 99 : kb);
        if (kindCmp != 0) return kindCmp;
        final sortCmp = a.sort.compareTo(b.sort);
        return sortCmp != 0 ? sortCmp : a.id.compareTo(b.id);
      });
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        Row(
          children: [
            Expanded(child: Text('Prendas (${active.length})', style: Theme.of(context).textTheme.headlineSmall)),
            ButtonFormat(
              label: 'Estadísticas',
              kind: ButtonKind.secondary,
              onPressed: () => showStatsSheet(context, data),
            ),
            const SizedBox(width: 8),
            ButtonFormat(
              label: 'Agregar',
              icon: const AppIcon(AppIcon.add, size: 18),
              onPressed: () => showGarmentSheet(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final cat in garmentCategories)
          if (grouped[cat]?.isNotEmpty ?? false) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                '${categoryLabels[cat] ?? cat} (${grouped[cat]!.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ContainerFormat(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < grouped[cat]!.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _GarmentRow(
                      garment: grouped[cat]![i],
                      onTap: () => showGarmentSheet(context, ref, garment: grouped[cat]![i]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        if (inactive.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Inactivas (${inactive.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          Opacity(
            opacity: 0.72,
            child: ContainerFormat(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < inactive.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _GarmentRow(
                      garment: inactive[i],
                      onTap: () => showGarmentSheet(context, ref, garment: inactive[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _GarmentRow extends StatelessWidget {
  final Garment garment;
  final VoidCallback onTap;

  const _GarmentRow({required this.garment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            GarmentFigure(garment: garment, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(garment.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(kindLabels[garment.kind] ?? garment.kind, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: 8),
                      StatusDot(status: garment.status),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            UsesBadge(garment: garment),
          ],
        ),
      ),
    );
  }
}
