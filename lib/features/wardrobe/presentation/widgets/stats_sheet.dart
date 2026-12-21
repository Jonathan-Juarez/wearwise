import 'package:flutter/material.dart';
import '../../../../core/widgets/bottom_sheet_format.dart';
import '../../../app_state/app_state.dart';
import '../../../plan/presentation/widgets/garment_figure.dart';

Future<void> showStatsSheet(BuildContext context, AppDataState data) {
  return showBottomSheetFormat(
    context: context,
    title: 'Estadísticas de uso',
    builder: (ctx) => _StatsContent(data: data),
  );
}

class _StatsContent extends StatelessWidget {
  final AppDataState data;
  const _StatsContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final usesById = <int, int>{for (final g in data.garments) g.id: 0};
    for (final m in data.wearMarks) {
      for (final id in m.garmentIds) {
        if (usesById.containsKey(id)) usesById[id] = usesById[id]! + 1;
      }
    }
    final usedGarments = data.garments
        .where((g) => (usesById[g.id] ?? 0) > 0)
        .toList()
      ..sort((a, b) => (usesById[b.id] ?? 0).compareTo(usesById[a.id] ?? 0));
    final totalUses = usesById.values.fold<int>(0, (a, b) => a + b);
    final totalCost = data.totalLaundryCost;

    final mostUsed = usedGarments.isNotEmpty ? usedGarments.first : null;
    final leastUsed = usedGarments.length > 1 ? usedGarments.last : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _StatTile(label: 'Usos totales', value: '$totalUses')),
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                label: 'Gasto lavandería',
                value: '\$${totalCost.toStringAsFixed(0)}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (totalUses == 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Aún no has marcado prendas usadas. Las estadísticas aparecerán conforme registres tus atuendos.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else ...[
          if (mostUsed != null) ...[
            Text('Más usada', style: Theme.of(context).textTheme.labelLarge),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: GarmentFigure(garment: mostUsed, size: 38),
              title: Text(mostUsed.name),
              trailing: Text(
                '${usesById[mostUsed.id] ?? 0} ${(usesById[mostUsed.id] ?? 0) == 1 ? 'uso' : 'usos'}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
          if (leastUsed != null) ...[
            const Divider(height: 1),
            const SizedBox(height: 8),
            Text('Menos usada', style: Theme.of(context).textTheme.labelLarge),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: GarmentFigure(garment: leastUsed, size: 38),
              title: Text(leastUsed.name),
              trailing: Text(
                '${usesById[leastUsed.id] ?? 0} ${(usesById[leastUsed.id] ?? 0) == 1 ? 'uso' : 'usos'}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          Text('Usos por prenda', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          for (final g in usedGarments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  GarmentFigure(garment: g, size: 30),
                  const SizedBox(width: 10),
                  Expanded(child: Text(g.name, style: Theme.of(context).textTheme.bodyMedium)),
                  Text('${usesById[g.id] ?? 0}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
