import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_color.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/button_format.dart';
import '../../../core/widgets/container_format.dart';
import '../../../core/widgets/dialog_format.dart';
import '../../app_state/app_state.dart';
import '../../app_state/app_state_riverpod.dart';
import '../domain/plan_logic.dart';
import '../domain/plan_models.dart';
import 'widgets/garment_figure.dart';
import 'widgets/plan_editor_sheet.dart';

class WeekScreen extends ConsumerStatefulWidget {
  final AppDataState data;
  const WeekScreen({super.key, required this.data});

  @override
  ConsumerState<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends ConsumerState<WeekScreen> {
  int? _week;

  void _openMomentEditor(int weekday, String moment, int week, {required bool isNew}) {
    final isFixed = !isNew && widget.data.slots.any(
      (s) => s.weekday == weekday && s.moment == moment && s.week == 0,
    );
    showPlanEditorSheet(
      context,
      ref: ref,
      weekday: weekday,
      initialMoment: moment,
      initialWeek: isFixed ? 0 : week,
      weekCount: widget.data.weekCount,
      isNew: isNew,
      garments: widget.data.activeGarments,
      slots: widget.data.slots,
    );
  }

  Future<void> _removeLastWeek() async {
    final last = widget.data.weekCount;
    if (last <= 1) return;
    final ok = await showDialogFormat(
      context: context,
      title: 'Quitar Semana $last',
      message: 'Se eliminarán las variantes exclusivas de la Semana $last. Las prendas fijas se conservan.',
      confirmLabel: 'Quitar semana',
      cancelLabel: 'Cancelar',
      isDanger: true,
    );
    if (ok == true && mounted) {
      if ((_week ?? 1) >= last) {
        setState(() => _week = last - 1);
      }
      await ref.read(appStateProvider.notifier).removeLastWeek();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final count = data.weekCount;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = parseDateKey(data.startDate);
    final defaultWeek = cycleWeek(
      today.isBefore(start) ? cycleAnchor(data.startDate) : today,
      data.startDate,
      weekCount: count,
    );
    final selectedWeek = (_week ?? defaultWeek).clamp(1, count);
    final ranges = weekRanges(data.startDate, data.endDate, weekCount: count);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(weekLabel(selectedWeek), style: Theme.of(context).textTheme.headlineSmall),
            ),
            IconButton(
              onPressed: count > 1 ? _removeLastWeek : null,
              icon: const AppIcon(AppIcon.delete, size: 19),
              tooltip: 'Quitar última semana',
            ),
            ButtonFormat(
              label: 'Agregar semana',
              kind: ButtonKind.secondary,
              icon: const AppIcon(AppIcon.add, size: 18),
              onPressed: count < 12
                  ? () async {
                      await ref.read(appStateProvider.notifier).addWeek();
                      if (mounted) setState(() => _week = count + 1);
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Selector horizontal de semanas 1..N.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var w = 1; w <= count; w++) ...[
                ChoiceChip(
                  label: Text('Semana $w'),
                  selected: selectedWeek == w,
                  selectedColor: scheme.onSurface,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selectedWeek == w ? scheme.surface : scheme.onSurfaceVariant,
                  ),
                  backgroundColor: AppColor.tonalBg(context),
                  side: BorderSide(color: AppColor.tonalBorder(context)),
                  onSelected: (_) => setState(() => _week = w),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          (ranges[selectedWeek] ?? const []).join(' · '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),

        for (var i = 0; i < 7; i++) ...[
          _buildDayCard(context, i + 1, selectedWeek),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildDayCard(BuildContext context, int weekday, int week) {
    final groups = outfitFor(widget.data.activeGarments, widget.data.slots, weekday, week)
        .where((g) => g.moment != 'dormir')
        .toList();
    final usedMoments = groups.map((g) => g.moment).toSet();
    final nextFreeMoment = momentOrder.where((m) => m != 'dormir' && !usedMoments.contains(m)).firstOrNull ?? 'tarde';
    final isLaundry = widget.data.laundryDays.contains(weekday);

    return ContainerFormat(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(weekdayNames[weekday - 1], style: Theme.of(context).textTheme.titleMedium),
                    if (isLaundry)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 7, height: 7, decoration: BoxDecoration(color: AppColor.warn(context), shape: BoxShape.circle)),
                          const SizedBox(width: 5),
                          Text('Lavandería · tarde', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                  ],
                ),
              ),
              ButtonFormat(
                label: 'Agregar momento',
                kind: ButtonKind.text,
                icon: const AppIcon(AppIcon.add, size: 16),
                onPressed: () => _openMomentEditor(weekday, nextFreeMoment, week, isNew: true),
              ),
            ],
          ),
          if (groups.isEmpty) ...[
            const SizedBox(height: 6),
            Text('Día libre. Toca «Agregar momento» para asignar ropa.', style: Theme.of(context).textTheme.bodySmall),
          ] else
            for (var idx = 0; idx < groups.length; idx++) ...[
              if (idx > 0) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
              if (idx == 0) const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      momentLabels[groups[idx].moment] ?? groups[idx].moment,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => _openMomentEditor(weekday, groups[idx].moment, week, isNew: false),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: Text(
                        'Editar',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColor.primary(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (final g in groups[idx].garments)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GarmentFigure(garment: g, size: 34),
                        const SizedBox(width: 6),
                        Text(g.name, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}
