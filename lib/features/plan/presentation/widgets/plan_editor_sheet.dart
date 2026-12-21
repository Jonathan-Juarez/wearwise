import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/bottom_sheet_format.dart';
import '../../../../core/widgets/button_format.dart';
import '../../../../core/widgets/dialog_format.dart';
import '../../../app_state/app_state_riverpod.dart';
import '../../../wardrobe/domain/garment.dart';
import '../../domain/plan_models.dart';
import 'garment_figure.dart';
import 'status_widgets.dart';

Future<void> showPlanEditorSheet(
  BuildContext context, {
  required WidgetRef ref,
  required int weekday,
  required String initialMoment,
  required int initialWeek,
  required int weekCount,
  required bool isNew,
  required List<Garment> garments,
  required List<PlanSlot> slots,
}) {
  return showBottomSheetFormat(
    context: context,
    title: isNew
        ? '${weekdayNames[weekday - 1]} · Agregar momento'
        : '${weekdayNames[weekday - 1]} · ${momentLabels[initialMoment] ?? initialMoment}',
    builder: (ctx) => _PlanEditorForm(
      ref: ref,
      weekday: weekday,
      initialMoment: initialMoment,
      initialWeek: initialWeek,
      weekCount: weekCount,
      isNew: isNew,
      garments: garments,
      slots: slots,
    ),
  );
}

class _PlanEditorForm extends StatefulWidget {
  final WidgetRef ref;
  final int weekday;
  final String initialMoment;
  final int initialWeek;
  final int weekCount;
  final bool isNew;
  final List<Garment> garments;
  final List<PlanSlot> slots;

  const _PlanEditorForm({
    required this.ref,
    required this.weekday,
    required this.initialMoment,
    required this.initialWeek,
    required this.weekCount,
    required this.isNew,
    required this.garments,
    required this.slots,
  });

  @override
  State<_PlanEditorForm> createState() => _PlanEditorFormState();
}

class _PlanEditorFormState extends State<_PlanEditorForm> {
  late String _moment;
  late int _week;
  late Set<int> _selected;
  bool _saving = false;

  Set<int> _selectionFor(int week, String moment) => widget.slots
      .where((s) => s.week == week && s.weekday == widget.weekday && s.moment == moment)
      .map((s) => s.garmentId)
      .toSet();

  @override
  void initState() {
    super.initState();
    _moment = widget.initialMoment;
    _week = widget.initialWeek;
    _selected = widget.isNew ? <int>{} : _selectionFor(_week, _moment);
  }

  void _changeScope(int week, String moment) {
    setState(() {
      _week = week;
      _moment = moment;
      _selected = _selectionFor(week, moment);
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.ref.read(appStateProvider.notifier).replaceMomentPlan(
      week: _week,
      weekday: widget.weekday,
      moment: _moment,
      garmentIds: _selected.toList(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _deleteMoment() async {
    final ok = await showDialogFormat(
      context: context,
      title: 'Eliminar momento',
      message: 'Se quitarán las prendas asignadas a "${momentLabels[_moment] ?? _moment}" en ${_week == 0 ? 'todas las semanas' : 'Semana $_week'}.',
      confirmLabel: 'Eliminar momento',
      cancelLabel: 'Cancelar',
      isDanger: true,
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    await widget.ref.read(appStateProvider.notifier).replaceMomentPlan(
      week: _week,
      weekday: widget.weekday,
      moment: _moment,
      garmentIds: const [],
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scopes = <({int week, String label})>[
      (week: 0, label: 'Siempre'),
      for (var w = 1; w <= widget.weekCount; w++) (week: w, label: 'Sem. $w'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Momento del día', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _moment,
          items: [
            for (final m in momentOrder)
              DropdownMenuItem(value: m, child: Text(momentLabels[m] ?? m)),
          ],
          onChanged: (v) {
            if (v != null) _changeScope(_week, v);
          },
        ),
        const SizedBox(height: 12),
        Text('Aplica en', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final s in scopes) ...[
                ChoiceChip(
                  label: Text(s.label),
                  selected: _week == s.week,
                  selectedColor: scheme.onSurface,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _week == s.week ? scheme.surface : scheme.onSurface,
                  ),
                  backgroundColor: AppColor.tonalBg(context),
                  side: BorderSide(color: AppColor.tonalBorder(context)),
                  onSelected: (_) => _changeScope(s.week, _moment),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Prendas por tipo', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        for (final kind in garmentKinds)
          if (widget.garments.any((g) => g.kind == kind)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 2),
              child: Text(
                kindLabels[kind] ?? kind,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final g in widget.garments.where((g) => g.kind == kind))
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: _selected.contains(g.id),
                onChanged: (v) => setState(() {
                  if (v == true) {
                    _selected.add(g.id);
                  } else {
                    _selected.remove(g.id);
                  }
                }),
                secondary: GarmentFigure(garment: g, size: 36),
                title: Text(g.name, style: Theme.of(context).textTheme.bodyMedium),
                subtitle: StatusDot(status: g.status),
              ),
          ],
        const SizedBox(height: 12),
        ButtonFormat(
          label: 'Guardar momento (${_selected.length})',
          loading: _saving,
          expand: true,
          onPressed: _save,
        ),
        if (!widget.isNew) ...[
          const SizedBox(height: 8),
          ButtonFormat(
            label: 'Eliminar momento',
            kind: ButtonKind.danger,
            expand: true,
            onPressed: _saving ? null : _deleteMoment,
          ),
        ],
      ],
    );
  }
}
