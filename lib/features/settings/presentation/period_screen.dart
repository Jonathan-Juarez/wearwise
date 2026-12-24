import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/result/result.dart';
import '../../../core/theme/app_color.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/widgets/bottom_sheet_format.dart';
import '../../../core/widgets/button_format.dart';
import '../../../core/widgets/container_format.dart';
import '../../../core/widgets/dialog_format.dart';
import '../../../core/widgets/snack_bar_format.dart';
import '../../../core/widgets/theme_reveal.dart';
import '../../app_state/app_state.dart';
import '../../app_state/app_state_riverpod.dart';
import '../../plan/domain/plan_logic.dart';
import '../../wardrobe/domain/garment.dart';

const _shortWeekdays = ['', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

class PeriodScreen extends ConsumerStatefulWidget {
  final AppDataState data;
  const PeriodScreen({super.key, required this.data});

  @override
  ConsumerState<PeriodScreen> createState() => _PeriodScreenState();
}

class _PeriodScreenState extends ConsumerState<PeriodScreen> {
  late String _startKey;
  late String _endKey;
  bool _dirtyPeriod = false;
  late final TextEditingController _costCtrl;
  bool _dirtyMeta = false;
  bool _locating = false;

  late String _nStartKey;
  late String _nEndKey;
  late int _nStartHour;
  late int _nStartMinute;
  late int _nEndHour;
  late int _nEndMinute;
  bool _dirtyNotif = false;

  bool _exporting = false;
  bool _importing = false;
  bool? _exactAllowed;
  int? _pendingCount;

  @override
  void initState() {
    super.initState();
    _costCtrl = TextEditingController(text: widget.data.costPerKg.toStringAsFixed(0));
    _syncPeriod();
    _syncNotif();
    _refreshExactStatus();
  }

  @override
  void dispose() {
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshExactStatus() async {
    final allowed = await NotificationService.instance.canScheduleExact();
    final pending = await NotificationService.instance.getPendingCount();
    if (mounted) {
      setState(() {
        _exactAllowed = allowed;
        _pendingCount = pending;
      });
    }
  }

  void _syncPeriod() {
    _startKey = widget.data.startDate;
    _endKey = widget.data.endDate;
  }

  void _syncNotif() {
    _nStartKey = widget.data.notifStartDate;
    _nEndKey = widget.data.notifEndDate;
    _nStartHour = widget.data.notifStartHour;
    _nStartMinute = widget.data.notifStartMinute;
    _nEndHour = widget.data.notifEndHour;
    _nEndMinute = widget.data.notifEndMinute;
  }

  @override
  void didUpdateWidget(covariant PeriodScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dirtyPeriod) _syncPeriod();
    if (!_dirtyNotif) _syncNotif();
    if (!_dirtyMeta && oldWidget.data.activePeriod.id != widget.data.activePeriod.id) {
      _costCtrl.text = widget.data.costPerKg.toStringAsFixed(0);
    }
  }

  Future<void> _showNewPeriodSheet() {
    return showBottomSheetFormat(
      context: context,
      title: 'Nuevo periodo',
      builder: (ctx) => _NewPeriodForm(ref: ref),
    );
  }

  Future<void> _pickPeriodDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDateKey(isStart ? _startKey : _endKey),
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2032, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startKey = toDateKey(picked);
        if (_endKey.compareTo(_startKey) < 0) _endKey = _startKey;
      } else {
        _endKey = toDateKey(picked);
        if (_startKey.compareTo(_endKey) > 0) _startKey = _endKey;
      }
      _dirtyPeriod = true;
    });
  }

  Future<void> _pickNotifDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDateKey(isStart ? _nStartKey : _nEndKey),
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2032, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _nStartKey = toDateKey(picked);
        if (_nEndKey.compareTo(_nStartKey) < 0) _nEndKey = _nStartKey;
      } else {
        _nEndKey = toDateKey(picked);
        if (_nStartKey.compareTo(_nEndKey) > 0) _nStartKey = _nEndKey;
      }
      _dirtyNotif = true;
    });
  }

  Future<void> _pickNotifBoundTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? TimeOfDay(hour: _nStartHour, minute: _nStartMinute)
          : TimeOfDay(hour: _nEndHour, minute: _nEndMinute),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _nStartHour = picked.hour;
        _nStartMinute = picked.minute;
      } else {
        _nEndHour = picked.hour;
        _nEndMinute = picked.minute;
      }
      _dirtyNotif = true;
    });
  }

  Future<void> _pickAlarmTime({required bool isLaundry}) async {
    final initial = isLaundry
        ? TimeOfDay(hour: widget.data.laundryHour, minute: widget.data.laundryMinute)
        : TimeOfDay(hour: widget.data.notificationHour, minute: widget.data.notificationMinute);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    await NotificationService.instance.requestPermission();
    await ref.read(appStateProvider.notifier).updateNotificationTime(
      hour: picked.hour, minute: picked.minute, isLaundry: isLaundry,
    );
  }

  Future<void> _toggleLaundryDay(int wd) async {
    final next = widget.data.laundryDays.toSet();
    if (next.contains(wd)) {
      if (next.length == 1) return;
      next.remove(wd);
    } else {
      next.add(wd);
    }
    await ref.read(appStateProvider.notifier).updateLaundryDays(next.toList());
  }

  Future<void> _exportBackup() async {
    setState(() => _exporting = true);
    try {
      final res = await ref.read(appStateProvider.notifier).exportBackup();
      if (!mounted) return;
      switch (res) {
        case Ok(value: final path) when path != null:
          SnackBarFormat().show(context, 'Respaldo local exportado.');
        case Err(message: final msg):
          SnackBarFormat().show(context, msg, isError: true);
        default:
          break;
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _importBackup() async {
    final ok = await showDialogFormat(
      context: context,
      title: 'Importar respaldo local',
      message: 'Se reemplazarán tus prendas, planes, ajustes y fotos actuales con el archivo ZIP seleccionado.',
      confirmLabel: 'Importar respaldo',
      cancelLabel: 'Cancelar',
      isDanger: true,
    );
    if (ok != true || !mounted) return;
    setState(() => _importing = true);
    try {
      final res = await ref.read(appStateProvider.notifier).importBackup();
      if (!mounted) return;
      switch (res) {
        case Ok(value: true):
          SnackBarFormat().show(context, 'Respaldo restaurado correctamente.');
        case Err(message: final msg):
          SnackBarFormat().show(context, msg, isError: true);
        default:
          break;
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  String _fmtTime(int h, int m) => '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  void _changeTheme(ThemeMode mode, Offset origin) {
    if (mode == widget.data.themeMode) return;
    final notifier = ref.read(appStateProvider.notifier);
    final currentBrightness = Theme.of(context).brightness;
    final targetBrightness = switch (mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    final scope = ThemeRevealScope.maybeOf(context);
    if (scope != null && currentBrightness != targetBrightness) {
      scope.reveal(origin, () => notifier.updateThemeMode(mode));
    } else {
      notifier.updateThemeMode(mode);
    }
  }

  Future<void> _resetCounters() async {
    final first = await showDialogFormat(
      context: context,
      title: 'Reiniciar contadores de uso',
      message: 'Todas las prendas volverán a 0 usos y saldrán de lavandería. No se borran prendas ni el plan.',
      confirmLabel: 'Continuar reinicio',
      cancelLabel: 'Cancelar',
      isDanger: true,
    );
    if (first != true || !mounted) return;
    final second = await showDialogFormat(
      context: context,
      title: 'Confirmación final',
      message: '¿Seguro que deseas reiniciar todos los contadores y marcas de uso?',
      confirmLabel: 'Reiniciar contadores',
      cancelLabel: 'Cancelar',
      isDanger: true,
    );
    if (second == true && mounted) {
      await ref.read(appStateProvider.notifier).resetCounters();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(appStateProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final currentTheme = widget.data.themeMode;
    final laundryDays = widget.data.laundryDays;
    final now = DateTime.now();
    final todayKey = toDateKey(DateTime(now.year, now.month, now.day));
    final dirtyNow = widget.data.garments.where((g) => g.status == GarmentStatus.paraLavar).toList();
    final sim = simulateLaundry(
      widget.data.garments,
      widget.data.slots,
      widget.data.startDate,
      widget.data.endDate,
      weekCount: widget.data.weekCount,
      laundryDays: laundryDays,
      useCurrentState: true,
      fromKey: todayKey.compareTo(widget.data.startDate) >= 0 ? todayKey : widget.data.startDate,
    );
    final byId = {for (final g in widget.data.garments) g.id: g};

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        Text('Configuración', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),

        // Periodos multiples + fechas, ciudad y costo por kg del periodo activo.
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcon.period, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Periodos', style: Theme.of(context).textTheme.titleMedium)),
                  ButtonFormat(
                    label: 'Nuevo',
                    kind: ButtonKind.secondary,
                    onPressed: _showNewPeriodSheet,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in widget.data.periods) ...[
                      ChoiceChip(
                        label: Text(p.name),
                        selected: p.id == widget.data.activePeriod.id,
                        selectedColor: scheme.onSurface,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: p.id == widget.data.activePeriod.id ? scheme.surface : scheme.onSurface,
                        ),
                        backgroundColor: AppColor.tonalBg(context),
                        side: BorderSide(color: AppColor.tonalBorder(context)),
                        onSelected: (_) => notifier.activatePeriod(p.id),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateButton(label: 'Inicio', value: formatShortEs(_startKey), onTap: () => _pickPeriodDate(isStart: true)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateButton(label: 'Fin', value: formatShortEs(_endKey), onTap: () => _pickPeriodDate(isStart: false)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ButtonFormat(
                label: 'Guardar fechas',
                expand: true,
                onPressed: _dirtyPeriod
                    ? () async {
                        await notifier.updatePeriod(_startKey, _endKey);
                        if (mounted) setState(() => _dirtyPeriod = false);
                      }
                    : null,
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _costCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Costo lavandería (\$/kg)'),
                      onChanged: (_) => setState(() => _dirtyMeta = true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ButtonFormat(
                    label: 'Guardar costo',
                    kind: ButtonKind.secondary,
                    onPressed: _dirtyMeta
                        ? () async {
                            final cost = double.tryParse(_costCtrl.text.trim().replaceAll(',', '.')) ?? widget.data.costPerKg;
                            await notifier.updateActivePeriodMeta(costPerKg: cost);
                            if (mounted) setState(() => _dirtyMeta = false);
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (widget.data.activePeriod.city.isNotEmpty) ...[
                Text(
                  'Ubicación actual: ${widget.data.activePeriod.city}'
                  '${widget.data.weatherByDate[todayKey]?.tempCurrent != null ? ' · ${widget.data.weatherByDate[todayKey]!.tempCurrent!.round()}°C ${widget.data.weatherByDate[todayKey]!.condition}' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColor.primary(context)),
                ),
                const SizedBox(height: 6),
              ],
              ButtonFormat(
                label: widget.data.activePeriod.lat != null ? 'Actualizar ubicación GPS (clima)' : 'Usar ubicación GPS para clima',
                kind: ButtonKind.secondary,
                loading: _locating,
                expand: true,
                onPressed: () async {
                  setState(() => _locating = true);
                  final ok = await notifier.useGpsForWeather();
                  if (mounted) setState(() => _locating = false);
                  if (ok && context.mounted) {
                    SnackBarFormat().show(context, 'Ubicación guardada. Clima actualizado para este periodo.');
                  }
                },
              ),
              if (widget.data.periods.length > 1) ...[
                const SizedBox(height: 8),
                ButtonFormat(
                  label: 'Eliminar periodo activo',
                  kind: ButtonKind.text,
                  expand: true,
                  onPressed: () async {
                    final ok = await showDialogFormat(
                      context: context,
                      title: 'Eliminar periodo',
                      message: 'Se eliminará "${widget.data.activePeriod.name}" y su rutina. Las prendas no se borran.',
                      confirmLabel: 'Eliminar periodo',
                      cancelLabel: 'Cancelar',
                      isDanger: true,
                    );
                    if (ok == true) await notifier.deletePeriod(widget.data.activePeriod.id);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Lavanderia editable con entregas programadas e historial.
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcon.laundry, size: 20),
                  const SizedBox(width: 8),
                  Text('Lavandería', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Elige los días de entrega. Cada entrega regresa en el siguiente día marcado. Referencia: \$18/kg, cargas de 1 a 1.5 kg.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var wd = 1; wd <= 7; wd++)
                    FilterChip(
                      label: Text(_shortWeekdays[wd]),
                      selected: laundryDays.contains(wd),
                      selectedColor: scheme.onSurface,
                      checkmarkColor: scheme.surface,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: laundryDays.contains(wd) ? scheme.surface : scheme.onSurface,
                      ),
                      backgroundColor: AppColor.tonalBg(context),
                      side: BorderSide(color: AppColor.tonalBorder(context)),
                      onSelected: (_) => _toggleLaundryDay(wd),
                    ),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              Text('Listas para lavar ahora (${dirtyNow.length})', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                dirtyNow.isEmpty
                    ? 'No hay prendas para lavar por ahora. Se llenará conforme marques usos.'
                    : dirtyNow.map((g) => g.name).join(', '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (sim.deliveries.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                Text('Proyección desde hoy (${sim.deliveries.length})', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 6),
                for (final d in sim.deliveries.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${formatShortEs(d.dateKey)} → ${formatShortEs(d.returnKey)}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text('${d.garments.length} prendas', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
              ],
              if (widget.data.laundryEvents.isNotEmpty) ...[
                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                Text(
                  'Entregas registradas (${widget.data.laundryEvents.length}) · Acumulado: \$${widget.data.totalLaundryCost.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                for (final ev in widget.data.laundryEvents.reversed.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${formatShortEs(ev.deliveryDate)}'
                      '${ev.weightKg != null ? ' · ${ev.weightKg!.toStringAsFixed(1)} kg' : ''}'
                      '${ev.cost != null ? ' (\$${ev.cost!.toStringAsFixed(2)})' : ''}'
                      ' · ${ev.garmentIds.map((id) => byId[id]?.name).whereType<String>().join(', ')}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Notificaciones con rango independiente (dia, hora y minuto) y pruebas.
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcon.bell, size: 20),
                  const SizedBox(width: 8),
                  Text('Notificaciones', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Rango de días y horas en que la app puede programar avisos locales.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DateButton(label: 'Fecha inicio', value: formatShortEs(_nStartKey), onTap: () => _pickNotifDate(isStart: true)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateButton(label: 'Hora inicio', value: _fmtTime(_nStartHour, _nStartMinute), onTap: () => _pickNotifBoundTime(isStart: true)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DateButton(label: 'Fecha fin', value: formatShortEs(_nEndKey), onTap: () => _pickNotifDate(isStart: false)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateButton(label: 'Hora fin', value: _fmtTime(_nEndHour, _nEndMinute), onTap: () => _pickNotifBoundTime(isStart: false)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ButtonFormat(
                label: 'Guardar rango de avisos',
                expand: true,
                onPressed: _dirtyNotif
                    ? () async {
                        await notifier.updateNotificationWindow(
                          startDate: _nStartKey,
                          endDate: _nEndKey,
                          startHour: _nStartHour,
                          startMinute: _nStartMinute,
                          endHour: _nEndHour,
                          endMinute: _nEndMinute,
                        );
                        if (mounted) setState(() => _dirtyNotif = false);
                      }
                    : null,
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aviso atuendo diario'),
                subtitle: Text(_fmtTime(widget.data.notificationHour, widget.data.notificationMinute)),
                trailing: ButtonFormat(label: 'Cambiar hora', kind: ButtonKind.secondary, onPressed: () => _pickAlarmTime(isLaundry: false)),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aviso lavandería'),
                subtitle: Text(_fmtTime(widget.data.laundryHour, widget.data.laundryMinute)),
                trailing: ButtonFormat(label: 'Cambiar hora', kind: ButtonKind.secondary, onPressed: () => _pickAlarmTime(isLaundry: true)),
              ),
              if (_exactAllowed != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: _exactAllowed! ? AppColor.ok(context) : AppColor.warn(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_exactAllowed! ? 'Alarmas exactas activas' : 'Permiso de alarma exacta pendiente'}'
                        '${_pendingCount != null ? ' · $_pendingCount programadas' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    if (!_exactAllowed!)
                      ButtonFormat(
                        label: 'Activar',
                        kind: ButtonKind.text,
                        onPressed: () async {
                          await NotificationService.instance.requestExactAlarmPermission();
                          await _refreshExactStatus();
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Respaldo local exportable e importable en ZIP.
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcon.download, size: 20),
                  const SizedBox(width: 8),
                  Text('Respaldo local', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.data.lastBackupAt == null
                    ? 'Exporta o restaura tus prendas, planes y fotos en un archivo ZIP. Te recordaremos cada 14 días.'
                    : 'Último respaldo: ${toDateKey(widget.data.lastBackupAt!)}. Recordatorio cada 14 días.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ButtonFormat(
                      label: 'Exportar respaldo',
                      kind: ButtonKind.secondary,
                      loading: _exporting,
                      expand: true,
                      onPressed: _importing ? null : _exportBackup,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ButtonFormat(
                      label: 'Importar respaldo',
                      kind: ButtonKind.secondary,
                      loading: _importing,
                      expand: true,
                      onPressed: _exporting ? null : _importBackup,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tema con revelacion circular.
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcon.theme, size: 20),
                  const SizedBox(width: 8),
                  Text('Apariencia', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColor.tonalBg(context),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColor.tonalBorder(context)),
                ),
                child: Row(
                  children: [
                    for (final entry in [(ThemeMode.system, 'Sistema'), (ThemeMode.light, 'Claro'), (ThemeMode.dark, 'Oscuro')])
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (details) => _changeTheme(entry.$1, details.globalPosition),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: currentTheme == entry.$1 ? scheme.onSurface : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              entry.$2,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: currentTheme == entry.$1 ? scheme.surface : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Efecto vidrio'),
                subtitle: const Text('Desactivado por defecto para mayor fluidez.'),
                value: widget.data.glassEnabled,
                onChanged: (v) => notifier.updateGlassEnabled(v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Reiniciar contadores.
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppIcon(AppIcon.reset, size: 20),
                  const SizedBox(width: 8),
                  Text('Reinicio de contadores', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Pone todos los usos en 0 y limpia el historial de marcas sin borrar prendas ni el plan.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              ButtonFormat(
                label: 'Reiniciar contadores',
                kind: ButtonKind.danger,
                expand: true,
                onPressed: _resetCounters,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateButton({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.tonalBg(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColor.tonalBorder(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _NewPeriodForm extends StatefulWidget {
  final WidgetRef ref;
  const _NewPeriodForm({required this.ref});

  @override
  State<_NewPeriodForm> createState() => _NewPeriodFormState();
}

class _NewPeriodFormState extends State<_NewPeriodForm> {
  final _nameCtrl = TextEditingController();
  late String _sKey = toDateKey(DateTime.now());
  late String _eKey = toDateKey(addDays(DateTime.now(), 60));
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: 'Nombre (ej. Prácticas)'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DateButton(
                label: 'Inicio',
                value: formatShortEs(_sKey),
                onTap: () async {
                  final p = await showDatePicker(
                    context: context, initialDate: parseDateKey(_sKey),
                    firstDate: DateTime(2025), lastDate: DateTime(2032),
                  );
                  if (p != null) {
                    setState(() {
                      _sKey = toDateKey(p);
                      if (_eKey.compareTo(_sKey) < 0) _eKey = _sKey;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DateButton(
                label: 'Fin',
                value: formatShortEs(_eKey),
                onTap: () async {
                  final p = await showDatePicker(
                    context: context, initialDate: parseDateKey(_eKey),
                    firstDate: DateTime(2025), lastDate: DateTime(2032),
                  );
                  if (p != null) {
                    setState(() {
                      _eKey = toDateKey(p);
                      if (_sKey.compareTo(_eKey) > 0) _sKey = _eKey;
                    });
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ButtonFormat(
          label: 'Crear periodo',
          loading: _saving,
          expand: true,
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            setState(() => _saving = true);
            await widget.ref.read(appStateProvider.notifier).createPeriod(
              name: name, startDate: _sKey, endDate: _eKey,
            );
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
